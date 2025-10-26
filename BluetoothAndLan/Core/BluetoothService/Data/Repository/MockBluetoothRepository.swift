import Foundation

final class MockBluetoothRepository: BluetoothRepositoryProtocol {
    private let templates: [MockDeviceTemplate] = [
        MockDeviceTemplate(name: "AirPods Pro", uuid: "A1:B2:C3:D4:E5:F6", baseRSSI: -45),
        MockDeviceTemplate(name: "iPhone 15", uuid: "11:22:33:44:55:66", baseRSSI: -60),
        MockDeviceTemplate(name: "Apple Watch", uuid: "77:88:99:AA:BB:CC", baseRSSI: -70),
        MockDeviceTemplate(name: "Bose Speaker", uuid: "00:11:22:33:44:55", baseRSSI: -80),
        MockDeviceTemplate(name: "Smart Light", uuid: "12:34:56:78:90:AB", baseRSSI: -55),
        MockDeviceTemplate(name: "Unknown", uuid: "FF:EE:DD:CC:BB:AA", baseRSSI: -90)
    ]
    
    private var connected: Set<String> = []
    private var rssiBase: [String: Int] = [:]
    
    init() {
        for t in templates { rssiBase[t.uuid] = t.baseRSSI }
    }
}

extension MockBluetoothRepository {
    func scan() -> AsyncStream<BluetoothDevice> {
        AsyncStream { continuation in
            let task = Task {
                var delay: TimeInterval = 1.0
                var emitted: Set<String> = []
                while emitted.count < templates.count {
                    if Task.isCancelled { break }
                    let remaining = templates.filter { !emitted.contains($0.uuid) }
                    guard let template = remaining.randomElement() else { break }
                    emitted.insert(template.uuid)
                    
                    try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                    
                    let device = BluetoothDevice(
                        name: template.name,
                        uuid: template.uuid,
                        rssi: (rssiBase[template.uuid] ?? template.baseRSSI) + Int.random(in: -10...10),
                        status: .disconnected
                    )
                    continuation.yield(device)
                    delay += 1.3
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
    
    func connect(uuid: String) async throws {
        try await Task.sleep(nanoseconds: 1_500_000_000)
        connected.insert(uuid)
    }
    
    func disconnect(uuid: String) async throws {
        try await Task.sleep(nanoseconds: 1_500_000_000)
        connected.remove(uuid)
    }
    
    func observeRSSI(uuid: String) -> AsyncStream<Int> {
        AsyncStream { continuation in
            let task = Task {
                while !Task.isCancelled {
                    try? await Task.sleep(nanoseconds: 2_000_000_000)
                    guard connected.contains(uuid) else { continue }
                    let base = rssiBase[uuid] ?? -70
                    let value = max(-100, min(-30, base + Int.random(in: -5...5)))
                    continuation.yield(value)
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}

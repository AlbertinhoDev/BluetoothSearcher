import Foundation

struct BluetoothDevice: Identifiable, Hashable {
    let id = UUID()
    let name: String?
    let uuid: String
    var rssi: Int
    var status: ConnectionStatus
    let discoveredAt: Date = Date()
    
    enum ConnectionStatus: String {
        case disconnected = "Disconnected"
        case connecting = "Connecting"
        case connected = "Connected"
        case disconnecting = "Disconnecting"
    }
    
    func hash(into hasher: inout Hasher) { hasher.combine(uuid) }
    static func == (lhs: BluetoothDevice, rhs: BluetoothDevice) -> Bool { lhs.uuid == rhs.uuid }
}


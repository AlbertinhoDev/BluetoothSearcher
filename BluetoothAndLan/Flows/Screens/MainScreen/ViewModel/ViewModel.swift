import Foundation
import Combine

@MainActor
class ViewModel {
    @Published var discoveredDevices: [BluetoothDevice] = []
    @Published var isBluetoothOn: Bool = false
    @Published var isScanning: Bool = false
    @Published var scanProgress: Double = 0.0
    @Published var error: String? = nil
    
    private var scanTask: Task<Void, Never>?
    private var discoveryTask: Task<Void, Never>?
    private var rssiUpdateTasks: [String: Task<Void, Never>] = [:]
    
    private let scanUseCase: ScanDevicesUseCaseProtocol
    private let connectUseCase: ConnectDeviceUseCaseProtocol
    private let disconnectUseCase: DisconnectDeviceUseCaseProtocol
    private let observeRSSIUseCase: ObserveRSSIUpdatesUseCaseProtocol
    private let coreDataViewModel: CoreDataViewModelLogic
    
    @Published var scanTimeout: TimeInterval = 15.0
    
    init(
        scanUseCase: ScanDevicesUseCaseProtocol,
        connectUseCase: ConnectDeviceUseCaseProtocol,
        disconnectUseCase: DisconnectDeviceUseCaseProtocol,
        observeRSSIUseCase: ObserveRSSIUpdatesUseCaseProtocol,
        coreDataViewModel: CoreDataViewModelLogic
    ) {
        self.scanUseCase = scanUseCase
        self.connectUseCase = connectUseCase
        self.disconnectUseCase = disconnectUseCase
        self.observeRSSIUseCase = observeRSSIUseCase
        self.coreDataViewModel = coreDataViewModel
    }
}

extension ViewModel: ViewModelLogic {
    func turnOnBluetooth() {
        guard !isBluetoothOn else { return }
        isBluetoothOn = true
        startScanning()
    }
    
    func turnOffBluetooth() {
        guard isBluetoothOn else { return }
        isBluetoothOn = false
        
        for device in discoveredDevices where device.status == .connected {
            disconnectDevice(uuid: device.uuid)
        }
        
        stopScanningOnly()
        discoveredDevices.removeAll()
        error = "Bluetooth выключен. Включите для поиска устройств."
    }
    
    private func startScanning() {
        guard !isScanning else { return }
        
        discoveredDevices.removeAll()
        scanProgress = 0.0
        error = nil
        isScanning = true
        
        let startTime = Date()
        scanTask = Task { [scanTimeout] in
            while !Task.isCancelled && isScanning {
                let elapsed = Date().timeIntervalSince(startTime)
                scanProgress = min(elapsed / scanTimeout, 1.0)
                if elapsed >= scanTimeout {
                    stopScanningOnly()
                    isBluetoothOn = false
                    return
                }
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }
        
        discoveryTask = Task {
            for await device in scanUseCase.execute() {
                if !isScanning { break }
                discoveredDevices.append(device)
                let toCoreDataDevice = bluetoothModelToCoreData(model: device)
                coreDataViewModel.saveBluetoothDevice(toCoreDataDevice)
            }
        }
    }
    
    private func bluetoothModelToCoreData(model: BluetoothDevice) -> Device {
        let newModel = Device(name: model.name ?? "", date: Date(), uuid: model.uuid)
        return newModel
    }
    
    private func stopScanningOnly() {
        scanTask?.cancel()
        scanTask = nil
        discoveryTask?.cancel()
        discoveryTask = nil
        isScanning = false
        scanProgress = 1.0
        rssiUpdateTasks.values.forEach { $0.cancel() }
        rssiUpdateTasks.removeAll()
    }
    
    func connectToDevice(uuid: String) {
        guard let idx = discoveredDevices.firstIndex(where: { $0.uuid == uuid }),
              discoveredDevices[idx].status == .disconnected
        else { return }
        
        discoveredDevices[idx].status = .connecting
        
        Task {
            do {
                try await connectUseCase.execute(uuid: uuid)
                if let i = discoveredDevices.firstIndex(where: { $0.uuid == uuid }) {
                    discoveredDevices[i].status = .connected
                    startRSSIUpdates(for: uuid)
                }
            } catch {
                if let i = discoveredDevices.firstIndex(where: { $0.uuid == uuid }) {
                    discoveredDevices[i].status = .disconnected
                }
            }
        }
    }
    
    private func startRSSIUpdates(for uuid: String) {
        let task = Task {
            for await rssi in observeRSSIUseCase.execute(uuid: uuid) {
                await MainActor.run {
                    if let idx = self.discoveredDevices.firstIndex(where: { $0.uuid == uuid }),
                       self.discoveredDevices[idx].status == .connected {
                        self.discoveredDevices[idx].rssi = rssi
                    }
                }
            }
        }
        rssiUpdateTasks[uuid] = task
    }
    
    func disconnectDevice(uuid: String) {
        guard let idx = discoveredDevices.firstIndex(where: { $0.uuid == uuid }),
              discoveredDevices[idx].status == .connected
        else { return }
        
        discoveredDevices[idx].status = .disconnecting
        rssiUpdateTasks[uuid]?.cancel()
        rssiUpdateTasks.removeValue(forKey: uuid)
        
        Task {
            do {
                try await disconnectUseCase.execute(uuid: uuid)
                if let i = self.discoveredDevices.firstIndex(where: { $0.uuid == uuid }) {
                    self.discoveredDevices[i].status = .disconnected
                }
            } catch {
                if let i = self.discoveredDevices.firstIndex(where: { $0.uuid == uuid }) {
                    self.discoveredDevices[i].status = .connected
                }
            }
        }
    }
    
    func refreshScan() {
        isBluetoothOn = true
        guard isBluetoothOn && !isScanning else { return }
        startScanning()
    }
    
    func printCoreData(){
        coreDataViewModel.fetchDataFromCoreData()
    }
}

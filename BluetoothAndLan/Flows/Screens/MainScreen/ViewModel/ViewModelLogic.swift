import Foundation

protocol ViewModelLogic: ObservableObject {
    var discoveredDevices: [BluetoothDevice] { get }
    var isBluetoothOn: Bool { get }
    var isScanning: Bool { get }
    var scanProgress: Double { get }
    var error: String? { get }
    var scanTimeout: TimeInterval { get }
    
    func turnOnBluetooth()
    func turnOffBluetooth()
    func connectToDevice(uuid: String)
    func disconnectDevice(uuid: String)
    func refreshScan()
    func printCoreData()
}

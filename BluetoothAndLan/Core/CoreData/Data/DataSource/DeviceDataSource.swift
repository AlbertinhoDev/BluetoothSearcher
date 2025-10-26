import Foundation

protocol DeviceDataSource {
    func createDevice(device: Device)
    func deleteDevice(deviceId: String)
    func fetchDevices() -> [Device]
    func updateDevice(_ deviceId: String, device: Device)
}

import Foundation

protocol UpdateDeviceRepository {
    func updateDevice(deviceId: String, device: Device)
}


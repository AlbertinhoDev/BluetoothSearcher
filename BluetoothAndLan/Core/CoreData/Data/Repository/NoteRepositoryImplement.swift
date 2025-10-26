import Foundation

final class DeviceRepositoryImplement<DDS: DeviceDataSource> {
    private let dataSource: DDS
    
    init(
        dataSource: DDS
    ) {
        self.dataSource = dataSource
    }
}

extension DeviceRepositoryImplement: CreateDeviceRepository {
    func createDevice(device: Device) {
        dataSource.createDevice(device: device)
    }
}

extension DeviceRepositoryImplement: DeleteDeviceRepository {
    func deleteDevice(deviceId: String) {
        dataSource.deleteDevice(deviceId: deviceId)
    }
}

extension DeviceRepositoryImplement: FetchDeviceRepository {
    func fetchAllDevices() -> [Device] {
        dataSource.fetchDevices()
    }
}

extension DeviceRepositoryImplement: UpdateDeviceRepository {
    func updateDevice(deviceId: String, device: Device) {
        dataSource.updateDevice(deviceId, device: device)
    }
}

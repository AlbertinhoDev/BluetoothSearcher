import Foundation

protocol UpdateDeviceUseCase {
    func execute(deviceId: String, device: Device)
}

final class UpdateDeviceUseCaseImplement<
    UPD: UpdateDeviceRepository
> {
    private let repository: UPD
    
    init(
        repository: UPD
    ) {
        self.repository = repository
    }
}

extension UpdateDeviceUseCaseImplement: UpdateDeviceUseCase {
    func execute(deviceId: String, device: Device) {
        repository.updateDevice(deviceId: deviceId, device: device)
    }
}

import Foundation

protocol DeleteDeviceUseCase {
    func execute(deviceId: String)
}

final class DeleteDeviceUseCaseImplement<
    DDR: DeleteDeviceRepository
> {
    private let repository: DDR
    
    init(
        repository: DDR
    ) {
        self.repository = repository
    }
}

extension DeleteDeviceUseCaseImplement: DeleteDeviceUseCase {
    func execute(deviceId: String) {
        repository.deleteDevice(deviceId: deviceId)
    }
}

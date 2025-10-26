import Foundation

protocol CreateDeviceUseCase {
    func execute(device: Device)
}

final class CreateDeviceUseCaseImplement<
    CDR: CreateDeviceRepository
> {
    private let repository: CDR
    
    init(
        repository: CDR
    ) {
        self.repository = repository
    }
}

extension CreateDeviceUseCaseImplement: CreateDeviceUseCase {
    func execute(device: Device) {
        repository.createDevice(device: device)
    }
}

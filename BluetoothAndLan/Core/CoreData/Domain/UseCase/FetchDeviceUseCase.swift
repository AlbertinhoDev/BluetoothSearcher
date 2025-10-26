import Foundation

protocol FetchDeviceUseCase {
    func execute() -> [Device]
}

final class FetchDeviceUseCaseImplement<
    FDR: FetchDeviceRepository
> {
    private let repository: FDR
    
    init(
        repository: FDR
    ) {
        self.repository = repository
    }
}

extension FetchDeviceUseCaseImplement: FetchDeviceUseCase {
    func execute() -> [Device] {
        repository.fetchAllDevices()
    }
}

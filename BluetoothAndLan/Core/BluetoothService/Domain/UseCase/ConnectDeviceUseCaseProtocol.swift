//
//  ConnectDeviceUseCaseProtocol.swift
//  BluetoothAndLan
//
//  Created by Albert on 24.10.2025.
//


protocol ConnectDeviceUseCaseProtocol {
    func execute(uuid: String) async throws
}

final class ConnectDeviceUseCase: ConnectDeviceUseCaseProtocol {
    private let repository: BluetoothRepositoryProtocol
    
    init(repository: BluetoothRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(uuid: String) async throws {
        try await repository.connect(uuid: uuid)
    }
}

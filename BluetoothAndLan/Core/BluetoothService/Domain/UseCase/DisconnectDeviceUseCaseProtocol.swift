//
//  DisconnectDeviceUseCaseProtocol.swift
//  BluetoothAndLan
//
//  Created by Albert on 24.10.2025.
//


protocol DisconnectDeviceUseCaseProtocol {
    func execute(uuid: String) async throws
}

final class DisconnectDeviceUseCase: DisconnectDeviceUseCaseProtocol {
    private let repository: BluetoothRepositoryProtocol
    
    init(repository: BluetoothRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(uuid: String) async throws {
        try await repository.disconnect(uuid: uuid)
    }
}

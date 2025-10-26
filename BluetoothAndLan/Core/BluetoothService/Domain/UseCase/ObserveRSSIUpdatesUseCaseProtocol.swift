//
//  ObserveRSSIUpdatesUseCaseProtocol.swift
//  BluetoothAndLan
//
//  Created by Albert on 24.10.2025.
//


protocol ObserveRSSIUpdatesUseCaseProtocol {
    func execute(uuid: String) -> AsyncStream<Int>
}

final class ObserveRSSIUpdatesUseCase: ObserveRSSIUpdatesUseCaseProtocol {
    private let repository: BluetoothRepositoryProtocol
    
    init(repository: BluetoothRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(uuid: String) -> AsyncStream<Int> {
        repository.observeRSSI(uuid: uuid)
    }
}

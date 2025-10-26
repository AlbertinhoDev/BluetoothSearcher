//
//  ScanDevicesUseCaseProtocol.swift
//  BluetoothAndLan
//
//  Created by Albert on 24.10.2025.
//


protocol ScanDevicesUseCaseProtocol {
    func execute() -> AsyncStream<BluetoothDevice>
}

final class ScanDevicesUseCase: ScanDevicesUseCaseProtocol {
    private let repository: BluetoothRepositoryProtocol
    
    init(repository: BluetoothRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute() -> AsyncStream<BluetoothDevice> {
        repository.scan()
    }
}

import Foundation

protocol BluetoothRepositoryProtocol {
    func scan() -> AsyncStream<BluetoothDevice>
    func connect(uuid: String) async throws
    func disconnect(uuid: String) async throws
    func observeRSSI(uuid: String) -> AsyncStream<Int>
}

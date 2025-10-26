import Foundation
internal import CoreData

final class AssemblyMainScreens {
    static func createVM() -> ViewModel {
        let repository = MockBluetoothRepository()
        let scanUseCase = ScanDevicesUseCase(repository: repository)
        let connectUseCase = ConnectDeviceUseCase(repository: repository)
        let disconnectUseCase = DisconnectDeviceUseCase(repository: repository)
        let observeRSSIUseCase = ObserveRSSIUpdatesUseCase(repository: repository)
        let coreDataViewModel = createCoreDataVM()
        
        let viewModel = ViewModel(
            scanUseCase: scanUseCase,
            connectUseCase: connectUseCase,
            disconnectUseCase: disconnectUseCase,
            observeRSSIUseCase: observeRSSIUseCase,
            coreDataViewModel: coreDataViewModel
        )
        
        return viewModel
    }
    
    static func createCoreDataVM() -> CoreDataViewModel {
        let context = PersistentController()
        let dataSource = CoreDataManager(context: context.persistentController.viewContext)
        let repository = DeviceRepositoryImplement(dataSource: dataSource)
        let createDeviceUseCase = CreateDeviceUseCaseImplement(repository: repository)
        let fetchDeviceUseCase = FetchDeviceUseCaseImplement(repository: repository)
        
        let viewModel = CoreDataViewModel(
            createDeviceUseCase: createDeviceUseCase,
            fetchDeviceUseCase: fetchDeviceUseCase
        )
        return viewModel
    }
}

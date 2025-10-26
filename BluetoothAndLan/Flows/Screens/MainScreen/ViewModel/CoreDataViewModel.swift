import Foundation

final class CoreDataViewModel{
    private let createDeviceUseCase: CreateDeviceUseCase
    private let fetchDeviceUseCase: FetchDeviceUseCase
    
    init(
        createDeviceUseCase: CreateDeviceUseCase,
        fetchDeviceUseCase: FetchDeviceUseCase
    ) {
        self.createDeviceUseCase = createDeviceUseCase
        self.fetchDeviceUseCase = fetchDeviceUseCase
    }
}

extension CoreDataViewModel: CoreDataViewModelLogic {
    func saveBluetoothDevice(_ device: Device) {
        createDeviceUseCase.execute(device: device)
    }
    
    func fetchDataFromCoreData(){
        let data = fetchDeviceUseCase.execute()
        print(data)
    }
}


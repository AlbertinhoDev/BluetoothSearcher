import CoreData

final class CoreDataManager {
    private let context: NSManagedObjectContext
    
    init(
        context: NSManagedObjectContext
    ) {
        self.context = context
    }
}

extension CoreDataManager: DeviceDataSource {
    func createDevice(device: Device) {
        _ = DeviceMapper.toEntity(device, context: context)
        try? context.save()
    }
    
    func deleteDevice(deviceId: String) {
        let req = BluetoothEntity.fetchRequest()
        req.predicate = NSPredicate(format: "uuid == %@", deviceId)
        
        if let entities = try? context.fetch(req), !entities.isEmpty, let first = entities.first {
            context.delete(first)
        }
        
        try? context.save()
    }
    
    func fetchDevices() -> [Device] {
        let req = BluetoothEntity.fetchRequest()
        
        if let entities = try? context.fetch(req) {
            let devices: [Device] = entities.compactMap {
                DeviceMapper.toDomain(entity: $0)
            }
            return devices
        }
        return []
    }
    
    func updateDevice(_ deviceId: String, device: Device) {
        let req = BluetoothEntity.fetchRequest()
        req.predicate = NSPredicate(format: "uuid == %@", deviceId)
        
        if let entities = try? context.fetch(req), !entities.isEmpty, let entity = entities.first {
            entity.name = device.name
            entity.uuid = device.uuid
            entity.discoveredAt = Date()
            try? context.save()
        }
    }
}

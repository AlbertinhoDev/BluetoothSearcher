import CoreData
import Foundation

struct DeviceMapper {
    static func toEntity(_ device: Device, context: NSManagedObjectContext) -> BluetoothEntity {
        let entity = BluetoothEntity(context: context)
        entity.name = device.name
        entity.uuid = device.uuid
        entity.discoveredAt = Date()
        return entity
    }
    
    static func toDomain(entity: BluetoothEntity) -> Device {
        let deviceName = entity.name ?? ""
        let deviceUuid = entity.uuid ?? ""
        let deviceDate = entity.discoveredAt ?? Date()
        return Device(name: deviceName, date: deviceDate, uuid: deviceUuid)
    }
}

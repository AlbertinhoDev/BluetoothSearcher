public import CoreData
public import Foundation

public typealias BluetoothEntityCoreDataClassSet = NSSet

@objc(BluetoothEntity)
public class BluetoothEntity: NSManagedObject {

}

public typealias BluetoothEntityCoreDataPropertiesSet = NSSet

extension BluetoothEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<BluetoothEntity> {
        return NSFetchRequest<BluetoothEntity>(entityName: "BluetoothEntity")
    }

    @NSManaged public var name: String?
    @NSManaged public var uuid: String?
    @NSManaged public var discoveredAt: Date?

}

extension BluetoothEntity : Identifiable {

}

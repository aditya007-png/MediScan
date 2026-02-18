import CoreData
import Foundation

struct PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        // Define the model programmatically
        let model = NSManagedObjectModel()

        // Create the "MedicineScan" entity
        let entity = NSEntityDescription()
        entity.name = "MedicineScan"
        entity.managedObjectClassName = "MedicineScan"

        // Attributes
        let idAttr = NSAttributeDescription()
        idAttr.name = "id"
        idAttr.attributeType = .UUIDAttributeType
        idAttr.isOptional = false

        let medicineNameAttr = NSAttributeDescription()
        medicineNameAttr.name = "medicineName"
        medicineNameAttr.attributeType = .stringAttributeType
        medicineNameAttr.isOptional = false

        let mfgDateAttr = NSAttributeDescription()
        mfgDateAttr.name = "mfgDate"
        mfgDateAttr.attributeType = .stringAttributeType
        mfgDateAttr.isOptional = true

        let expDateAttr = NSAttributeDescription()
        expDateAttr.name = "expDate"
        expDateAttr.attributeType = .stringAttributeType
        expDateAttr.isOptional = true

        let scanDateAttr = NSAttributeDescription()
        scanDateAttr.name = "scanDate"
        scanDateAttr.attributeType = .dateAttributeType
        scanDateAttr.isOptional = false

        let confidenceScoreAttr = NSAttributeDescription()
        confidenceScoreAttr.name = "confidenceScore"
        confidenceScoreAttr.attributeType = .doubleAttributeType
        confidenceScoreAttr.isOptional = true

        let rawScannedTextAttr = NSAttributeDescription()
        rawScannedTextAttr.name = "rawScannedText"
        rawScannedTextAttr.attributeType = .stringAttributeType
        rawScannedTextAttr.isOptional = true

        entity.properties = [
            idAttr, medicineNameAttr, mfgDateAttr, expDateAttr, 
            scanDateAttr, confidenceScoreAttr, rawScannedTextAttr
        ]

        model.entities = [entity]

        container = NSPersistentContainer(name: "MediScanModel", managedObjectModel: model)
        
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        
        // Security & Stability: Enable automatic lightweight migration and data protection
        if let description = container.persistentStoreDescriptions.first {
            description.setOption(true as NSNumber, forKey: NSMigratePersistentStoresAutomaticallyOption)
            description.setOption(true as NSNumber, forKey: NSInferMappingModelAutomaticallyOption)
            description.setOption(FileProtectionType.completeUntilFirstUserAuthentication as NSObject, forKey: NSPersistentStoreFileProtectionKey)
        }

        container.loadPersistentStores { (storeDescription, error) in
            if let error = error as NSError? {
                print("MediScan CoreData Error: \(error), \(error.userInfo)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergePolicy.mergeByPropertyObjectTrump
    }
}

// Manually define the NSManagedObject class for MedicineScan
@objc(MedicineScan)
public class MedicineScan: NSManagedObject {
    @NSManaged public var id: UUID?
    @NSManaged public var medicineName: String?
    @NSManaged public var mfgDate: String?
    @NSManaged public var expDate: String?
    @NSManaged public var scanDate: Date?
    @NSManaged public var confidenceScore: Double
    @NSManaged public var rawScannedText: String?
}

extension MedicineScan: Identifiable {}

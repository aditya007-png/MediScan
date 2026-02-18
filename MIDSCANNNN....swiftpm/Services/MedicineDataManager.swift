import Foundation
import CoreData

@MainActor
class MedicineDataManager: ObservableObject {
    static let shared = MedicineDataManager()
    
    private let container = PersistenceController.shared.container
    private let viewContext = PersistenceController.shared.container.viewContext
    
    @Published var savedScans: [MedicineScan] = []
    
    private init() {
        fetchScans()
    }
    
    func fetchScans() {
        let request: NSFetchRequest<MedicineScan> = NSFetchRequest(entityName: "MedicineScan")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \MedicineScan.scanDate, ascending: false)]
        
        do {
            savedScans = try viewContext.fetch(request)
            print("MediScan Storage: Fetched \(savedScans.count) scans.")
        } catch {
            print("MediScan Storage Error: Fetch failed -> \(error)")
        }
    }
    
    func saveScan(medicineName: String, mfgDate: String?, expDate: String?, confidence: Float, rawText: String?) {
        let newScan = MedicineScan(context: viewContext)
        newScan.id = UUID()
        newScan.medicineName = medicineName
        newScan.mfgDate = mfgDate
        newScan.expDate = expDate
        newScan.scanDate = Date()
        newScan.confidenceScore = Double(confidence)
        newScan.rawScannedText = rawText
        
        saveContext()
        fetchScans() // Refresh list
    }
    
    func deleteScan(_ scan: MedicineScan) {
        viewContext.delete(scan)
        saveContext()
        fetchScans()
    }
    
    private func saveContext() {
        if viewContext.hasChanges {
            do {
                try viewContext.save()
                print("MediScan Storage: Successfully saved scan to CoreData.")
            } catch {
                print("MediScan Storage Error: Save failed -> \(error)")
            }
        }
    }
    
    // MARK: - Backup & Restore (JSON)
    
    func exportToJSON() -> URL? {
        let exportableScans = savedScans.map { scan in
            [
                "id": scan.id?.uuidString ?? "",
                "medicineName": scan.medicineName ?? "Unknown",
                "mfgDate": scan.mfgDate ?? "",
                "expDate": scan.expDate ?? "",
                "scanDate": scan.scanDate?.description ?? "",
                "confidenceScore": scan.confidenceScore,
                "rawScannedText": scan.rawScannedText ?? ""
            ]
        }
        
        do {
            let data = try JSONSerialization.data(withJSONObject: exportableScans, options: .prettyPrinted)
            let path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("mediscan_backup.json")
            try data.write(to: path)
            print("MediScan Storage: Backup created at \(path)")
            return path
        } catch {
            print("MediScan Storage Error: Backup failed -> \(error)")
            return nil
        }
    }
    
    func importFromJSON(url: URL) {
        do {
            let data = try Data(contentsOf: url)
            if let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                for item in json {
                    let newScan = MedicineScan(context: viewContext)
                    newScan.id = UUID(uuidString: item["id"] as? String ?? "") ?? UUID()
                    newScan.medicineName = item["medicineName"] as? String ?? "Unknown"
                    newScan.mfgDate = item["mfgDate"] as? String
                    newScan.expDate = item["expDate"] as? String
                    newScan.scanDate = ISO8601DateFormatter().date(from: item["scanDate"] as? String ?? "") ?? Date()
                    newScan.confidenceScore = item["confidenceScore"] as? Double ?? 0.0
                    newScan.rawScannedText = item["rawScannedText"] as? String
                }
                saveContext()
                fetchScans()
                print("MediScan Storage: Restore complete.")
            }
        } catch {
            print("MediScan Storage Error: Restore failed -> \(error)")
        }
    }
}

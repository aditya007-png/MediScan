import Foundation

@MainActor
class DataManager: ObservableObject {
    @Published var medicines: [Medicine] = []
    @Published var emergencyGuides: [EmergencyGuide] = []
    @Published var medicineDatabase: [MedicineDBItem] = []
    @Published var favoriteMedicineIDs: Set<Int> = []
    
    static let shared = DataManager()
    
    private let favoritesKey = "favoriteMedicineIDs"
    
    private init() {
        print("MediScan Log: DataManager init started")
        loadMedicines()
        loadEmergencyGuides()
        loadMedicineDatabase()
        loadFavorites()
        print("MediScan Log: DataManager init completed")
    }
    
    func removeMedicine(id: String) {
        medicines.removeAll { $0.id == id }
        print("MediScan Log: Removed medicine with ID: \(id)")
    }
    
    func clearAllMedicines() {
        medicines.removeAll()
        print("MediScan Log: Cleared all medicines.")
    }
    
    func loadMedicines() {
        Task.detached(priority: .background) {
            print("MediScan Log: Loading medicines...")
            guard let url = Bundle.main.url(forResource: "medicines", withExtension: "json") else {
                print("MediScan Log: Could not find medicines.json in Bundle.")
                return
            }
            
            do {
                let data = try Data(contentsOf: url)
                let decoder = JSONDecoder()
                let loadedMedicines = try decoder.decode([Medicine].self, from: data)
                
                await MainActor.run {
                    self.medicines = loadedMedicines
                    print("MediScan Log: Loaded \(self.medicines.count) medicines.")
                }
            } catch {
                print("MediScan Log: Error loading medicines: \(error)")
            }
        }
    }
    
    func loadEmergencyGuides() {
        Task.detached(priority: .background) {
            print("MediScan Log: Loading emergency guides...")
            guard let url = Bundle.main.url(forResource: "emergency_guides", withExtension: "json") else {
                print("MediScan Log: Could not find emergency_guides.json in Bundle.")
                return
            }
            
            do {
                let data = try Data(contentsOf: url)
                let decoder = JSONDecoder()
                let loadedGuides = try decoder.decode([EmergencyGuide].self, from: data)
                
                await MainActor.run {
                    self.emergencyGuides = loadedGuides
                    print("MediScan Log: Loaded \(self.emergencyGuides.count) emergency guides.")
                }
            } catch {
                print("MediScan Log: Error loading emergency guides: \(error)")
            }
        }
    }
    
    func loadMedicineDatabase() {
        Task.detached(priority: .background) {
            print("MediScan Log: Loading medicine database...")
            guard let url = Bundle.main.url(forResource: "medicine_database", withExtension: "json") else {
                print("MediScan Log: Could not find medicine_database.json in Bundle.")
                return
            }
            
            do {
                let data = try Data(contentsOf: url)
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let loadedDatabase = try decoder.decode([MedicineDBItem].self, from: data)
                
                await MainActor.run {
                    self.medicineDatabase = loadedDatabase
                    print("MediScan Log: Loaded \(self.medicineDatabase.count) database items.")
                }
            } catch {
                print("MediScan Log: Error loading medicine database: \(error)")
            }
        }
    }
    
    private func loadFavorites() {
        if let savedFavorites = UserDefaults.standard.array(forKey: favoritesKey) as? [Int] {
            favoriteMedicineIDs = Set(savedFavorites)
        }
    }
    
    func toggleFavorite(id: Int) {
        if favoriteMedicineIDs.contains(id) {
            favoriteMedicineIDs.remove(id)
        } else {
            favoriteMedicineIDs.insert(id)
        }
        saveFavorites()
    }
    
    func isFavorite(id: Int) -> Bool {
        return favoriteMedicineIDs.contains(id)
    }
    
    private func saveFavorites() {
        UserDefaults.standard.set(Array(favoriteMedicineIDs), forKey: favoritesKey)
    }
}

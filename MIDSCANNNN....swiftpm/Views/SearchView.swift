import SwiftUI

struct SearchView: View {
    @ObservedObject var dataManager = DataManager.shared
    @State private var searchText = ""
    
    // IDs for common medicines to suggest
    let commonMedicineIDs: Set<Int> = [1, 2, 7, 9, 20, 24, 37, 43, 48, 55] // Paracetamol, Ibuprofen, Amoxicillin, Cipro, Metformin, Amlodipine, Salbutamol, Omeprazole, Sertraline, Levetiracetam
    
    var filteredMedicines: [MedicineDBItem] {
        if searchText.isEmpty {
             return dataManager.medicineDatabase.sorted { $0.genericName < $1.genericName }
        } else {
            return dataManager.medicineDatabase.filter { medicine in
                medicine.matches(query: searchText)
            }.sorted { $0.genericName < $1.genericName }
        }
    }
    
    var suggestedMedicines: [MedicineDBItem] {
        return dataManager.medicineDatabase.filter { commonMedicineIDs.contains($0.id) }
            .sorted { $0.genericName < $1.genericName }
    }
    
    var body: some View {
        List {
            if searchText.isEmpty {
                // Suggestions Section
                Section {
                    ForEach(suggestedMedicines) { medicine in
                        MedicineRow(medicine: medicine)
                    }
                } header: {
                    Text("Common Medicines")
                        .font(.subheadline)
                        .foregroundColor(Theme.secondary)
                }
                
                // All Medicines Section
                Section {
                    ForEach(filteredMedicines) { medicine in
                        MedicineRow(medicine: medicine)
                    }
                    
                    // Total database count at the end
                    HStack {
                        Spacer()
                        Text("Total \(dataManager.medicineDatabase.count) medicines available")
                            .font(.footnote)
                            .foregroundColor(.gray)
                            .italic()
                        Spacer()
                    }
                    .padding(.vertical, 10)
                    .listRowBackground(Color.clear)
                } header: {
                    Text("All Medicines")
                        .font(.subheadline)
                        .foregroundColor(Theme.secondary)
                }
            } else {
                // Search Results
                Section {
                    ForEach(filteredMedicines) { medicine in
                        MedicineRow(medicine: medicine)
                    }
                } footer: {
                    if !filteredMedicines.isEmpty {
                        Text("Showing \(filteredMedicines.count) matches")
                            .font(.footnote)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        .listStyle(.insetGrouped) // Better for sections
        .navigationTitle("Medicines")
        .searchable(text: $searchText, prompt: "Search name, brand, or use")
        .overlay(
            Group {
                if !searchText.isEmpty && filteredMedicines.isEmpty {
                    VStack(spacing: 15) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("No results found")
                            .font(.headline)
                            .foregroundColor(.gray)
                    }
                }
            }
        )
    }
}

// Extracted Row View for reuse
struct MedicineRow: View {
    let medicine: MedicineDBItem
    
    var body: some View {
        NavigationLink(destination: MedicineDBDetailView(medicine: medicine)) {
            HStack(spacing: 15) {
                // Icon
                ImageHelper.image(for: medicine.inferredImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(medicine.genericName)
                        .font(.body)
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.textPrimary)
                    
                    HStack(spacing: 6) {
                        if let brand = medicine.brandName, !brand.isEmpty {
                             Text(brand)
                                .font(.caption)
                                .foregroundColor(Theme.textSecondary)
                                .padding(.trailing, 4)
                        }
                        
                        Text(medicine.category)
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(Theme.textSecondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Theme.secondary.opacity(0.1))
                            .cornerRadius(4)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }
}

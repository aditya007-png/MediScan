import SwiftUI

struct MedicineDatabaseView: View {
    @StateObject private var dataManager = DataManager.shared
    @State private var searchText = ""
    @State private var selectedCategory: String? = nil
    @State private var showDisclaimer = false
    @AppStorage("hasSeenDBDisclaimer") private var hasSeenDisclaimer = false
    
    let categories = ["Analgesic", "Antibiotic", "Antidiabetic", "Antihypertensive", "Antidepressant", "Antihistamine", "Asthma", "Cardiac", "Emergency", "Vitamin"]
    
    var filteredMedicines: [MedicineDBItem] {
        return dataManager.medicineDatabase.filter { medicine in
            let matchesSearch = searchText.isEmpty || medicine.matches(query: searchText)
            let matchesCategory = selectedCategory == nil || medicine.category == selectedCategory
            return matchesSearch && matchesCategory
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Medicine Database")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.textPrimary)
                Spacer()
            }
            .padding()
            .background(Color.white)
            
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                TextField("Search generic name, class...", text: $searchText)
                    .foregroundColor(Theme.textPrimary)
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
            .padding(.horizontal)
            .padding(.bottom, 10)
            
            // Category Filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    CategoryChip(title: "All", isSelected: selectedCategory == nil) {
                        selectedCategory = nil
                    }
                    
                    ForEach(categories, id: \.self) { category in
                        CategoryChip(title: category, isSelected: selectedCategory == category) {
                            selectedCategory = category
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.bottom, 10)
            
            // List
            ScrollView {
                LazyVStack(spacing: 15) {
                    if filteredMedicines.isEmpty {
                        VStack(spacing: 15) {
                            Image(systemName: "doc.text.magnifyingglass")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                            Text("No medicines found.")
                                .font(.headline)
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 50)
                    } else {
                        ForEach(filteredMedicines) { medicine in
                            NavigationLink(destination: MedicineDBDetailView(medicine: medicine)) {
                                MedicineDBCard(medicine: medicine)
                            }
                        }
                    }
                }
                .padding()
            }
        }
        .background(Theme.background.edgesIgnoringSafeArea(.all))
        .onAppear {
            if !hasSeenDisclaimer {
                showDisclaimer = true
            }
        }
        .sheet(isPresented: $showDisclaimer) {
            DisclaimerView(showDisclaimer: $showDisclaimer)
        }
    }
}

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 15)
                .padding(.vertical, 8)
                .background(isSelected ? Theme.primary : Color.white)
                .foregroundColor(isSelected ? .white : Theme.textPrimary)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Theme.primary : Color.gray.opacity(0.3), lineWidth: 1)
                )
        }
    }
}

struct MedicineDBCard: View {
    let medicine: MedicineDBItem
    @ObservedObject var dataManager = DataManager.shared
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(medicine.genericName)
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
                
                Text(medicine.category)
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Theme.primary.opacity(0.1))
                    .cornerRadius(4)
            }
            
            Spacer()
            
            if dataManager.isFavorite(id: medicine.id) {
                Image(systemName: "heart.fill")
                    .foregroundColor(.red)
            } else {
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
                    .font(.caption)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(Theme.cornerRadius)
        .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

struct DisclaimerView: View {
    @Binding var showDisclaimer: Bool
    @AppStorage("hasSeenDBDisclaimer") private var hasSeenDisclaimer = false
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.shield.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            
            Text("Medical Disclaimer")
                .font(.title)
                .fontWeight(.bold)
            
            Text("This app database is for informational purposes only and is NOT a substitute for professional medical advice, diagnosis, or treatment.\n\nAlways seek the advice of your physician or other qualified health provider with any questions you may have regarding a medical condition.")
                .multilineTextAlignment(.center)
                .padding()
            
            Button(action: {
                hasSeenDisclaimer = true
                showDisclaimer = false
            }) {
                Text("I Understand")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Theme.primary)
                    .cornerRadius(10)
            }
            .padding(.horizontal)
        }
        .padding()
    }
}

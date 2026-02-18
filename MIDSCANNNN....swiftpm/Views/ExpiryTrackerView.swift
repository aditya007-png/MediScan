import SwiftUI

struct MedicineExpiry: Identifiable, Codable {
    var id = UUID()
    var medicineName: String
    var expiryDate: Date
    
    var isExpired: Bool {
        expiryDate < Date()
    }
    
    var isExpiringSoon: Bool {
        let thirtyDays = 86400.0 * 30
        return !isExpired && expiryDate.timeIntervalSinceNow < thirtyDays
    }
}

struct ExpiryTrackerView: View {
    @State private var items: [MedicineExpiry] = []
    @State private var showAddSheet = false
    
    private let expiryKey = "savedExpiries"
    
    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 0) {
                if items.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "calendar.badge.exclamationmark")
                            .font(.system(size: 80))
                            .foregroundStyle(Theme.primaryGradient)
                            .opacity(0.3)
                        
                        VStack(spacing: 8) {
                            Text("No Expiry Records")
                                .font(.title3)
                                .bold()
                            Text("Keep track of your meds by adding their expiry dates.")
                                .font(.subheadline)
                                .foregroundColor(Theme.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(items) { item in
                            ExpiryRow(item: item)
                        }
                        .onDelete(perform: deleteItems)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                    .listStyle(PlainListStyle())
                }
                
                Spacer()
                
                Button(action: { showAddSheet = true }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add Expiry Date")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Theme.primaryGradient)
                    .cornerRadius(Theme.cornerRadius)
                    .padding()
                    .shadow(color: Theme.primary.opacity(0.3), radius: 10, x: 0, y: 5)
                }
            }
        }
        .navigationTitle("Expiry Tracker")
        .sheet(isPresented: $showAddSheet) {
            AddExpiryView { newItem in
                items.append(newItem)
                saveItems()
                NotificationManager.shared.scheduleExpiryAlert(for: newItem)
            }
        }
        .onAppear(perform: loadItems)
    }
    
    private func deleteItems(at offsets: IndexSet) {
        offsets.forEach { index in
            let item = items[index]
            NotificationManager.shared.cancelExpiryAlert(id: item.id)
        }
        items.remove(atOffsets: offsets)
        saveItems()
    }
    
    private func saveItems() {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: expiryKey)
        }
    }
    
    private func loadItems() {
        if let data = UserDefaults.standard.data(forKey: expiryKey),
           let decoded = try? JSONDecoder().decode([MedicineExpiry].self, from: data) {
            items = decoded
        }
    }
}

struct ExpiryRow: View {
    let item: MedicineExpiry
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(statusColor.opacity(0.1))
                    .frame(width: 45, height: 45)
                
                Image(systemName: "pills.circle.fill")
                    .foregroundColor(statusColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.medicineName)
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
                
                Text("Expires: \(item.expiryDate, style: .date)")
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
            }
            
            Spacer()
            
            Text(statusText)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(statusColor)
                .cornerRadius(6)
        }
        .padding()
        .background(Theme.cardBackground)
        .cornerRadius(Theme.cornerRadius)
        .shadow(color: Theme.shadow, radius: 5, x: 0, y: 2)
        .padding(.vertical, 4)
    }
    
    private var statusColor: Color {
        if item.isExpired { return Theme.error }
        if item.isExpiringSoon { return .orange }
        return Theme.success
    }
    
    private var statusText: String {
        if item.isExpired { return "EXPIRED" }
        if item.isExpiringSoon { return "EXPIRING SOON" }
        return "OK"
    }
}

struct AddExpiryView: View {
    @Environment(\.dismiss) var dismiss
    @State private var medicineName = ""
    @State private var expiryDate = Date()
    
    var onSave: (MedicineExpiry) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Medicine Info")) {
                    TextField("Medicine Name", text: $medicineName)
                }
                
                Section(header: Text("Expiration")) {
                    DatePicker("Expiry Date", selection: $expiryDate, displayedComponents: .date)
                }
            }
            .navigationTitle("Add Expiry Record")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let newItem = MedicineExpiry(medicineName: medicineName, expiryDate: expiryDate)
                        onSave(newItem)
                        dismiss()
                    }
                    .disabled(medicineName.isEmpty)
                }
            }
        }
    }
}

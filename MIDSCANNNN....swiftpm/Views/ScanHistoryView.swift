import SwiftUI

struct ScanHistoryView: View {
    @ObservedObject var dataManager = MedicineDataManager.shared
    @State private var showingDeleteAlert = false
    @State private var scanToDelete: MedicineScan?
    @State private var showingBackupAction = false
    
    var body: some View {
        List {
            if dataManager.savedScans.isEmpty {
                EmptyHistoryView()
            } else {
                ForEach(dataManager.savedScans) { scan in
                    ScanHistoryRow(scan: scan)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                scanToDelete = scan
                                showingDeleteAlert = true
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
        }
        .navigationTitle("Scan History")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingBackupAction = true }) {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .confirmationDialog("Data Options", isPresented: $showingBackupAction) {
            Button("Export JSON Backup") {
                if let url = dataManager.exportToJSON() {
                    // In a real app, show a Share Sheet here
                    print("Backup exported to: \(url)")
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert("Delete Scan?", isPresented: $showingDeleteAlert, presenting: scanToDelete) { scan in
            Button("Delete", role: .destructive) {
                dataManager.deleteScan(scan)
            }
            Button("Cancel", role: .cancel) {}
        } message: { scan in
            Text("This will permanently remove the record for \(scan.medicineName ?? "this medicine").")
        }
    }
}

struct ScanHistoryRow: View {
    let scan: MedicineScan
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(scan.medicineName ?? "Unknown Medicine")
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
                Spacer()
                Text(formatDate(scan.scanDate))
                    .font(.caption2)
                    .foregroundColor(Theme.textSecondary)
            }
            
            HStack(spacing: 12) {
                if let mfg = scan.mfgDate {
                    Label(mfg, systemImage: "calendar")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.purple.opacity(0.1))
                        .foregroundColor(.purple)
                        .cornerRadius(6)
                }
                
                if let exp = scan.expDate {
                    Label(exp, systemImage: "exclamationmark.circle")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.red.opacity(0.1))
                        .foregroundColor(.red)
                        .cornerRadius(6)
                }
            }
            
            if let raw = scan.rawScannedText, !raw.isEmpty {
                Text("OCRed: \(raw.prefix(50))...")
                    .font(.system(size: 8))
                    .foregroundColor(Theme.textSecondary.opacity(0.5))
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
struct EmptyHistoryView: View {
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 60))
                .foregroundColor(Theme.secondary.opacity(0.3))
            Text("No Scans Yet")
                .font(.headline)
                .foregroundColor(Theme.textSecondary)
            Text("Your scanned medicines will appear here for permanent reference.")
                .font(.subheadline)
                .foregroundColor(Theme.textSecondary.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .frame(maxWidth: .infinity, minHeight: 400)
    }
}

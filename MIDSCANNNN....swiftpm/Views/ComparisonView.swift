import SwiftUI

struct ComparisonView: View {
    @State private var selectedMed1: MedicineDBItem?
    @State private var selectedMed2: MedicineDBItem?
    
    @ObservedObject var dataManager = DataManager.shared
    
    var sortedMedicines: [MedicineDBItem] {
        dataManager.medicineDatabase.sorted { 
            ($0.brandName ?? $0.genericName) < ($1.brandName ?? $1.genericName)
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.edgesIgnoringSafeArea(.all)
                
                ScrollView {
                    VStack(spacing: 25) {
                        // MARK: - Selection Header
                        HStack(spacing: 20) {
                            SelectionCard(
                                title: "Medicine 1",
                                selection: $selectedMed1,
                                options: sortedMedicines,
                                gradient: Theme.primaryGradient
                            )
                            
                            SelectionCard(
                                title: "Medicine 2",
                                selection: $selectedMed2,
                                options: sortedMedicines,
                                gradient: Theme.secondaryGradient
                            )
                        }
                        .padding(.horizontal)
                        .padding(.top, 10)
                        
                        if selectedMed1 != nil || selectedMed2 != nil {
                            // MARK: - Comparison Details
                            VStack(spacing: 0) {
                                ComparisonHeaderRow()
                                
                                Group {
                                    ComparisonRow(title: "Brand", val1: selectedMed1?.brandName ?? "N/A", val2: selectedMed2?.brandName ?? "N/A")
                                    ComparisonRow(title: "Generic", val1: selectedMed1?.genericName ?? "", val2: selectedMed2?.genericName ?? "")
                                    ComparisonRow(title: "Category", val1: selectedMed1?.category ?? "", val2: selectedMed2?.category ?? "")
                                    ComparisonRow(title: "Drug Class", val1: selectedMed1?.drugClass ?? "", val2: selectedMed2?.drugClass ?? "")
                                }
                                
                                Group {
                                    ComparisonRow(title: "Dosage", val1: selectedMed1?.adultDoseCommon ?? "", val2: selectedMed2?.adultDoseCommon ?? "")
                                    
                                    ComparisonRow(
                                        title: "Price",
                                        val1: selectedMed1?.approxPrice ?? "N/A",
                                        val2: selectedMed2?.approxPrice ?? "N/A",
                                        isHighlighted: true,
                                        highlight1: isLowerPrice(selectedMed1?.approxPrice, than: selectedMed2?.approxPrice),
                                        highlight2: isLowerPrice(selectedMed2?.approxPrice, than: selectedMed1?.approxPrice)
                                    )
                                    
                                    ComparisonRow(
                                        title: "Prescription",
                                        val1: (selectedMed1?.prescriptionRequired ?? false) ? "Required" : "Not Required",
                                        val2: (selectedMed2?.prescriptionRequired ?? false) ? "Required" : "Not Required",
                                        isBadge: true
                                    )
                                }
                                
                                Group {
                                    ComparisonRow(
                                        title: "Side Effects",
                                        val1: selectedMed1?.commonSideEffects.joined(separator: ", ") ?? "",
                                        val2: selectedMed2?.commonSideEffects.joined(separator: ", ") ?? ""
                                    )
                                    ComparisonRow(
                                        title: "Serious Risks",
                                        val1: selectedMed1?.seriousRisks.joined(separator: ", ") ?? "",
                                        val2: selectedMed2?.seriousRisks.joined(separator: ", ") ?? ""
                                    )
                                }
                            }
                            .background(Theme.cardBackground)
                            .cornerRadius(Theme.cornerRadius)
                            .shadow(color: Theme.shadow, radius: 10, x: 0, y: 5)
                            .padding(.horizontal)
                        } else {
                            // MARK: - Empty State
                            VStack(spacing: 20) {
                                Image(systemName: "arrow.left.and.right.circle.fill")
                                    .font(.system(size: 80))
                                    .foregroundStyle(Theme.primaryGradient)
                                    .opacity(0.2)
                                
                                Text("Select two medicines to compare their features, prices, and safety.")
                                    .font(.headline)
                                    .foregroundColor(Theme.textSecondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)
                            }
                            .padding(.vertical, 100)
                        }
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("Compare")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // Helper to determine lower price for highlighting
    private func isLowerPrice(_ p1: String?, than p2: String?) -> Bool {
        guard let p1 = p1, let p2 = p2 else { return false }
        
        // Simple extraction of the first number found in the price string
        func extractPrice(_ s: String) -> Double? {
            let digits = s.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
            return Double(digits)
        }
        
        if let val1 = extractPrice(p1), let val2 = extractPrice(p2) {
            return val1 < val2
        }
        return false
    }
}

// MARK: - Helper Views

struct SelectionCard: View {
    let title: String
    @Binding var selection: MedicineDBItem?
    let options: [MedicineDBItem]
    let gradient: LinearGradient
    
    var body: some View {
        Menu {
            Button("Select None") { selection = nil }
            Divider()
            ForEach(options) { med in
                Button(med.brandName ?? med.genericName) {
                    selection = med
                }
            }
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white.opacity(0.8))
                
                HStack {
                    Text(selection?.brandName ?? selection?.genericName ?? "Select")
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(gradient)
            .cornerRadius(15)
            .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 3)
        }
    }
}

struct ComparisonHeaderRow: View {
    var body: some View {
        HStack {
            Text("Feature")
                .frame(width: 90, alignment: .leading)
            Spacer()
            Text("Medicine 1")
                .frame(maxWidth: .infinity)
            Divider()
            Text("Medicine 2")
                .frame(maxWidth: .infinity)
        }
        .font(.caption)
        .fontWeight(.bold)
        .foregroundColor(Theme.textSecondary)
        .padding()
        .background(Color.gray.opacity(0.05))
    }
}

struct ComparisonRow: View {
    let title: String
    let val1: String
    let val2: String
    var isHighlighted: Bool = false
    var highlight1: Bool = false
    var highlight2: Bool = false
    var isBadge: Bool = false
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Theme.textSecondary)
                    .frame(width: 90, alignment: .leading)
                
                Spacer()
                
                Group {
                    if isBadge {
                        BadgeText(text: val1)
                    } else {
                        Text(val1)
                            .font(.system(size: 14))
                            .foregroundColor(highlight1 ? Theme.success : Theme.textPrimary)
                            .fontWeight(highlight1 ? .bold : .regular)
                    }
                }
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                
                Divider()
                    .frame(height: 20)
                
                Group {
                    if isBadge {
                        BadgeText(text: val2)
                    } else {
                        Text(val2)
                            .font(.system(size: 14))
                            .foregroundColor(highlight2 ? Theme.success : Theme.textPrimary)
                            .fontWeight(highlight2 ? .bold : .regular)
                    }
                }
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
            }
            .padding()
            
            Divider()
                .padding(.leading, 16)
        }
    }
}

struct BadgeText: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.caption2)
            .fontWeight(.bold)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(text.contains("Required") ? Theme.error.opacity(0.1) : Color.green.opacity(0.1))
            .foregroundColor(text.contains("Required") ? Theme.error : Color.green)
            .cornerRadius(8)
    }
}

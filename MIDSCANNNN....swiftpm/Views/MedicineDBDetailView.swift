import SwiftUI

struct MedicineDBDetailView: View {
    let medicine: MedicineDBItem
    @ObservedObject var dataManager = DataManager.shared
    
    // Scanned dates (Optional, passed from ScannerView)
    var scannedMFG: String? = nil
    var scannedEXP: String? = nil
    
    @State private var showScannedInfo = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // MARK: - Header Section with Background
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(gradient: Gradient(colors: [Theme.primary.opacity(0.1), Theme.background]), startPoint: .top, endPoint: .bottom)
                        .frame(height: 240)
                    
                    // Medicine Image
                    ImageHelper.image(for: medicine.inferredImageName)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 180)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.trailing, 20)
                        .padding(.bottom, 20)
                        .opacity(0.8)
                        
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(medicine.genericName)
                                    .font(.system(size: 32, weight: .bold)) // Modern clean font
                                    .foregroundColor(Theme.textPrimary)
                                
                                if let brand = medicine.brandName, !brand.isEmpty {
                                    Text("Brand: \(brand)")
                                        .font(.title3)
                                        .fontWeight(.medium)
                                        .foregroundColor(Theme.textSecondary)
                                }
                            }
                            Spacer()
                            
                            // Favorite Button
                            Button(action: {
                                dataManager.toggleFavorite(id: medicine.id)
                            }) {
                                Image(systemName: dataManager.isFavorite(id: medicine.id) ? "heart.fill" : "heart")
                                    .font(.title2)
                                    .foregroundColor(dataManager.isFavorite(id: medicine.id) ? .red : .gray)
                                    .padding(12)
                                    .background(Color.white)
                                    .clipShape(Circle())
                                    .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                            }
                        }
                        
                        // Tags/Badges
                        HStack(spacing: 8) {
                            MedicalStatusBadge(text: medicine.category, color: Theme.primary)
                            
                            if medicine.prescriptionRequired {
                                MedicalStatusBadge(text: "Prescription", color: .orange)
                            } else {
                                MedicalStatusBadge(text: "OTC", color: .green)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
                .padding(.top, 0) // Extend to top if possible, depending on nav bar
                
                VStack(alignment: .leading, spacing: 20) {
                    // MARK: - Scanned Info (Conditional)
                    if scannedMFG != nil || scannedEXP != nil {
                        InfoSection(title: "Scanned Information", backgroundColor: Color.purple.opacity(0.05)) {
                            VStack(spacing: 0) {
                                if let mfg = scannedMFG {
                                    DetailRow(icon: "calendar.badge.clock", title: "Manufactured On", content: mfg, iconColor: .purple)
                                }
                                
                                if scannedMFG != nil && scannedEXP != nil {
                                    Divider()
                                        .padding(.horizontal, 16)
                                        .background(Color.purple.opacity(0.1))
                                }
                                
                                if let exp = scannedEXP {
                                    DetailRow(icon: "calendar.badge.exclamationmark", title: "Expiry Date", content: exp, iconColor: .purple)
                                }
                            }
                        }
                        .opacity(showScannedInfo ? 1 : 0)
                        .offset(y: showScannedInfo ? 0 : 10)
                        .onAppear {
                            withAnimation(.easeOut(duration: 0.6)) {
                                showScannedInfo = true
                            }
                        }
                    }
                    
                    // MARK: - Serious Risks Warning
                    if !medicine.seriousRisks.isEmpty {
                        WarningCard(risks: medicine.seriousRisks)
                    }
                    
                    // MARK: - Key Information Cards
                    VStack(spacing: 16) {
                        InfoSection(title: "Overview") {
                            DetailRow(icon: "cross.case.fill", title: "Primary Uses", content: medicine.primaryUses.joined(separator: ", "))
                            Divider()
                            DetailRow(icon: "pills.fill", title: "Drug Class", content: medicine.drugClass)
                            Divider()
                            DetailRow(icon: "text.book.closed.fill", title: "Mechanism", content: medicine.mechanismOfAction)
                        }
                        
                        InfoSection(title: "Usage & Safety") {
                             DetailRow(icon: "scalemass.fill", title: "Dosage (Adult)", content: medicine.adultDoseCommon)
                             Divider()
                             DetailRow(icon: "exclamationmark.circle.fill", title: "Side Effects", content: medicine.commonSideEffects.joined(separator: ", "), iconColor: .orange)
                             Divider()
                             DetailRow(icon: "hand.raised.fill", title: "Contraindications", content: medicine.contraindications.joined(separator: ", "), iconColor: .red)
                        }

                        if let price = medicine.approxPrice {
                            VStack(spacing: 16) {
                                Divider()
                                    .padding(.vertical, 8)
                                
                                InfoSection(title: "Approximate Price", backgroundColor: Color.green.opacity(0.03)) {
                                    PriceRow(price: price)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                Spacer(minLength: 50)
            }
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Helper Views

struct InfoSection<Content: View>: View {
    let title: String
    let content: Content
    let backgroundColor: Color
    
    init(title: String, backgroundColor: Color = Theme.cardBackground, @ViewBuilder content: () -> Content) {
        self.title = title
        self.backgroundColor = backgroundColor
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(Theme.textSecondary)
                .padding(.leading, 4)
            
            VStack(spacing: 0) {
                content
            }
            .background(backgroundColor)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
        }
    }
}

struct PriceRow: View {
    let price: String
    
    var body: some View {
        HStack(alignment: .center, spacing: 15) {
            Image(systemName: "indianrupeesign.circle.fill")
                .font(.title2)
                .foregroundColor(.green)
                .frame(width: 24, height: 24)
                .padding(8)
                .background(Color.green.opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Market Price")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(Theme.textSecondary)
                
                HStack(spacing: 2) {
                    Text("₹")
                        .font(.system(size: 20, weight: .bold)) // Larger and bold
                    Text(price.replacingOccurrences(of: "₹", with: ""))
                        .font(.system(size: 20, weight: .bold)) // Larger and bold
                }
                .foregroundColor(Theme.textPrimary)
            }
            Spacer()
        }
        .padding(16)
    }
}

struct DetailRow: View {
    let icon: String
    let title: String
    let content: String
    var iconColor: Color = Theme.primary
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            Image(systemName: icon)
                .font(.body)
                .foregroundColor(iconColor)
                .frame(width: 24, height: 24)
                .padding(8)
                .background(iconColor.opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(Theme.textSecondary)
                
                Text(content)
                    .font(.body)
                    .foregroundColor(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding(16)
    }
}

struct MedicalStatusBadge: View {
    let text: String
    let color: Color
    
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 10, weight: .bold))
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.1))
            .cornerRadius(8)
    }
}

struct WarningCard: View {
    let risks: [String]
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.title3)
                .foregroundColor(.red)
                .padding(.top, 2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("SERIOUS RISKS")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.red)
                    .padding(.bottom, 2)
                
                ForEach(risks, id: \.self) { risk in
                    Text("• \(risk)")
                        .font(.callout)
                        .foregroundColor(Theme.textPrimary)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.red.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.red.opacity(0.15), lineWidth: 1)
        )
    }
}

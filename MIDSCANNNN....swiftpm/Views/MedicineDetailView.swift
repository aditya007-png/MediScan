import SwiftUI

struct MedicineDetailView: View {
    let medicine: Medicine
    @State private var animate = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header with Image and Basic Info
                HStack(spacing: 20) {
                    Circle()
                        .fill(Theme.secondary.opacity(0.1))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Image(systemName: "pills.fill")
                                .font(.system(size: 40))
                                .foregroundColor(Theme.secondary)
                        )
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Text(medicine.name)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Theme.textPrimary)
                        
                        Text(medicine.genericName)
                            .font(.headline)
                            .foregroundColor(Theme.secondary)
                    }
                }
                .padding(.horizontal)
                .scaleEffect(animate ? 1 : 0.9)
                .opacity(animate ? 1 : 0)
                
                // Description Section
                DetailSection(title: "Overview", content: medicine.description)
                
                // Uses Section
                VStack(alignment: .leading, spacing: 10) {
                    Text("Common Uses")
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)
                        .padding(.horizontal)
                    
                    ForEach(medicine.uses, id: \.self) { use in
                        HStack(alignment: .top) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Theme.success)
                            Text(use)
                                .font(.body)
                                .foregroundColor(Theme.textSecondary)
                        }
                        .padding(.horizontal)
                    }
                }
                
                // Side Effects Section
                VStack(alignment: .leading, spacing: 10) {
                    Text("Side Effects")
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)
                        .padding(.horizontal)
                    
                    ForEach(medicine.sideEffects, id: \.self) { effect in
                        HStack(alignment: .top) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(Theme.warning)
                            Text(effect)
                                .font(.body)
                                .foregroundColor(Theme.textSecondary)
                        }
                        .padding(.horizontal)
                    }
                }
                
                // Dosage Section
                DetailSection(title: "Dosage Info", content: medicine.dosage)
                
                // Storage Section
                DetailSection(title: "Storage Directions", content: medicine.storage)
                
                // Safety Warnings
                VStack(alignment: .leading, spacing: 10) {
                    Text("Safety Warnings")
                        .font(.headline)
                        .foregroundColor(Theme.error)
                        .padding(.horizontal)
                    
                    ForEach(medicine.warnings, id: \.self) { warning in
                        HStack(alignment: .top) {
                            Image(systemName: "nosign")
                                .foregroundColor(Theme.error)
                            Text(warning)
                                .font(.body)
                                .foregroundColor(Theme.textSecondary)
                        }
                        .padding(.horizontal)
                        .padding(10)
                        .background(Theme.error.opacity(0.05))
                        .cornerRadius(10)
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.vertical)
        }
        .background(Theme.background.edgesIgnoringSafeArea(.all))
        .navigationTitle("Medicine Details")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                animate = true
            }
        }
    }
}

struct DetailSection: View {
    let title: String
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
            
            Text(content)
                .font(.body)
                .foregroundColor(Theme.textSecondary)
                .lineSpacing(4)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardBackground)
        .cornerRadius(Theme.cornerRadius)
        .padding(.horizontal)
    }
}

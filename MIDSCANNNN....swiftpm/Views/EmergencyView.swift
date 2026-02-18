import SwiftUI

struct EmergencyView: View {
    var body: some View {
        NavigationView {
            List(DataManager.shared.emergencyGuides) { guide in
                    HStack {
                        NavigationLink(destination: GuideDetailView(guide: guide)) {
                            HStack {
                                Image(systemName: guide.iconName)
                                    .foregroundColor(guide.isCritical ? Theme.error : Theme.primary)
                                    .font(.title2)
                                    .frame(width: 40)
                                
                                VStack(alignment: .leading) {
                                    Text(guide.title)
                                        .font(.headline)
                                    Text(guide.description)
                                        .font(.caption)
                                        .foregroundColor(Theme.textSecondary)
                                }
                            }
                        }
                        
                        Button(action: {
                            let generator = UIImpactFeedbackGenerator(style: .heavy)
                            generator.impactOccurred()
                            
                            if let url = URL(string: "tel:108") {
                                UIApplication.shared.open(url)
                            }
                        }) {
                            Image(systemName: "phone.circle.fill")
                                .font(.title)
                                .foregroundColor(Theme.error)
                                .padding(.leading, 8)
                                .shadow(color: Theme.error.opacity(0.3), radius: 5)
                        }
                        .buttonStyle(BorderlessButtonStyle())
                    }
                    .listRowBackground(Theme.cardBackground)
                }
            .navigationTitle("Emergency")
        }
    }
}

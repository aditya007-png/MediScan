import SwiftUI

struct GuideDetailView: View {
    let guide: EmergencyGuide
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack {
                    Image(systemName: guide.iconName)
                        .font(.largeTitle)
                        .foregroundColor(guide.isCritical ? Theme.error : Theme.primary)
                    Text(guide.title)
                        .font(.largeTitle)
                        .bold()
                }
                .padding(.bottom)
                
                Text(guide.description)
                    .font(.body)
                    .foregroundColor(Theme.textSecondary)
                
                Divider()
                
                // Steps
                ForEach(guide.steps) { step in
                    HStack(alignment: .top, spacing: 15) {
                        ZStack {
                            Circle()
                                .fill(Theme.primary)
                                .frame(width: 30, height: 30)
                            Text("\(step.order)")
                                .foregroundColor(.white)
                                .bold()
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text(step.text)
                                .font(.body)
                                .fixedSize(horizontal: false, vertical: true)
                            
                            if let imageName = step.imageName {
                                Image(imageName)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 180)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Theme.secondary.opacity(0.1), lineWidth: 1)
                                    )
                                    .shadow(color: Theme.shadow.opacity(0.1), radius: 5, x: 0, y: 3)
                            }
                        }
                    }
                    .padding(.vertical, 5)
                }
                
            }
            .padding()
        }
        .navigationTitle("Guide")
        .navigationBarTitleDisplayMode(.inline)
    }
}

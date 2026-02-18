import SwiftUI

struct DailyTipView: View {
    let tips = [
        "Drink at least 8 glasses of water a day to stay hydrated.",
        "Take a 15-minute walk daily to improve heart health.",
        "Limit sugar intake to boost your energy levels.",
        "Get 7-8 hours of sleep for better mental focus.",
        "Eat more fruits and vegetables for essential vitamins.",
        "Practice deep breathing to reduce stress instantly.",
        "Wash your hands frequently to prevent infections.",
        "Protect your skin from the sun with sunscreen."
    ]
    
    @State private var currentTip: String = ""
    @State private var opacity: Double = 1.0
    
    // Calculate a consistent tip based on the date
    private var dailyTip: String {
        let calendar = Calendar.current
        let daysSinceReference = calendar.ordinality(of: .day, in: .era, for: Date()) ?? 0
        return tips[daysSinceReference % tips.count]
    }
    
    var body: some View {
        ZStack {
            // Background
            Theme.primaryGradient
                .cornerRadius(20)
                .shadow(color: Theme.primary.opacity(0.3), radius: 15, x: 0, y: 8)
            
            // Decorative shapes
            GeometryReader { proxy in
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 200, height: 200)
                    .offset(x: proxy.size.width * 0.6, y: -50)
                
                Circle()
                    .fill(Color.white.opacity(0.05))
                    .frame(width: 100, height: 100)
                    .offset(x: 20, y: proxy.size.height * 0.6)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
            
            VStack(alignment: .leading, spacing: 15) {
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .font(.headline)
                            .foregroundColor(.yellow)
                        Text("Daily Insight")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.white.opacity(0.9))
                            .textCase(.uppercase)
                            .tracking(1)
                    }
                    
                    Spacer()
                    
                    Button(action: refreshTip) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.title3)
                            .foregroundColor(.white)
                            .padding(8)
                            .background(Color.white.opacity(0.2))
                            .clipShape(Circle())
                    }
                }
                
                // Tip Text
                Text(currentTip.isEmpty ? dailyTip : currentTip)
                    .font(.system(size: 22, weight: .semibold, design: .serif))
                    .foregroundColor(.white)
                    .lineSpacing(4)
                    .opacity(opacity)
                    .id(currentTip.isEmpty ? dailyTip : currentTip)
                    .fixedSize(horizontal: false, vertical: true)
                
                // Footer
                HStack {
                    Spacer()
                    Text("Health & Wellness")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                        .italic()
                }
            }
            .padding(25)
        }
        .padding(.horizontal)
        .onAppear {
            if currentTip.isEmpty {
                currentTip = dailyTip
            }
        }
    }
    
    private func refreshTip() {
        withAnimation(.easeInOut(duration: 0.2)) {
            opacity = 0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            // Get a different tip when manually refreshed
            var newTip = tips.randomElement() ?? tips[0]
            while newTip == currentTip && tips.count > 1 {
                newTip = tips.randomElement() ?? tips[0]
            }
            currentTip = newTip
            
            withAnimation(.easeInOut(duration: 0.2)) {
                opacity = 1
            }
        }
    }
}

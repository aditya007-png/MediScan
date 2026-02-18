import SwiftUI

struct MainView: View {
    @State private var selection = 0
    
    var body: some View {
        TabView(selection: $selection) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            ScannerView()
                .tabItem {
                    Label("Scan", systemImage: "camera.viewfinder")
                }
                .tag(1)
            
            EmergencyView()
                .tabItem {
                    Label("Emergency", systemImage: "exclamationmark.triangle.fill")
                }
                .tag(2)
            ComparisonView()
                .tabItem {
                    Label {
                        Text("Compare")
                    } icon: {
                        Image(systemName: "arrow.left.arrow.right")
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(Color.blue, Color.yellow)
                    }
                }
                .tag(3)
        }
        .tint(selection == 2 ? Theme.error : (selection == 0 ? Color.green : Theme.primary))
        .onChange(of: selection) { newValue in
            if newValue == 2 {
                // Intense haptic for Emergency
                let generator = UIImpactFeedbackGenerator(style: .heavy)
                generator.prepare()
                generator.impactOccurred()
                
                // Secondary pulse for extra emphasis
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    generator.impactOccurred()
                }
            } else {
                // Standard light haptic for navigation
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.prepare()
                generator.impactOccurred()
            }
        }
        .onAppear {
            print("MediScan Log: MainView appeared")
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor.white
            
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

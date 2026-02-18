import SwiftUI

struct ContentView: View {
    @AppStorage("hasSeenOnboarding") var hasSeenOnboarding: Bool = false
    
    var body: some View {
        if hasSeenOnboarding {
            let _ = print("MediScan Log: Loading MainView")
            MainView()
        } else {
            let _ = print("MediScan Log: Loading OnboardingView")
            OnboardingView()
        }
    }
}

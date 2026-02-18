import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasSeenOnboarding") var hasSeenOnboarding: Bool = false
    
    var body: some View {
        ProfileSetupView(hasSeenOnboarding: $hasSeenOnboarding)
    }
}

struct ProfileSetupView: View {
    @Binding var hasSeenOnboarding: Bool
    
    @AppStorage("userName") private var userName: String = ""
    
    var isFormValid: Bool {
        !userName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)
            
            VStack {
                Text("Tell us about you")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.textPrimary)
                    .padding(.top, 40)
                
                Text("To personalize your experience")
                    .font(.subheadline)
                    .foregroundColor(Theme.textSecondary)
                    .padding(.bottom, 20)
                
                ScrollView {
                    VStack(spacing: 20) {
                        CustomTextField(title: "Full Name", placeholder: "Enter your name", text: $userName)
                    }
                    .padding()
                }
                
                Spacer()
                
                Button(action: {
                    withAnimation {
                        hasSeenOnboarding = true
                    }
                }) {
                    Text("Get Started")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isFormValid ? Theme.primaryGradient : LinearGradient(colors: [.gray], startPoint: .top, endPoint: .bottom))
                        .cornerRadius(15)
                        .shadow(radius: 5)
                }
                .disabled(!isFormValid)
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
    }
}

struct CustomTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
            
            TextField(placeholder, text: $text)
                .padding()
                .background(Color.white)
                .cornerRadius(10)
                .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
    }
}

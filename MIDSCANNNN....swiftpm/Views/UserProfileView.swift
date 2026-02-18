import SwiftUI
import PhotosUI

struct UserProfileView: View {
    @AppStorage("userName") private var userName: String = ""
    @AppStorage("userAge") private var userAge: String = ""
    @AppStorage("userGender") private var userGender: String = "Male"
    @AppStorage("userHeight") private var userHeight: String = ""
    @AppStorage("userWeight") private var userWeight: String = ""
    
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var profileImage: UIImage? = nil
    
    let genders = ["Male", "Female", "Other"]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                // Header / Avatar Area
                VStack(spacing: 15) {
                    PhotosPicker(selection: $selectedItem, matching: .images) {
                        if let image = profileImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                                .shadow(radius: 5)
                        } else {
                            Image(systemName: "person.crop.circle.fill")
                                .resizable()
                                .frame(width: 100, height: 100)
                                .foregroundColor(Theme.primary.opacity(0.8))
                                .background(Circle().fill(Color.white))
                                .shadow(radius: 5)
                        }
                    }
                    .onChange(of: selectedItem) { newItem in
                        Task { @MainActor in
                            do {
                                if let data = try await newItem?.loadTransferable(type: Data.self),
                                   let uiImage = UIImage(data: data) {
                                    profileImage = uiImage
                                    ProfileImageHelper.shared.saveImage(uiImage)
                                }
                            } catch {
                                print("Error loading image: \(error)")
                            }
                        }
                    }
                    .onAppear {
                        if let savedImage = ProfileImageHelper.shared.loadImage() {
                            profileImage = savedImage
                        }
                    }
                    
                    Text("Edit Profile")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    
                    Text("Tap image to change")
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)
                }
                .padding(.top, 20)
                
                // Form Fields
                VStack(spacing: 20) {
                    ProfileTextField(title: "Full Name", placeholder: "Enter your name", text: $userName)
                    
                    ProfileTextField(title: "Age", placeholder: "Years", text: $userAge)
                        .keyboardType(.numberPad)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Gender")
                            .font(.headline)
                            .foregroundColor(Theme.textPrimary)
                        
                        Picker("Gender", selection: $userGender) {
                            ForEach(genders, id: \.self) {
                                Text($0)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                    
                    HStack(spacing: 15) {
                        ProfileTextField(title: "Height", placeholder: "cm", text: $userHeight)
                            .keyboardType(.numberPad)
                        ProfileTextField(title: "Weight", placeholder: "kg", text: $userWeight)
                            .keyboardType(.numberPad)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(Theme.cornerRadius)
                .shadow(color: Theme.shadow, radius: 5, x: 0, y: 2)
                .padding()
                
                Spacer()
            }
        }
        .background(Theme.background.edgesIgnoringSafeArea(.all))
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// Private helper component for this view
private struct ProfileTextField: View {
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
                .background(Color(UIColor.systemGray6))
                .cornerRadius(10)
        }
    }
}

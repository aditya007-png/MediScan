import SwiftUI

struct HomeView: View {
    @AppStorage("userName") private var userName: String = "User"
    @State private var profileImage: UIImage? = nil
    @StateObject private var dataManager = DataManager.shared
    
    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 25) {
                    
                    // MARK: - Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Good Morning")
                                .font(.subheadline)
                                .foregroundColor(Theme.textSecondary)
                            Text(userName)
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundStyle(Theme.primaryGradient)
                        }
                        Spacer()
                        NavigationLink(destination: UserProfileView()) {
                            if let image = profileImage {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 50, height: 50)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Theme.primary.opacity(0.2), lineWidth: 1))
                                    .shadow(radius: 2)
                            } else {
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(Color(hex: "E0E0E0"))
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    .onAppear {
                        if let savedImage = ProfileImageHelper.shared.loadImage() {
                            profileImage = savedImage
                        }
                    }
                    
                    // MARK: - Daily Health Tip
                    DailyTipView()
                    
                    // MARK: - Health Tools
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Health Tools")
                            .font(.title3)
                            .bold()
                            .foregroundColor(Theme.textPrimary)
                            .padding(.horizontal)
                        
                        VStack(spacing: 15) {
                            ToolCard(icon: "magnifyingglass", title: "Search", color: Color.blue, destination: AnyView(SearchView()))
                            ToolCard(icon: "clock.fill", title: "Reminders", color: Color.purple, destination: AnyView(RemindersView()))
                            ToolCard(icon: "calendar.badge.exclamationmark", title: "Expiry", color: Color.orange, destination: AnyView(ExpiryTrackerView()))
                            ToolCard(icon: "list.bullet.rectangle.portrait", title: "Scan History", color: Color.teal, destination: AnyView(ScanHistoryView()))
                        }
                        .padding(.horizontal)
                    }
                    
                    // MARK: - Recent
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Recent Medicines")
                                .font(.title3)
                                .bold()
                                .foregroundColor(Theme.textPrimary)
                            
                            Spacer()
                            
                            if !dataManager.medicines.isEmpty {
                                Button(action: {
                                    dataManager.clearAllMedicines()
                                }) {
                                    Text("Clear All")
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .foregroundColor(Theme.secondary)
                                }
                            }
                        }
                        .padding(.horizontal)
                        
                        if dataManager.medicines.isEmpty {
                            VStack(spacing: 15) {
                                Image(systemName: "text.magnifyingglass")
                                    .font(.system(size: 50))
                                    .foregroundColor(Theme.secondary.opacity(0.3))
                                    .padding()
                                    .background(Circle().fill(Theme.secondary.opacity(0.1)))
                                
                                VStack(spacing: 5) {
                                    Text("No History Yet")
                                        .font(.headline)
                                        .foregroundColor(Theme.textPrimary)
                                    
                                    Text("Scan a medicine to see it here.")
                                        .font(.subheadline)
                                        .foregroundColor(Theme.textSecondary)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 30)
                            .background(Theme.cardBackground)
                            .cornerRadius(Theme.cornerRadius)
                            .padding(.horizontal)
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 15) {
                                    ForEach(dataManager.medicines.prefix(5)) { medicine in
                                        NavigationLink(destination: MedicineDetailView(medicine: medicine)) {
                                            RecentMedicineCard(medicine: medicine)
                                        }
                                        .contextMenu {
                                            Button(role: .destructive) {
                                                dataManager.removeMedicine(id: medicine.id)
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal)
                                .padding(.bottom, 20) // Space for shadow
                            }
                        }
                    }
                    
                }
                .padding(.bottom, 30) // Bottom scrolling space
            }
            .background(Theme.background.edgesIgnoringSafeArea(.all))
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Subcomponents

struct RecentMedicineCard: View {
    let medicine: Medicine
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Circle()
                .fill(Theme.secondary.opacity(0.1))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: "pills.fill")
                        .foregroundColor(Theme.secondary)
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text(medicine.name)
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
                    .lineLimit(1)
                Text(medicine.genericName)
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
                    .lineLimit(1)
            }
        }
        .padding()
        .frame(width: 140, height: 130)
        .background(Theme.cardBackground)
        .cornerRadius(Theme.cornerRadius)
        .shadow(color: Theme.shadow, radius: 8, x: 0, y: 4)
    }
}

struct ToolCard: View {
    let icon: String
    let title: String
    let color: Color
    let destination: AnyView
    
    var body: some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(10)
                    .background(Circle().fill(color))
                    .shadow(color: color.opacity(0.3), radius: 4, x: 0, y: 2)
                
                Text(title)
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .frame(height: 80)
            .background(Theme.cardBackground)
            .cornerRadius(Theme.cornerRadius)
            .shadow(color: Theme.shadow, radius: 5, x: 0, y: 2)
        }
        .buttonStyle(ZoomButtonStyle())
    }
}

struct ZoomButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

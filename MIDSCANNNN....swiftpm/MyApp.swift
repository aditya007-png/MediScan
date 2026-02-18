import SwiftUI

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    print("MediScan Log: MyApp WindowGroup appeared")
                    NotificationManager.shared.requestPermission()
                }
        }
    }
}

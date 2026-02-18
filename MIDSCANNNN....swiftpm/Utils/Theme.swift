import SwiftUI

struct Theme {
    // Modern Premium Palette
    static let primary = Color(hex: "4A00E0") // Deep Purple
    static let primaryGradient = LinearGradient(
        gradient: Gradient(colors: [Color(hex: "8E2DE2"), Color(hex: "4A00E0")]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let secondary = Color(hex: "00B4DB") // Bright Blue
    static let secondaryGradient = LinearGradient(
        gradient: Gradient(colors: [Color(hex: "0083B0"), Color(hex: "00B4DB")]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let emergencyGradient = LinearGradient(
         gradient: Gradient(colors: [Color(hex: "FF416C"), Color(hex: "FF4B2B")]),
         startPoint: .topLeading,
         endPoint: .bottomTrailing
     )
    
    static let success = Color(hex: "00F260")
    static let warning = Color(hex: "F7971E")
    static let error = Color(hex: "FF416C") // Bright Red/Pink
    
    static let background = Color(hex: "F8F9FA") // Very light grey
    static let cardBackground = Color.white
    
    static let textPrimary = Color(hex: "1A1A1A")
    static let textSecondary = Color(hex: "687178")
    
    static let shadow = Color.black.opacity(0.1)
    
    // UI Constants
    static let cornerRadius: CGFloat = 20
    static let padding: CGFloat = 16
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        
        let scanner = Scanner(string: hex)
        if scanner.scanHexInt64(&int) {
            let a, r, g, b: UInt64
            switch hex.count {
            case 3: // RGB (12-bit)
                (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
            case 6: // RGB (24-bit)
                (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
            case 8: // ARGB (32-bit)
                (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
            default:
                (a, r, g, b) = (255, 0, 0, 0)
            }

            self.init(
                .sRGB,
                red: Double(r) / 255,
                green: Double(g) / 255,
                blue:  Double(b) / 255,
                opacity: Double(a) / 255
            )
        } else {
             // Fallback color if hex is invalid
            self.init(.sRGB, red: 1, green: 0, blue: 0, opacity: 1)
        }
    }
}

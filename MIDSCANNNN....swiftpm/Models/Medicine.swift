import Foundation

import Foundation

struct Medicine: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let genericName: String
    let description: String
    let uses: [String]
    let sideEffects: [String]
    let warnings: [String]
    let dosage: String
    let storage: String
    let alternatives: [String] // IDs of alternative medicines
    
    // Localization helper (mock implementation for now)
    func localizedName(language: String) -> String {
        // In a real app, this would look up a localized string
        return name 
    }
}

import Foundation

struct EmergencyGuide: Identifiable, Codable {
    let id: String
    let title: String
    let iconName: String // SF Symbol name
    let description: String
    let steps: [GuideStep]
    let isCritical: Bool
}

struct GuideStep: Identifiable, Codable {
    var id: String { UUID().uuidString }
    let order: Int
    let text: String
    let imageName: String? // Optional visual aid
}

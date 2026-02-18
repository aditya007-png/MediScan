import Foundation

struct MedicineDBItem: Identifiable, Codable, Hashable {
    let id: Int
    let genericName: String
    let brandName: String? // Optional in new data
    let category: String
    let drugClass: String
    let primaryUses: [String]
    let mechanismOfAction: String
    let adultDoseCommon: String
    let commonSideEffects: [String]
    let seriousRisks: [String]
    let contraindications: [String]
    let prescriptionRequired: Bool
    let approxPrice: String?
    
    // Helper for matching search
    func matches(query: String) -> Bool {
        if query.isEmpty { return true }
        let lowerQuery = query.lowercased()
        let brandMatch = brandName?.lowercased().contains(lowerQuery) ?? false
        
        return genericName.lowercased().contains(lowerQuery) ||
               brandMatch ||
               category.lowercased().contains(lowerQuery) ||
               drugClass.lowercased().contains(lowerQuery)
    }
    
    // Inferred Image Name
    var inferredImageName: String {
        let searchString = (genericName + " " + category + " " + drugClass + " " + (brandName ?? "") + " " + primaryUses.joined(separator: " ")).lowercased()
        
        if searchString.contains("syrup") || searchString.contains("liquid") || searchString.contains("solution") || searchString.contains("suspension") {
            if searchString.contains("drop") {
                return "med_drops"
            }
            return "med_syrup"
        } else if searchString.contains("injection") || searchString.contains("iv") || searchString.contains("vial") || searchString.contains("ampoule") || searchString.contains("im") {
            return "med_vial"
        } else if searchString.contains("inhaler") || searchString.contains("respul") || searchString.contains("spray") || searchString.contains("asthma") {
            return "med_inhaler"
        } else if searchString.contains("cream") || searchString.contains("gel") || searchString.contains("ointment") || searchString.contains("topical") {
            return "med_cream"
        } else if searchString.contains("tablet") || searchString.contains("pill") || searchString.contains("capsule") {
            return "med_tablet_strip"
        } else {
            return "med_pill_bottle" // Default
        }
    }
}

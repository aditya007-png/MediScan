import Foundation

struct FuzzyMatchUtility {
    /// Normalizes text by converting to lowercase, removing non-alphanumeric characters, and trimming whitespace.
    static func normalize(_ text: String) -> String {
        return text.lowercased()
            .filter { $0.isLetter || $0.isNumber }
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Calculates similarity percentage (0.0 to 1.0) between two strings based on Levenshtein distance.
    static func similarity(between s1: String, and s2: String) -> Float {
        let str1 = Array(s1)
        let str2 = Array(s2)
        
        let n1 = str1.count
        let n2 = str2.count
        
        guard n1 > 0 && n2 > 0 else {
            return (n1 == 0 && n2 == 0) ? 1.0 : 0.0
        }
        
        // Iterative two-row approach for Levenshtein distance
        var prevRow = Array(0...n2)
        var currentRow = [Int](repeating: 0, count: n2 + 1)
        
        for i in 1...n1 {
            currentRow[0] = i
            for j in 1...n2 {
                if str1[i - 1] == str2[j - 1] {
                    currentRow[j] = prevRow[j - 1]
                } else {
                    currentRow[j] = 1 + min(prevRow[j],      // deletion
                                           currentRow[j - 1], // insertion
                                           prevRow[j - 1])    // substitution
                }
            }
            prevRow = currentRow
        }
        
        let dist = prevRow[n2]
        let maxLen = max(n1, n2)
        return 1.0 - (Float(dist) / Float(maxLen))
    }
    
    /// Finds the best match for a given OCR string in the medicine database.
    static func findBestMatch(for input: String, in database: [MedicineDBItem]) -> (match: MedicineDBItem?, confidence: Float) {
        let cleanedCandidates = cleanOCRText(input)
        guard !cleanedCandidates.isEmpty else { return (nil, 0.0) }
        
        var bestOverallScore: Float = 0.0
        var bestOverallMatch: MedicineDBItem? = nil
        
        // Try matching each candidate (prioritizing the primary one)
        for cand in cleanedCandidates {
            let normalizedCand = CandNormalize(cand)
            if normalizedCand.isEmpty { continue }
            
            for item in database {
                let normalizedGeneric = CandNormalize(item.genericName)
                let normalizedBrand = item.brandName.map { CandNormalize($0) } ?? ""
                
                var currentScore: Float = 0.0
                
                // 1. Direct similarity check
                let genericScore = similarity(between: normalizedCand, and: normalizedGeneric)
                let brandScore = normalizedBrand.isEmpty ? 0 : similarity(between: normalizedCand, and: normalizedBrand)
                currentScore = max(genericScore, brandScore)
                
                // 2. Containment Boost
                if normalizedCand.contains(normalizedGeneric) || normalizedGeneric.contains(normalizedCand) {
                    currentScore = max(currentScore, 0.82)
                }
                
                if !normalizedBrand.isEmpty && (normalizedCand.contains(normalizedBrand) || normalizedBrand.contains(normalizedCand)) {
                    currentScore = max(currentScore, 0.82)
                }
                
                if currentScore > bestOverallScore {
                    bestOverallScore = currentScore
                    bestOverallMatch = item
                }
            }
            
            if bestOverallScore >= 0.95 { break } // Good enough match found
        }
        
        // Final threshold check from requirements (80%)
        return (bestOverallScore >= 0.8 ? bestOverallMatch : nil, min(bestOverallScore, 1.0))
    }
    
    private static func CandNormalize(_ text: String) -> String {
        return text.lowercased()
            .filter { $0.isLetter || $0.isNumber || $0.isWhitespace }
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Filters noise tokens and identifies potential medicine name lines.
    private static func cleanOCRText(_ input: String) -> [String] {
        let noiseTokens = ["mfg", "exp", "batch", "rs", "tablets", "capsules", "strip", "lot", "lic", "mrp"]
        let lines = input.components(separatedBy: .newlines)
        
        var candidates: [String] = []
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty { continue }
            
            // Remove noise tokens from the line
            var cleanedLine = trimmed
            for token in noiseTokens {
                let pattern = "\\b\(token)\\b"
                if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                    cleanedLine = regex.stringByReplacingMatches(in: cleanedLine, options: [], range: NSRange(location: 0, length: cleanedLine.utf16.count), withTemplate: "")
                }
            }
            
            let finalCand = cleanedLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if finalCand.count > 3 {
                candidates.append(finalCand)
            }
        }
        
        // Focus on longest capitalized word line (Requirement)
        let primaryCandidates = candidates.sorted { c1, c2 in
            let cap1 = c1.filter { $0.isUppercase }.count
            let cap2 = c2.filter { $0.isUppercase }.count
            if cap1 != cap2 { return cap1 > cap2 }
            return c1.count > c2.count
        }
        
        return primaryCandidates
    }
}

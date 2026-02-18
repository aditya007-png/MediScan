import Foundation

struct MedicineDateExtractor {
    struct DateResult: Equatable {
        let mfg: String?
        let exp: String?
    }
    
    private static let mfgPatterns = ["MFG", "MFD", "MANUFACTURED", "MFG DATE"]
    private static let expPatterns = ["EXP", "EXPIRY", "EXP DATE", "USE BEFORE"]
    
    // Regex for various date formats
    // 1. MM/YY or MM/YYYY (support / - . separators)
    // 2. DD/MM/YY or DD/MM/YYYY (support / - . separators)
    // 3. MMM YYYY (e.g., JAN 2026)
    private static let dateRegex = #"(?:\b(?:0[1-9]|1[0-2])[/\-\.](?:\d{4}|\d{2})\b)|(?:\b(?:0[1-9]|[12]\d|3[01])[/\-\.](?:0[1-9]|1[0-2])[/\-\.](?:\d{4}|\d{2})\b)|(?:\b(?:JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)\s+\d{4}\b)"#
    
    static func extractDates(from text: String) -> DateResult {
        let upperText = text.uppercased()
        
        var mfgDate: String?
        var expDate: String?
        
        // Find all date matches
        let dates = matches(for: dateRegex, in: upperText)
        
        // Find positions of keywords
        let mfgPositions = mfgPatterns.compactMap { upperText.range(of: $0) }
        let expPositions = expPatterns.compactMap { upperText.range(of: $0) }
        
        for dateMatch in dates {
            guard let dateRange = upperText.range(of: dateMatch) else { continue }
            
            // Check proximity to MFG keywords
            if let closestMFG = mfgPositions.min(by: { 
                abs(upperText.distance(from: $0.upperBound, to: dateRange.lowerBound)) < 
                abs(upperText.distance(from: $1.upperBound, to: dateRange.lowerBound))
            }) {
                let dist = upperText.distance(from: closestMFG.upperBound, to: dateRange.lowerBound)
                if dist >= 0 && dist < 15 { // Close after the keyword
                    if isValidDate(dateMatch, isMFG: true) {
                        mfgDate = dateMatch
                    }
                }
            }
            
            // Check proximity to EXP keywords
            if let closestEXP = expPositions.min(by: { 
                abs(upperText.distance(from: $0.upperBound, to: dateRange.lowerBound)) < 
                abs(upperText.distance(from: $1.upperBound, to: dateRange.lowerBound))
            }) {
                let dist = upperText.distance(from: closestEXP.upperBound, to: dateRange.lowerBound)
                if dist >= 0 && dist < 15 { // Close after the keyword
                    if isValidDate(dateMatch, isMFG: false) {
                        expDate = dateMatch
                    }
                }
            }
        }
        
        // Validation: EXP must be after MFG if both are present
        if let mfg = mfgDate, let exp = expDate {
            if !isExpAfterMfg(mfg: mfg, exp: exp) {
                // If invalid relationship, clear them to be safe
                return DateResult(mfg: nil, exp: nil)
            }
        }
        
        return DateResult(mfg: mfgDate, exp: expDate)
    }
    
    private static func matches(for regex: String, in text: String) -> [String] {
        do {
            let regex = try NSRegularExpression(pattern: regex)
            let results = regex.matches(in: text, range: NSRange(text.startIndex..., in: text))
            return results.map { String(text[Range($0.range, in: text)!]) }
        } catch {
            return []
        }
    }
    
    private static func isValidDate(_ dateString: String, isMFG: Bool) -> Bool {
        // Basic year validation 2000-2100
        let yearPattern = #"(?:20|21)\d{2}|(?:\b\d{2}\b)"#
        let yearMatches = matches(for: yearPattern, in: dateString)
        
        guard let yearStr = yearMatches.last else { return false }
        let year = Int(yearStr) ?? 0
        
        let fullYear = year < 100 ? 2000 + year : year
        
        if fullYear < 2000 || fullYear > 2100 {
            return false
        }
        
        // If MFG, it shouldn't be in the future (allow a small buffer for timezones/delays)
        if isMFG {
            let currentYear = Calendar.current.component(.year, from: Date())
            if fullYear > currentYear {
                return false
            }
        }
        
        return true
    }
    
    private static func isExpAfterMfg(mfg: String, exp: String) -> Bool {
        // Simplified check: Compare years. For more accuracy, parse full date.
        let yearPattern = #"(?:20|21)\d{2}|(?:\b\d{2}\b)"#
        let mfgYearStr = matches(for: yearPattern, in: mfg).last ?? "0"
        let expYearStr = matches(for: yearPattern, in: exp).last ?? "0"
        
        let mfgYear = Int(mfgYearStr) ?? 0
        let expYear = Int(expYearStr) ?? 0
        
        let fullMfgYear = mfgYear < 100 ? 2000 + mfgYear : mfgYear
        let fullExpYear = expYear < 100 ? 2000 + expYear : expYear
        
        return fullExpYear >= fullMfgYear
    }
}

import SwiftUI
import UIKit
import Foundation

struct ImageHelper {
    static func image(for name: String) -> Image {
        // 1. Try Asset Catalog (Standard - Images are now here)
        if let _ = UIImage(named: name) {
            return Image(name)
        }
        
        // 2. Fallback: Try Bundle Resources (Raw Files)
        if let url = Bundle.main.url(forResource: name, withExtension: "png") {
            if let data = try? Data(contentsOf: url), let uiImage = UIImage(data: data) {
                 return Image(uiImage: uiImage)
            }
        }
        
        // 3. Last Resort: Default Icon
        print("MediScan Error: Could not load image '\(name)'")
        return Image(systemName: "pills.fill")
    }
}

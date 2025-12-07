import SwiftUI
<<<<<<< HEAD
=======
import UIKit
>>>>>>> origin/main

extension Color {
    static let primaryPurple = Color(hex: "#A259FF")
    static let lightBackground = Color(hex: "#F7F2FF")
}
<<<<<<< HEAD
=======

>>>>>>> origin/main
extension Color {
    init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        
        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0
        
        self.init(red: r, green: g, blue: b)
    }
<<<<<<< HEAD
=======
    
    func toHex() -> String {
        guard let components = UIColor(self).cgColor.components else { return "#FFFFFF" }
        let r = Int((components[0] * 255).rounded())
        let g = Int((components.count > 1 ? components[1] * 255 : components[0] * 255).rounded())
        let b = Int((components.count > 2 ? components[2] * 255 : components[0] * 255).rounded())
        return String(format: "#%02X%02X%02X", r, g, b)
    }
>>>>>>> origin/main
}

import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }
}

enum SoftPalette {
    static let background = Color(hex: "#F8F9FE")
    static let surface = Color(hex: "#FFFFFF")
    static let elevatedSurface = Color(hex: "#EEF1FC")
    static let primary = Color(hex: "#6C8EFF")
    static let secondary = Color(hex: "#B8A9FF")
    static let accent = Color(hex: "#FF9EC8")
    static let onPrimary = Color(hex: "#FFFFFF")
    static let textPrimary = Color(hex: "#2D3142")
    static let textSecondary = Color(hex: "#9499B0")
    static let textMuted = Color(hex: "#B8BDD0")
    static let success = Color(hex: "#6BCB9A")
    static let warning = Color(hex: "#FFD166")
    static let danger = Color(hex: "#FF6B8A")
    static let info = Color(hex: "#6C8EFF")
    static let protein = Color(hex: "#6C8EFF")
    static let fat = Color(hex: "#FFD166")
    static let carbs = Color(hex: "#B8A9FF")
}

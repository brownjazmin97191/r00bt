import SwiftUI

enum R00BTTheme {
    static let night = Color(hex: "#17193F")
    static let indigo = Color(hex: "#222557")
    static let gold = Color(hex: "#FFC21A")
    static let graphite = Color(hex: "#3A3D68")
    static let black = Color(hex: "#0D1028")
    static let cyan = Color(hex: "#46D7B8")
    static let coral = Color(hex: "#FF7A6A")
    static let violet = Color(hex: "#6B74FF")
    static let textSoft = Color(hex: "#D9DCF4")

    static let background = LinearGradient(
        colors: [black, night, indigo],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension Color {
    init(hex: String) {
        let cleaned = hex.replacingOccurrences(of: "#", with: "")
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        self.init(
            red: Double((value >> 16) & 0xff) / 255,
            green: Double((value >> 8) & 0xff) / 255,
            blue: Double(value & 0xff) / 255
        )
    }
}

extension Double {
    var centimetersText: String {
        "\(String(format: "%.1f", self)) cm"
    }
}

extension Date {
    var judgeShortText: String {
        formatted(date: .abbreviated, time: .shortened)
    }
}

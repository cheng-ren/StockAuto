import Foundation

enum MarketFlowFormatters {
    static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    static func time(_ date: Date) -> String {
        timeFormatter.string(from: date)
    }

    static func signedAmount(_ value: Double, unit: String) -> String {
        let sign = value > 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", value))\(unit)"
    }

    static func percent(_ progress: Double) -> String {
        "\(String(format: "%.1f", progress * 100))%"
    }
}

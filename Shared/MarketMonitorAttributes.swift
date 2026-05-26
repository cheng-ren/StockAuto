import ActivityKit
import Foundation

struct MarketMonitorAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var sectorName: String
        var currentValue: Double
        var targetValue: Double
        var remainingValue: Double
        var progress: Double
        var unit: String
        var status: MonitorStatus
        var updatedAt: Date
    }

    var targetId: String
    var sectorId: String
    var sectorName: String
    var direction: MonitorDirection
}

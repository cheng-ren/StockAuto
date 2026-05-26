import Foundation

struct SectorFlow: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let netInflow: Double
    let unit: String
    let rank: Int
    let changeRate: Double?
    let updatedAt: Date
    let trend: [Double]
}

struct WidgetSnapshot: Codable, Hashable {
    let title: String
    let updatedAt: Date
    let topInflow: [SectorFlow]
    let topOutflow: [SectorFlow]

    static let placeholder = WidgetSnapshot(
        title: "资金流向",
        updatedAt: Date(timeIntervalSince1970: 1_779_676_200),
        topInflow: [
            SectorFlow(id: "semiconductor", name: "半导体", netInflow: 91.94, unit: "亿", rank: 1, changeRate: 3.2, updatedAt: Date(timeIntervalSince1970: 1_779_676_200), trend: [2.1, 8.4, 15.2, 35.9, 61.3, 91.94]),
            SectorFlow(id: "memory", name: "存储芯片", netInflow: 71.52, unit: "亿", rank: 2, changeRate: 2.8, updatedAt: Date(timeIntervalSince1970: 1_779_676_200), trend: [1.4, 6.5, 19.2, 42.7, 52.1, 71.52]),
            SectorFlow(id: "cpo", name: "CPO概念", netInflow: 30.74, unit: "亿", rank: 3, changeRate: 1.6, updatedAt: Date(timeIntervalSince1970: 1_779_676_200), trend: [0.5, -10.2, 4.4, 25.8, 29.2, 30.74])
        ],
        topOutflow: [
            SectorFlow(id: "lithium", name: "锂电池", netInflow: -130.50, unit: "亿", rank: 1, changeRate: -4.1, updatedAt: Date(timeIntervalSince1970: 1_779_676_200), trend: [-1.0, -41.2, -78.5, -96.1, -118.3, -130.50]),
            SectorFlow(id: "ev", name: "新能源车", netInflow: -120.85, unit: "亿", rank: 2, changeRate: -3.7, updatedAt: Date(timeIntervalSince1970: 1_779_676_200), trend: [-2.0, -35.4, -71.2, -90.5, -111.4, -120.85]),
            SectorFlow(id: "power-equipment", name: "电力设备", netInflow: -105.31, unit: "亿", rank: 3, changeRate: -2.9, updatedAt: Date(timeIntervalSince1970: 1_779_676_200), trend: [-0.8, -28.1, -59.0, -83.2, -97.3, -105.31])
        ]
    )
}

struct MonitorTarget: Codable, Identifiable, Hashable {
    let id: String
    let sectorId: String
    let sectorName: String
    let direction: MonitorDirection
    let targetValue: Double
    let unit: String
    let createdAt: Date
}

enum MonitorDirection: String, Codable, Hashable, CaseIterable {
    case greaterThanOrEqual
    case lessThanOrEqual

    var title: String {
        switch self {
        case .greaterThanOrEqual:
            return "净流入达到"
        case .lessThanOrEqual:
            return "净流出达到"
        }
    }
}

enum MonitorStatus: String, Codable, Hashable {
    case monitoring
    case reached
    case ended

    var title: String {
        switch self {
        case .monitoring:
            return "监控中"
        case .reached:
            return "已达到预期"
        case .ended:
            return "已结束"
        }
    }
}

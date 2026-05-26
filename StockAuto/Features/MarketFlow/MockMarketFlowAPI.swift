import Foundation

protocol MarketFlowAPI {
    func fetchSectorFlows() async throws -> [SectorFlow]
}

struct MockMarketFlowAPI: MarketFlowAPI {
    func fetchSectorFlows() async throws -> [SectorFlow] {
        try await Task.sleep(for: .milliseconds(250))

        let updatedAt = Date()
        return [
            SectorFlow(id: "semiconductor", name: "半导体", netInflow: 91.94, unit: "亿", rank: 1, changeRate: 3.2, updatedAt: updatedAt, trend: [2.1, 8.4, 15.2, 35.9, 61.3, 91.94]),
            SectorFlow(id: "memory", name: "存储芯片", netInflow: 71.52, unit: "亿", rank: 2, changeRate: 2.8, updatedAt: updatedAt, trend: [1.4, 6.5, 19.2, 42.7, 52.1, 71.52]),
            SectorFlow(id: "cpo", name: "CPO概念", netInflow: 30.74, unit: "亿", rank: 3, changeRate: 1.6, updatedAt: updatedAt, trend: [0.5, -10.2, 4.4, 25.8, 29.2, 30.74]),
            SectorFlow(id: "glass", name: "玻璃基板", netInflow: 20.36, unit: "亿", rank: 4, changeRate: 0.9, updatedAt: updatedAt, trend: [0.2, 4.1, 8.4, 12.9, 18.1, 20.36]),
            SectorFlow(id: "communication", name: "通信技术", netInflow: -18.09, unit: "亿", rank: 5, changeRate: -0.7, updatedAt: updatedAt, trend: [-1.0, -8.4, -12.6, -13.3, -17.5, -18.09]),
            SectorFlow(id: "commercial-space", name: "商业航天", netInflow: -25.46, unit: "亿", rank: 6, changeRate: -1.1, updatedAt: updatedAt, trend: [-1.5, -10.9, -20.5, -17.2, -24.3, -25.46]),
            SectorFlow(id: "ai-apps", name: "AI应用", netInflow: -39.55, unit: "亿", rank: 7, changeRate: -1.8, updatedAt: updatedAt, trend: [-2.2, -16.1, -25.0, -31.7, -35.2, -39.55]),
            SectorFlow(id: "humanoid", name: "人形机器人", netInflow: -60.64, unit: "亿", rank: 8, changeRate: -2.2, updatedAt: updatedAt, trend: [-3.0, -28.4, -38.0, -49.4, -55.1, -60.64]),
            SectorFlow(id: "energy-storage", name: "储能", netInflow: -80.91, unit: "亿", rank: 9, changeRate: -2.5, updatedAt: updatedAt, trend: [-4.1, -31.4, -50.0, -69.0, -76.3, -80.91]),
            SectorFlow(id: "solid-battery", name: "固态电池", netInflow: -98.23, unit: "亿", rank: 10, changeRate: -3.1, updatedAt: updatedAt, trend: [-5.4, -40.2, -70.0, -87.4, -93.0, -98.23]),
            SectorFlow(id: "power-equipment", name: "电力设备", netInflow: -105.31, unit: "亿", rank: 11, changeRate: -2.9, updatedAt: updatedAt, trend: [-0.8, -28.1, -59.0, -83.2, -97.3, -105.31]),
            SectorFlow(id: "ev", name: "新能源车", netInflow: -120.85, unit: "亿", rank: 12, changeRate: -3.7, updatedAt: updatedAt, trend: [-2.0, -35.4, -71.2, -90.5, -111.4, -120.85]),
            SectorFlow(id: "lithium", name: "锂电池", netInflow: -130.50, unit: "亿", rank: 13, changeRate: -4.1, updatedAt: updatedAt, trend: [-1.0, -41.2, -78.5, -96.1, -118.3, -130.50])
        ]
    }
}

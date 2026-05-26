import Combine
import Foundation
import WidgetKit

@MainActor
final class MarketFlowViewModel: ObservableObject {
    private let api: any MarketFlowAPI

    @Published var sectors: [SectorFlow] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var updatedAt: Date?

    init(api: (any MarketFlowAPI)? = nil) {
        self.api = api ?? MockMarketFlowAPI()
    }

    var inflowSectors: [SectorFlow] {
        sectors.filter { $0.netInflow >= 0 }.sorted { $0.netInflow > $1.netInflow }
    }

    var outflowSectors: [SectorFlow] {
        sectors.filter { $0.netInflow < 0 }.sorted { $0.netInflow < $1.netInflow }
    }

    func refresh() async {
        isLoading = true
        errorMessage = nil

        do {
            let items = try await api.fetchSectorFlows()
            sectors = items
            updatedAt = items.first?.updatedAt ?? Date()
            persistWidgetSnapshot(items: items)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    private func persistWidgetSnapshot(items: [SectorFlow]) {
        let snapshot = WidgetSnapshot(
            title: "资金流向",
            updatedAt: items.first?.updatedAt ?? Date(),
            topInflow: items.filter { $0.netInflow >= 0 }.sorted { $0.netInflow > $1.netInflow },
            topOutflow: items.filter { $0.netInflow < 0 }.sorted { $0.netInflow < $1.netInflow }
        )

        AppGroupStore.saveWidgetSnapshot(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }
}

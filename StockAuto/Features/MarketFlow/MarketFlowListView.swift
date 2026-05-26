import SwiftUI

struct MarketFlowListView: View {
    @StateObject private var viewModel = MarketFlowViewModel()

    var body: some View {
        NavigationStack {
            List {
                if let updatedAt = viewModel.updatedAt {
                    Section {
                        MarketSummaryHeader(
                            updatedAt: updatedAt,
                            inflowTotal: viewModel.inflowSectors.prefix(3).reduce(0) { $0 + $1.netInflow },
                            outflowTotal: viewModel.outflowSectors.prefix(3).reduce(0) { $0 + $1.netInflow }
                        )
                        .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                    }
                }

                Section("流入榜") {
                    ForEach(viewModel.inflowSectors) { sector in
                        NavigationLink(value: sector) {
                            SectorFlowRow(sector: sector)
                        }
                    }
                }

                Section("流出榜") {
                    ForEach(viewModel.outflowSectors) { sector in
                        NavigationLink(value: sector) {
                            SectorFlowRow(sector: sector)
                        }
                    }
                }
            }
            .navigationTitle("资金流监控")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await viewModel.refresh() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .overlay {
                if viewModel.isLoading && viewModel.sectors.isEmpty {
                    ProgressView("加载资金流")
                }
            }
            .refreshable {
                await viewModel.refresh()
            }
            .task {
                if viewModel.sectors.isEmpty {
                    await viewModel.refresh()
                }
            }
            .navigationDestination(for: SectorFlow.self) { sector in
                SectorDetailView(sector: sector)
            }
        }
    }
}

private struct MarketSummaryHeader: View {
    let updatedAt: Date
    let inflowTotal: Double
    let outflowTotal: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("资金流向")
                    .font(.headline)
                Spacer()
                Text(MarketFlowFormatters.time(updatedAt))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 12) {
                SummaryMetric(title: "Top 流入", value: inflowTotal, tint: .red)
                SummaryMetric(title: "Top 流出", value: outflowTotal, tint: .green)
            }
        }
    }
}

private struct SummaryMetric: View {
    let title: String
    let value: Double
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(MarketFlowFormatters.signedAmount(value, unit: "亿"))
                .font(.title3.weight(.semibold))
                .foregroundStyle(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct SectorFlowRow: View {
    let sector: SectorFlow

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(sector.name)
                    .font(.body.weight(.medium))
                Text("排名 \(sector.rank)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(MarketFlowFormatters.signedAmount(sector.netInflow, unit: sector.unit))
                    .font(.body.weight(.semibold))
                    .foregroundStyle(sector.netInflow >= 0 ? .red : .green)
                if let changeRate = sector.changeRate {
                    Text(MarketFlowFormatters.percent(abs(changeRate) / 100))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

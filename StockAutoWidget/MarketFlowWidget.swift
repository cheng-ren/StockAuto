import SwiftUI
import WidgetKit

struct MarketFlowEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

struct MarketFlowProvider: TimelineProvider {
    func placeholder(in context: Context) -> MarketFlowEntry {
        MarketFlowEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (MarketFlowEntry) -> Void) {
        completion(MarketFlowEntry(date: Date(), snapshot: AppGroupStore.loadWidgetSnapshot()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MarketFlowEntry>) -> Void) {
        let entry = MarketFlowEntry(date: Date(), snapshot: AppGroupStore.loadWidgetSnapshot())
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

struct MarketFlowWidget: Widget {
    let kind = "MarketFlowWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MarketFlowProvider()) { entry in
            MarketFlowWidgetView(entry: entry)
                .containerBackground(.background, for: .widget)
        }
        .configurationDisplayName("资金流榜单")
        .description("展示行业资金流 Top 榜单和最近更新时间。")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

private struct MarketFlowWidgetView: View {
    @Environment(\.widgetFamily) private var family

    let entry: MarketFlowEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallMarketFlowView(snapshot: entry.snapshot)
        case .systemMedium:
            MediumMarketFlowView(snapshot: entry.snapshot)
        default:
            LargeMarketFlowView(snapshot: entry.snapshot)
        }
    }
}

private struct WidgetHeader: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(snapshot.title)
                .font(.headline)
                .lineLimit(1)
            Spacer()
            Text("更新时间 \(MarketFlowFormatters.time(snapshot.updatedAt))")
                .font(.system(size: 9, weight: .regular))
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }
}

private struct SmallMarketFlowView: View {
    let snapshot: WidgetSnapshot

    private var topSector: SectorFlow {
        snapshot.topInflow.first ?? snapshot.topOutflow.first ?? WidgetSnapshot.placeholder.topInflow[0]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            WidgetHeader(snapshot: snapshot)
            Spacer(minLength: 4)
            Text(topSector.name)
                .font(.title3.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(MarketFlowFormatters.signedAmount(topSector.netInflow, unit: topSector.unit))
                .font(.title2.weight(.bold))
                .foregroundStyle(topSector.netInflow >= 0 ? .red : .green)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
    }
}

private struct MediumMarketFlowView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            WidgetHeader(snapshot: snapshot)
            ForEach(Array((snapshot.topInflow + Array(snapshot.topOutflow.prefix(1))).prefix(4))) { sector in
                WidgetSectorRow(sector: sector)
            }
            Spacer(minLength: 0)
        }
    }
}

private struct LargeMarketFlowView: View {
    let snapshot: WidgetSnapshot

    private var sectors: [SectorFlow] {
        snapshot.topInflow + snapshot.topOutflow
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            WidgetHeader(snapshot: snapshot)

            SectorFlowLineChart(sectors: sectors)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(spacing: 8) {
                Text("09:30")
                Spacer()
                Text("10:30")
                Spacer()
                Text("15:30")
            }
            .font(.caption2.monospacedDigit())
            .foregroundStyle(.secondary)
        }
    }
}

private struct SectorFlowLineChart: View {
    let sectors: [SectorFlow]

    private var domain: ClosedRange<Double> {
        let values = sectors.flatMap(\.trend)
        let minValue = min(values.min() ?? -1, 0)
        let maxValue = max(values.max() ?? 1, 0)
        let limit = max(abs(minValue), abs(maxValue), 1)
        let roundedLimit = ceil(limit / 30) * 30
        return -roundedLimit...roundedLimit
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let plotInsets = EdgeInsets(top: 8, leading: 32, bottom: 8, trailing: 6)
            let plotRect = CGRect(
                x: plotInsets.leading,
                y: plotInsets.top,
                width: max(size.width - plotInsets.leading - plotInsets.trailing, 1),
                height: max(size.height - plotInsets.top - plotInsets.bottom, 1)
            )

            ZStack(alignment: .topLeading) {
                ChartGrid(domain: domain, plotRect: plotRect)

                ForEach(Array(sectors.enumerated()), id: \.element.id) { index, sector in
                    Path { path in
                        let points = points(for: sector.trend, in: plotRect, domain: domain)
                        guard let first = points.first else { return }

                        path.move(to: first)
                        for point in points.dropFirst() {
                            path.addLine(to: point)
                        }
                    }
                    .stroke(chartColor(index: index, value: sector.netInflow), style: StrokeStyle(lineWidth: highlighted(sector) ? 2.4 : 1.35, lineCap: .round, lineJoin: .round))
                    .opacity(highlighted(sector) ? 1 : 0.72)
                }

                ForEach(labelSectors) { sector in
                    if let labelPoint = points(for: sector.trend, in: plotRect, domain: domain).last {
                        Text(labelText(for: sector))
                            .font(.caption2.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 2)
                            .background(Color(.systemBackground).opacity(0.82), in: RoundedRectangle(cornerRadius: 4))
                            .foregroundStyle(sector.netInflow >= 0 ? .red : .green)
                            .position(x: min(labelPoint.x + 34, size.width - 38), y: clampedLabelY(labelPoint.y, in: plotRect))
                    }
                }
            }
        }
    }

    private var labelSectors: [SectorFlow] {
        let inflow = sectors.filter { $0.netInflow >= 0 }.sorted { $0.netInflow > $1.netInflow }.prefix(2)
        let outflow = sectors.filter { $0.netInflow < 0 }.sorted { $0.netInflow < $1.netInflow }.prefix(2)
        return Array(inflow) + Array(outflow)
    }

    private func highlighted(_ sector: SectorFlow) -> Bool {
        labelSectors.contains(where: { $0.id == sector.id })
    }

    private func labelText(for sector: SectorFlow) -> String {
        "\(sector.name) \(MarketFlowFormatters.signedAmount(sector.netInflow, unit: sector.unit))"
    }

    private func clampedLabelY(_ y: CGFloat, in rect: CGRect) -> CGFloat {
        min(max(y, rect.minY + 10), rect.maxY - 10)
    }
}

private struct WidgetSectorRow: View {
    let sector: SectorFlow

    var body: some View {
        HStack(spacing: 8) {
            Text(sector.name)
                .font(.subheadline)
                .lineLimit(1)
            Spacer(minLength: 6)
            Text(MarketFlowFormatters.signedAmount(sector.netInflow, unit: sector.unit))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(sector.netInflow >= 0 ? .red : .green)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
    }
}

private struct ChartGrid: View {
    let domain: ClosedRange<Double>
    let plotRect: CGRect

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(gridValues, id: \.self) { value in
                let y = yPosition(for: value, in: plotRect, domain: domain)

                Path { path in
                    path.move(to: CGPoint(x: plotRect.minX, y: y))
                    path.addLine(to: CGPoint(x: plotRect.maxX, y: y))
                }
                .stroke(value == 0 ? Color.primary.opacity(0.28) : Color.secondary.opacity(0.14), lineWidth: value == 0 ? 1 : 0.6)

                Text(axisLabel(value))
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .position(x: plotRect.minX - 16, y: y)
            }
        }
    }

    private var gridValues: [Double] {
        let upper = domain.upperBound
        return [upper, upper / 2, 0, domain.lowerBound / 2, domain.lowerBound]
    }

    private func axisLabel(_ value: Double) -> String {
        if value == 0 { return "0" }
        return "\(Int(value))亿"
    }
}

private func points(for values: [Double], in rect: CGRect, domain: ClosedRange<Double>) -> [CGPoint] {
    guard !values.isEmpty else { return [] }

    let denominator = max(values.count - 1, 1)
    return values.enumerated().map { index, value in
        let xRatio = CGFloat(index) / CGFloat(denominator)
        let x = rect.minX + rect.width * xRatio
        let y = yPosition(for: value, in: rect, domain: domain)
        return CGPoint(x: x, y: y)
    }
}

private func yPosition(for value: Double, in rect: CGRect, domain: ClosedRange<Double>) -> CGFloat {
    let span = max(domain.upperBound - domain.lowerBound, 1)
    let ratio = (value - domain.lowerBound) / span
    return rect.maxY - rect.height * CGFloat(ratio)
}

private func chartColor(index: Int, value: Double) -> Color {
    let inflowColors: [Color] = [.red, .orange, .pink, .purple, .brown]
    let outflowColors: [Color] = [.green, .teal, .cyan, .blue, .mint]
    let palette = value >= 0 ? inflowColors : outflowColors
    return palette[index % palette.count]
}

import ActivityKit
import SwiftUI
import WidgetKit

struct MarketMonitorLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MarketMonitorAttributes.self) { context in
            LockScreenLiveActivityView(state: context.state)
                .activityBackgroundTint(Color(.systemBackground))
                .activitySystemActionForegroundColor(.primary)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(context.state.sectorName)
                            .font(.headline)
                        Text(context.state.status.title)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(MarketFlowFormatters.signedAmount(context.state.currentValue, unit: context.state.unit))
                            .font(.headline)
                        Text(MarketFlowFormatters.time(context.state.updatedAt))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }

                DynamicIslandExpandedRegion(.bottom) {
                    LiveActivityProgressView(state: context.state)
                }
            } compactLeading: {
                Text(context.state.sectorName)
                    .font(.caption2.weight(.semibold))
                    .lineLimit(1)
            } compactTrailing: {
                Text(MarketFlowFormatters.percent(context.state.progress))
                    .font(.caption2.weight(.semibold))
                    .monospacedDigit()
            } minimal: {
                Image(systemName: context.state.status == .reached ? "checkmark.circle.fill" : "chart.line.uptrend.xyaxis")
                    .foregroundStyle(context.state.status == .reached ? .green : .primary)
            }
        }
    }
}

private struct LockScreenLiveActivityView: View {
    let state: MarketMonitorAttributes.ContentState

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                Text(MarketFlowFormatters.time(state.updatedAt))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            Text("当前 \(MarketFlowFormatters.signedAmount(state.currentValue, unit: state.unit)) / 目标 \(MarketFlowFormatters.signedAmount(state.targetValue, unit: state.unit))")
                .font(.subheadline)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Text(remainingText)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(state.status == .reached ? .green : .secondary)

            LiveActivityProgressView(state: state)
        }
        .padding()
    }

    private var title: String {
        state.status == .reached ? "\(state.sectorName)已达到预期" : "\(state.sectorName)资金流监控"
    }

    private var remainingText: String {
        if state.status == .reached {
            let exceeded = abs(state.currentValue - state.targetValue)
            return "已超过目标 \(MarketFlowFormatters.signedAmount(exceeded, unit: state.unit))"
        }
        return "还差 \(MarketFlowFormatters.signedAmount(state.remainingValue, unit: state.unit))"
    }
}

private struct LiveActivityProgressView: View {
    let state: MarketMonitorAttributes.ContentState

    var body: some View {
        HStack(spacing: 8) {
            ProgressView(value: state.progress)
                .tint(state.status == .reached ? .green : .red)
            Text(MarketFlowFormatters.percent(state.progress))
                .font(.caption.monospacedDigit().weight(.semibold))
                .frame(width: 46, alignment: .trailing)
        }
    }
}

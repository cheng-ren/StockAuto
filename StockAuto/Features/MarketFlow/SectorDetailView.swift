import SwiftUI

struct SectorDetailView: View {
    let sector: SectorFlow

    @State private var direction: MonitorDirection
    @State private var targetText: String
    @State private var activeTarget: MonitorTarget?
    @State private var statusMessage: String?
    @State private var simulatedCurrentValue: Double

    init(sector: SectorFlow) {
        self.sector = sector
        let initialDirection: MonitorDirection = sector.netInflow >= 0 ? .greaterThanOrEqual : .lessThanOrEqual
        _direction = State(initialValue: initialDirection)
        _targetText = State(initialValue: String(format: "%.0f", initialDirection == .greaterThanOrEqual ? max(100, sector.netInflow + 10) : min(-100, sector.netInflow - 10)))
        _simulatedCurrentValue = State(initialValue: sector.netInflow)
    }

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(sector.name)
                            .font(.title2.weight(.semibold))
                        Spacer()
                        Text(MarketFlowFormatters.time(sector.updatedAt))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Text(MarketFlowFormatters.signedAmount(simulatedCurrentValue, unit: sector.unit))
                        .font(.system(.largeTitle, design: .rounded).weight(.bold))
                        .foregroundStyle(simulatedCurrentValue >= 0 ? .red : .green)

                    if let target = activeTarget {
                        let state = LiveActivityManager.shared.makeState(target: target, currentValue: simulatedCurrentValue, status: nil)
                        ProgressView(value: state.progress)
                        Text("\(state.status.title) · 还差 \(MarketFlowFormatters.signedAmount(state.remainingValue, unit: sector.unit))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 6)
            }

            Section("监控目标") {
                Picker("方向", selection: $direction) {
                    ForEach(MonitorDirection.allCases, id: \.self) { item in
                        Text(item.title).tag(item)
                    }
                }

                HStack {
                    Text("目标值")
                    TextField("100", text: $targetText)
                        .keyboardType(.numbersAndPunctuation)
                        .multilineTextAlignment(.trailing)
                    Text(sector.unit)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Live Activity") {
                Button {
                    Task { await startActivity() }
                } label: {
                    Label("启动监控", systemImage: "dot.radiowaves.left.and.right")
                }

                Button {
                    Task { await updateActivity() }
                } label: {
                    Label("前台更新", systemImage: "arrow.triangle.2.circlepath")
                }
                .disabled(activeTarget == nil)

                Button(role: .destructive) {
                    Task { await endActivity() }
                } label: {
                    Label("停止监控", systemImage: "stop.circle")
                }
                .disabled(activeTarget == nil)
            }

            Section("调试当前值") {
                Slider(
                    value: $simulatedCurrentValue,
                    in: min(-160, sector.netInflow - 50)...max(160, sector.netInflow + 50),
                    step: 1
                )
                Text(MarketFlowFormatters.signedAmount(simulatedCurrentValue, unit: sector.unit))
                    .font(.callout.monospacedDigit())
            }

            if let statusMessage {
                Section {
                    Text(statusMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(sector.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func makeTarget() -> MonitorTarget? {
        guard let targetValue = Double(targetText.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            statusMessage = "目标值格式不正确"
            return nil
        }

        return MonitorTarget(
            id: activeTarget?.id ?? UUID().uuidString,
            sectorId: sector.id,
            sectorName: sector.name,
            direction: direction,
            targetValue: targetValue,
            unit: sector.unit,
            createdAt: activeTarget?.createdAt ?? Date()
        )
    }

    @MainActor
    private func startActivity() async {
        guard let target = makeTarget() else { return }

        do {
            try await LiveActivityManager.shared.start(target: target, currentValue: simulatedCurrentValue)
            activeTarget = target
            statusMessage = "已启动 Live Activity，并预留 push token 上传逻辑"
        } catch {
            statusMessage = error.localizedDescription
        }
    }

    @MainActor
    private func updateActivity() async {
        guard let target = activeTarget else { return }
        await LiveActivityManager.shared.update(target: target, currentValue: simulatedCurrentValue)
        statusMessage = "已更新 Live Activity"
    }

    @MainActor
    private func endActivity() async {
        guard let target = activeTarget else { return }
        await LiveActivityManager.shared.end(target: target, currentValue: simulatedCurrentValue)
        activeTarget = nil
        statusMessage = "已请求结束 Live Activity"
    }
}

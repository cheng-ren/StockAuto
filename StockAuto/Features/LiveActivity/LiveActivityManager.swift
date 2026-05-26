import ActivityKit
import Foundation

enum LiveActivityError: LocalizedError {
    case notAuthorized

    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Live Activity 未开启，请在系统设置中允许实时活动。"
        }
    }
}

final class LiveActivityManager {
    static let shared = LiveActivityManager()

    private init() {}

    func start(target: MonitorTarget, currentValue: Double) async throws {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            throw LiveActivityError.notAuthorized
        }

        let state = makeState(target: target, currentValue: currentValue, status: nil)
        let attributes = MarketMonitorAttributes(
            targetId: target.id,
            sectorId: target.sectorId,
            sectorName: target.sectorName,
            direction: target.direction
        )

        let activity = try Activity<MarketMonitorAttributes>.request(
            attributes: attributes,
            content: ActivityContent(state: state, staleDate: nil),
            pushType: .token
        )

        Task {
            for await tokenData in activity.pushTokenUpdates {
                let token = tokenData.map { String(format: "%02x", $0) }.joined()
                await uploadLiveActivityToken(token, targetId: target.id)
            }
        }
    }

    func update(target: MonitorTarget, currentValue: Double) async {
        let state = makeState(target: target, currentValue: currentValue, status: nil)
        await update(targetId: target.id, state: state)
    }

    func update(targetId: String, state: MarketMonitorAttributes.ContentState) async {
        guard let activity = Activity<MarketMonitorAttributes>.activities.first(where: {
            $0.attributes.targetId == targetId
        }) else {
            return
        }

        await activity.update(
            ActivityContent(
                state: state,
                staleDate: Calendar.current.date(byAdding: .minute, value: 2, to: Date())
            )
        )
    }

    func end(target: MonitorTarget, currentValue: Double) async {
        let finalState = makeState(target: target, currentValue: currentValue, status: .ended)
        await end(targetId: target.id, finalState: finalState)
    }

    func end(targetId: String, finalState: MarketMonitorAttributes.ContentState) async {
        guard let activity = Activity<MarketMonitorAttributes>.activities.first(where: {
            $0.attributes.targetId == targetId
        }) else {
            return
        }

        await activity.end(
            ActivityContent(state: finalState, staleDate: nil),
            dismissalPolicy: .after(Date().addingTimeInterval(1_800))
        )
    }

    func makeState(
        target: MonitorTarget,
        currentValue: Double,
        status explicitStatus: MonitorStatus?
    ) -> MarketMonitorAttributes.ContentState {
        let remaining = MarketFlowMath.calculateRemaining(
            current: currentValue,
            target: target.targetValue,
            direction: target.direction
        )
        let progress = MarketFlowMath.calculateProgress(
            current: currentValue,
            target: target.targetValue,
            direction: target.direction
        )
        let reached = MarketFlowMath.isReached(
            current: currentValue,
            target: target.targetValue,
            direction: target.direction
        )

        return MarketMonitorAttributes.ContentState(
            sectorName: target.sectorName,
            currentValue: currentValue,
            targetValue: target.targetValue,
            remainingValue: remaining,
            progress: progress,
            unit: target.unit,
            status: explicitStatus ?? (reached ? .reached : .monitoring),
            updatedAt: Date()
        )
    }

    private func uploadLiveActivityToken(_ token: String, targetId: String) async {
        // Hook for POST /api/live-activities/token when the backend is ready.
        print("Live Activity token target=\(targetId) token=\(token)")
    }
}

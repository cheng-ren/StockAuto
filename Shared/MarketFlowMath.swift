import Foundation

enum MarketFlowMath {
    static func isReached(current: Double, target: Double, direction: MonitorDirection) -> Bool {
        switch direction {
        case .greaterThanOrEqual:
            return current >= target
        case .lessThanOrEqual:
            return current <= target
        }
    }

    static func calculateRemaining(current: Double, target: Double, direction: MonitorDirection) -> Double {
        switch direction {
        case .greaterThanOrEqual:
            return max(target - current, 0)
        case .lessThanOrEqual:
            return max(current - target, 0)
        }
    }

    static func calculateProgress(current: Double, target: Double, direction: MonitorDirection) -> Double {
        guard target != 0 else { return 0 }

        switch direction {
        case .greaterThanOrEqual:
            return min(max(current / target, 0), 1)
        case .lessThanOrEqual:
            let absTarget = abs(target)
            guard absTarget != 0 else { return 0 }
            return min(max(abs(current) / absTarget, 0), 1)
        }
    }
}

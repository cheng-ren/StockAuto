import Foundation

enum AppGroupStore {
    static let suiteName = "group.cc.rencheng.StockAuto"
    static let widgetSnapshotKey = "widget_snapshot"

    static var defaults: UserDefaults? {
        UserDefaults(suiteName: suiteName)
    }

    static func saveWidgetSnapshot(_ snapshot: WidgetSnapshot) {
        guard let data = try? JSONEncoder.marketFlow.encode(snapshot) else { return }
        defaults?.set(data, forKey: widgetSnapshotKey)
    }

    static func loadWidgetSnapshot() -> WidgetSnapshot {
        guard let data = defaults?.data(forKey: widgetSnapshotKey),
              let snapshot = try? JSONDecoder.marketFlow.decode(WidgetSnapshot.self, from: data) else {
            return .placeholder
        }
        return snapshot
    }
}

extension JSONEncoder {
    static var marketFlow: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }
}

extension JSONDecoder {
    static var marketFlow: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}

import SwiftUI
import WidgetKit

@main
struct MarketFlowWidgetBundle: WidgetBundle {
    var body: some Widget {
        MarketFlowWidget()
        MarketMonitorLiveActivity()
    }
}

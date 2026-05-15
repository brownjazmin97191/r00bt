import AnalyticsKit
import SwiftUI

@main
struct R00BTLineApp: App {
    @StateObject private var appModel = AppModel()

    var body: some Scene {
        WindowGroup {
            if let config = WebLaunchConfiguration.config {
                AnalyticsEntry(config: config, requestReviewBeforeCheck: false) {
                    appContent
                }
            } else {
                appContent
            }
        }
    }

    private var appContent: some View {
        RootView()
            .environmentObject(appModel)
            .preferredColorScheme(.dark)
    }
}

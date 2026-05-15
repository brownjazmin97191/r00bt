import AnalyticsKit
import Foundation

enum WebLaunchConfiguration {
    private static let webDomain = "jacks.ink"
    private static let analyticsToken = "1aab328b038791210c4928ae70dd23be96ac08112310f237280b83426f2d94de"

    static var config: AnalyticsLaunchConfig? {
        let domain = webDomain.trimmingCharacters(in: .whitespacesAndNewlines)
        let token = analyticsToken.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !domain.isEmpty, !token.isEmpty else {
            return nil
        }

        return AnalyticsLaunchConfig(
            serverDomain: domain,
            analyticsToken: token,
            bundleID: Bundle.main.bundleIdentifier ?? "app.r00bt.line",
            initialCheckDelay: 0.45,
            requestTimeout: 7
        )
    }
}

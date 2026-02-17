import Foundation

public enum ThirdPartyObservabilityAvailability {
    public static func isFirebaseAnalyticsAvailable() -> Bool {
        NSClassFromString("FIRAnalytics") != nil
    }

    public static func isFirebaseConfigured(bundle: Bundle = .main) -> Bool {
        bundle.url(forResource: "GoogleService-Info", withExtension: "plist") != nil
    }

    public static func isDynatraceAvailable() -> Bool {
        NSClassFromString("Dynatrace") != nil
    }

    public static func isFullStoryAvailable() -> Bool {
        (NSClassFromString("FS") ?? NSClassFromString("FullStory")) != nil
    }
}


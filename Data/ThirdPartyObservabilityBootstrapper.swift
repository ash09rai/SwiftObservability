import Foundation

public enum ThirdPartyObservabilityBootstrapper {
    public static func bootstrapIfPossible(bundle: Bundle = .main) {
        bootstrapFirebaseIfPossible(bundle: bundle)
        bootstrapFullStoryIfPossible(bundle: bundle)
        bootstrapDynatraceIfPossible(bundle: bundle)
    }

    private static func bootstrapFirebaseIfPossible(bundle: Bundle) {
        guard ThirdPartyObservabilityAvailability.isFirebaseAnalyticsAvailable() else {
            return
        }

        guard ThirdPartyObservabilityAvailability.isFirebaseConfigured(bundle: bundle) else {
            // Avoid calling configure without a config file; older Firebase builds can be strict.
            return
        }

        guard let firAppClass = NSClassFromString("FIRApp") as? NSObject.Type else {
            return
        }

        let defaultAppSelector = NSSelectorFromString("defaultApp")
        if firAppClass.responds(to: defaultAppSelector),
           let unmanaged = firAppClass.perform(defaultAppSelector),
           unmanaged.takeUnretainedValue() is NSObject {
            return
        }

        let configureSelector = NSSelectorFromString("configure")
        guard firAppClass.responds(to: configureSelector) else {
            return
        }

        _ = firAppClass.perform(configureSelector)
    }

    private static func bootstrapFullStoryIfPossible(bundle: Bundle) {
        guard ThirdPartyObservabilityAvailability.isFullStoryAvailable() else {
            return
        }

        // Optional configuration: set either key in Info.plist.
        let orgId = (bundle.object(forInfoDictionaryKey: "FullStoryOrgId") as? String)
            ?? (bundle.object(forInfoDictionaryKey: "FULLSTORY_ORG_ID") as? String)

        guard let orgId, !orgId.isEmpty else {
            return
        }

        guard let fullStoryClass = (NSClassFromString("FS") ?? NSClassFromString("FullStory")) as? NSObject.Type else {
            return
        }

        for selectorName in [
            "startWithOrgId:",
            "startWithOrgID:",
            "start:"
        ] {
            let selector = NSSelectorFromString(selectorName)
            if fullStoryClass.responds(to: selector) {
                _ = fullStoryClass.perform(selector, with: orgId)
                return
            }
        }
    }

    private static func bootstrapDynatraceIfPossible(bundle: Bundle) {
        guard ThirdPartyObservabilityAvailability.isDynatraceAvailable() else {
            return
        }

        guard let dynatraceClass = NSClassFromString("Dynatrace") as? NSObject.Type else {
            return
        }

        // Dynatrace often starts via configuration/agent setup. If an explicit startup API exists,
        // try it without assuming a specific config format.
        for selectorName in [
            "startup",
            "start"
        ] {
            let selector = NSSelectorFromString(selectorName)
            if dynatraceClass.responds(to: selector) {
                _ = dynatraceClass.perform(selector)
                return
            }
        }

        _ = bundle
    }
}


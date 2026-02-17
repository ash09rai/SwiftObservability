import Foundation

public struct FullStoryObservabilitySink: ObservabilitySink, Sendable {
    public init() {}

    public func emit(_ signal: TelemetrySignal) {
        guard let fullStoryClass = (NSClassFromString("FS") ?? NSClassFromString("FullStory")) as? NSObject.Type else {
            return
        }

        let selector = NSSelectorFromString("event:properties:")
        guard fullStoryClass.responds(to: selector) else {
            return
        }

        let properties = signal.metadata.mapValues { TelemetryFoundationBridge.foundationValue($0) }
        _ = fullStoryClass.perform(selector, with: "\(signal.kind.rawValue):\(signal.name)", with: properties)
    }

    public func setUserId(_ userId: String?) {
        guard let fullStoryClass = (NSClassFromString("FS") ?? NSClassFromString("FullStory")) as? NSObject.Type else {
            return
        }

        for selectorName in [
            "identify:",
            "identifyUser:",
            "setUserId:"
        ] {
            let selector = NSSelectorFromString(selectorName)
            if fullStoryClass.responds(to: selector) {
                _ = fullStoryClass.perform(selector, with: userId)
                return
            }
        }
    }

    public func setUserProperties(_ properties: TelemetryMetadata) {
        guard let fullStoryClass = (NSClassFromString("FS") ?? NSClassFromString("FullStory")) as? NSObject.Type else {
            return
        }

        let foundation = properties.mapValues { TelemetryFoundationBridge.foundationValue($0) }

        for selectorName in [
            "setUserVars:",
            "setUserProperties:"
        ] {
            let selector = NSSelectorFromString(selectorName)
            if fullStoryClass.responds(to: selector) {
                _ = fullStoryClass.perform(selector, with: foundation)
                return
            }
        }
    }
}

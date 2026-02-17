import Foundation

public struct DynatraceObservabilitySink: ObservabilitySink, Sendable {
    public init() {}

    public func emit(_ signal: TelemetrySignal) {
        guard let dynatraceClass = NSClassFromString("Dynatrace") as? NSObject.Type else {
            return
        }

        // Dynatrace SDK APIs vary by version/config. This sink intentionally uses dynamic invocation
        // to keep the observability layer compiling even when the SDK isn't integrated yet.
        let selector = NSSelectorFromString("reportEventWithName:attributes:")
        guard dynatraceClass.responds(to: selector) else {
            return
        }

        let attributes = signal.metadata.mapValues { TelemetryFoundationBridge.foundationValue($0) }
        _ = dynatraceClass.perform(selector, with: "\(signal.kind.rawValue):\(signal.name)", with: attributes)
    }

    public func setUserId(_ userId: String?) {
        guard let dynatraceClass = NSClassFromString("Dynatrace") as? NSObject.Type else {
            return
        }

        let selector = NSSelectorFromString("identifyUser:")
        guard dynatraceClass.responds(to: selector) else {
            return
        }

        _ = dynatraceClass.perform(selector, with: userId)
    }
}

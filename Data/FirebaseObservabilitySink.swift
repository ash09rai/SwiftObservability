import Foundation

public struct FirebaseObservabilitySink: ObservabilitySink, Sendable {
    public init() {}

    public func emit(_ signal: TelemetrySignal) {
        let eventName = FirebaseSanitizer.sanitizeEventName(firebaseEventName(for: signal))
        let params = FirebaseSanitizer.sanitizeParameters(signal.firebaseParameters)

        FirebaseBridge.logEvent(name: eventName, parameters: params)
    }

    public func setUserId(_ userId: String?) {
        FirebaseBridge.setUserId(userId)
    }

    public func setUserProperties(_ properties: TelemetryMetadata) {
        for (key, value) in properties {
            FirebaseBridge.setUserProperty(
                TelemetryFoundationBridge.stringValue(value, maxLength: 100),
                forName: FirebaseSanitizer.sanitizeParamName(key)
            )
        }
    }

    private func firebaseEventName(for signal: TelemetrySignal) -> String {
        switch signal.kind {
        case .event:
            return "event_\(signal.name)"
        case .action:
            return "action_\(signal.name)"
        case .screenView:
            return "screen_view"
        case .log:
            return "log"
        case .metric:
            return "metric_\(signal.name)"
        case .error:
            return "error"
        }
    }
}

private extension TelemetrySignal {
    var firebaseParameters: TelemetryMetadata {
        var params = metadata

        switch kind {
        case .screenView:
            params["screen_name"] = .string(name)

        case .log:
            if let level {
                params["level"] = .string(level.rawValue)
            }
            if let message {
                params["message"] = .string(message)
            }

        case .metric:
            if let metricValue {
                params["value"] = .double(metricValue)
            }
            if let metricUnit {
                params["unit"] = .string(metricUnit.rawValue)
            }

        case .error:
            if let errorType {
                params["type"] = .string(errorType)
            }
            if let errorMessage {
                params["message"] = .string(errorMessage)
            }
            if isFatal {
                params["fatal"] = .bool(true)
            }

        case .event, .action:
            break
        }

        return params
    }
}

private enum FirebaseBridge {
    static func logEvent(name: String, parameters: [String: NSObject]) {
        guard let analyticsClass = NSClassFromString("FIRAnalytics") as? NSObject.Type else {
            return
        }

        let selector = NSSelectorFromString("logEventWithName:parameters:")
        guard analyticsClass.responds(to: selector) else {
            return
        }

        _ = analyticsClass.perform(selector, with: name, with: parameters)
    }

    static func setUserId(_ userId: String?) {
        guard let analyticsClass = NSClassFromString("FIRAnalytics") as? NSObject.Type else {
            return
        }

        let selector = NSSelectorFromString("setUserID:")
        guard analyticsClass.responds(to: selector) else {
            return
        }

        _ = analyticsClass.perform(selector, with: userId)
    }

    static func setUserProperty(_ value: String?, forName name: String) {
        guard let analyticsClass = NSClassFromString("FIRAnalytics") as? NSObject.Type else {
            return
        }

        let selector = NSSelectorFromString("setUserPropertyString:forName:")
        guard analyticsClass.responds(to: selector) else {
            return
        }

        _ = analyticsClass.perform(selector, with: value, with: name)
    }
}

private enum FirebaseSanitizer {
    static func sanitizeEventName(_ name: String) -> String {
        sanitizeIdentifier(name, maxLength: 40, fallbackPrefix: "e_")
    }

    static func sanitizeParamName(_ name: String) -> String {
        sanitizeIdentifier(name, maxLength: 40, fallbackPrefix: "p_")
    }

    static func sanitizeParameters(_ metadata: TelemetryMetadata) -> [String: NSObject] {
        var result: [String: NSObject] = [:]
        result.reserveCapacity(metadata.count)

        for (key, value) in metadata {
            let sanitizedKey = sanitizeParamName(key)
            if sanitizedKey.isEmpty {
                continue
            }

            result[sanitizedKey] = foundationValue(value)
        }

        return result
    }

    static func foundationValue(_ value: TelemetryValue) -> NSObject {
        TelemetryFoundationBridge.foundationValue(value, maxStringLength: 100)
    }

    private static func sanitizeIdentifier(_ raw: String, maxLength: Int, fallbackPrefix: String) -> String {
        let lowered = raw.lowercased()
        let allowed = lowered.map { character -> Character in
            if character.isLetter || character.isNumber {
                return character
            }
            return "_"
        }

        let collapsed = String(allowed)
            .replacingOccurrences(of: "__+", with: "_", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "_"))

        let ensuredStartsWithLetter: String
        if collapsed.first?.isLetter == true {
            ensuredStartsWithLetter = collapsed
        } else if collapsed.isEmpty {
            ensuredStartsWithLetter = fallbackPrefix
        } else {
            ensuredStartsWithLetter = fallbackPrefix + collapsed
        }

        return truncate(ensuredStartsWithLetter, maxLength: maxLength)
    }

    private static func truncate(_ value: String, maxLength: Int) -> String {
        guard value.count > maxLength else {
            return value
        }
        let endIndex = value.index(value.startIndex, offsetBy: maxLength)
        return String(value[..<endIndex])
    }
}

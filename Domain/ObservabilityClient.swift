public protocol ObservabilityClient: Sendable {
    func emit(_ signal: TelemetrySignal)
    func setUserId(_ userId: String?)
    func setUserProperties(_ properties: TelemetryMetadata)
}

public extension ObservabilityClient {
    func event(_ name: String, metadata: TelemetryMetadata = [:]) {
        emit(.event(name: name, metadata: metadata))
    }

    func action(_ name: String, metadata: TelemetryMetadata = [:]) {
        emit(.action(name: name, metadata: metadata))
    }

    func screenView(_ name: String, metadata: TelemetryMetadata = [:]) {
        emit(.screenView(name: name, metadata: metadata))
    }

    func log(_ message: String, level: TelemetryLevel = .info, metadata: TelemetryMetadata = [:]) {
        emit(.log(level: level, message: message, metadata: metadata))
    }

    func metric(
        _ name: String,
        value: Double,
        unit: TelemetryMetricUnit,
        metadata: TelemetryMetadata = [:]
    ) {
        emit(.metric(name: name, value: value, unit: unit, metadata: metadata))
    }

    func error(_ error: Error, isFatal: Bool = false, metadata: TelemetryMetadata = [:]) {
        emit(.error(error, isFatal: isFatal, metadata: metadata))
    }

    func journey(_ journey: String, step: String, metadata: TelemetryMetadata = [:]) {
        var combined = metadata
        combined["journey"] = .string(journey)
        combined["step"] = .string(step)
        action("journey_step", metadata: combined)
    }
}

public struct NoopObservabilityClient: ObservabilityClient, Sendable {
    public static let shared = NoopObservabilityClient()

    public init() {}

    public func emit(_ signal: TelemetrySignal) {}
    public func setUserId(_ userId: String?) {}
    public func setUserProperties(_ properties: TelemetryMetadata) {}
}

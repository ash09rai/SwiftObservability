public protocol ObservabilitySink: Sendable {
    func emit(_ signal: TelemetrySignal)
    func setUserId(_ userId: String?)
    func setUserProperties(_ properties: TelemetryMetadata)
}

public extension ObservabilitySink {
    func setUserId(_ userId: String?) {}
    func setUserProperties(_ properties: TelemetryMetadata) {}
}

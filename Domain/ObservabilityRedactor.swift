public protocol ObservabilityRedactor: Sendable {
    func redact(_ metadata: TelemetryMetadata) -> TelemetryMetadata
}

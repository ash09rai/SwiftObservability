public enum TelemetryValue: Sendable, Equatable {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case redacted
}

public typealias TelemetryMetadata = [String: TelemetryValue]

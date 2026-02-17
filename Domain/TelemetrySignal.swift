public enum TelemetryKind: String, Sendable, Equatable {
    case event
    case action
    case screenView
    case log
    case metric
    case error
}

public enum TelemetryLevel: String, Sendable, Equatable {
    case trace
    case debug
    case info
    case notice
    case warning
    case error
    case critical
}

public enum TelemetryMetricUnit: String, Sendable, Equatable {
    case milliseconds
    case seconds
    case bytes
    case count
    case percent
}

public struct TelemetrySignal: Sendable, Equatable {
    public var kind: TelemetryKind
    public var name: String
    public var level: TelemetryLevel?
    public var message: String?
    public var metricValue: Double?
    public var metricUnit: TelemetryMetricUnit?
    public var errorType: String?
    public var errorMessage: String?
    public var isFatal: Bool
    public var metadata: TelemetryMetadata

    public init(
        kind: TelemetryKind,
        name: String,
        level: TelemetryLevel? = nil,
        message: String? = nil,
        metricValue: Double? = nil,
        metricUnit: TelemetryMetricUnit? = nil,
        errorType: String? = nil,
        errorMessage: String? = nil,
        isFatal: Bool = false,
        metadata: TelemetryMetadata = [:]
    ) {
        self.kind = kind
        self.name = name
        self.level = level
        self.message = message
        self.metricValue = metricValue
        self.metricUnit = metricUnit
        self.errorType = errorType
        self.errorMessage = errorMessage
        self.isFatal = isFatal
        self.metadata = metadata
    }

    public static func event(name: String, metadata: TelemetryMetadata = [:]) -> Self {
        TelemetrySignal(kind: .event, name: name, metadata: metadata)
    }

    public static func action(name: String, metadata: TelemetryMetadata = [:]) -> Self {
        TelemetrySignal(kind: .action, name: name, metadata: metadata)
    }

    public static func screenView(name: String, metadata: TelemetryMetadata = [:]) -> Self {
        TelemetrySignal(kind: .screenView, name: name, metadata: metadata)
    }

    public static func log(
        level: TelemetryLevel,
        message: String,
        metadata: TelemetryMetadata = [:]
    ) -> Self {
        TelemetrySignal(kind: .log, name: "log", level: level, message: message, metadata: metadata)
    }

    public static func metric(
        name: String,
        value: Double,
        unit: TelemetryMetricUnit,
        metadata: TelemetryMetadata = [:]
    ) -> Self {
        TelemetrySignal(kind: .metric, name: name, metricValue: value, metricUnit: unit, metadata: metadata)
    }

    public static func error(
        type: String,
        message: String,
        isFatal: Bool = false,
        metadata: TelemetryMetadata = [:]
    ) -> Self {
        TelemetrySignal(
            kind: .error,
            name: "error",
            errorType: type,
            errorMessage: message,
            isFatal: isFatal,
            metadata: metadata
        )
    }

    public static func error(
        _ error: Error,
        isFatal: Bool = false,
        metadata: TelemetryMetadata = [:]
    ) -> Self {
        TelemetrySignal.error(
            type: String(reflecting: type(of: error)),
            message: String(describing: error),
            isFatal: isFatal,
            metadata: metadata
        )
    }
}

import Foundation
import os

public struct OSLogObservabilitySink: ObservabilitySink, Sendable {
    private let logger: Logger

    public init(subsystem: String = Bundle.main.bundleIdentifier ?? "Gartner", category: String = "Observability") {
        logger = Logger(subsystem: subsystem, category: category)
    }

    public func emit(_ signal: TelemetrySignal) {
        let renderedMetadata = render(metadata: signal.metadata)

        switch signal.kind {
        case .event, .action, .screenView, .metric:
            let message = "\(signal.kind.rawValue): \(signal.name) \(renderedMetadata)"
            logger.info("\(message, privacy: .public)")

        case .log:
            let message = "\(signal.message ?? "") \(renderedMetadata)"
            logger.log(level: map(level: signal.level), "\(message, privacy: .public)")

        case .error:
            let type = signal.errorType ?? "Unknown"
            let message = "\(type) \(signal.errorMessage ?? "") \(renderedMetadata)"
            logger.error("error: \(message, privacy: .public)")
        }
    }

    private func render(metadata: TelemetryMetadata) -> String {
        guard !metadata.isEmpty else {
            return ""
        }

        let parts = metadata
            .sorted(by: { $0.key < $1.key })
            .map { "\($0.key)=\(render(value: $0.value))" }
        return "[\(parts.joined(separator: ", "))]"
    }

    private func render(value: TelemetryValue) -> String {
        switch value {
        case .string(let string):
            return "\"\(string)\""
        case .int(let int):
            return "\(int)"
        case .double(let double):
            return "\(double)"
        case .bool(let bool):
            return "\(bool)"
        case .redacted:
            return "<redacted>"
        }
    }

    private func map(level: TelemetryLevel?) -> OSLogType {
        switch level {
        case .trace, .debug:
            return .debug
        case .info, .notice:
            return .info
        case .warning:
            return .default
        case .error, .critical:
            return .error
        case .none:
            return .info
        }
    }
}

import Foundation

enum TelemetryFoundationBridge {
    static func foundationValue(_ value: TelemetryValue, maxStringLength: Int? = nil) -> NSObject {
        switch value {
        case .string(let string):
            return (truncate(string, maxLength: maxStringLength) as NSString)
        case .int(let int):
            return NSNumber(value: int)
        case .double(let double):
            return NSNumber(value: double)
        case .bool(let bool):
            return NSNumber(value: bool)
        case .redacted:
            return ("<redacted>" as NSString)
        }
    }

    static func stringValue(_ value: TelemetryValue, maxLength: Int? = nil) -> String? {
        switch value {
        case .string(let string):
            return truncate(string, maxLength: maxLength)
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

    private static func truncate(_ value: String, maxLength: Int?) -> String {
        guard let maxLength, value.count > maxLength else {
            return value
        }

        let endIndex = value.index(value.startIndex, offsetBy: maxLength)
        return String(value[..<endIndex])
    }
}

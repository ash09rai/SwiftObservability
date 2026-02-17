public struct DefaultObservabilityRedactor: ObservabilityRedactor, Sendable {
    public static let defaultSensitiveKeyFragments: [String] = [
        "password",
        "passcode",
        "secret",
        "token",
        "auth",
        "authorization",
        "bearer",
        "api_key",
        "apikey",
        "refresh",
        "jwt",
        "cookie",
        "set-cookie",
        "email",
        "phone",
        "ssn",
        "dob",
        "birth",
        "address",
        "credit",
        "card",
        "cvv",
        "pan"
    ]

    private let sensitiveKeyFragments: [String]

    public init(sensitiveKeyFragments: [String] = DefaultObservabilityRedactor.defaultSensitiveKeyFragments) {
        self.sensitiveKeyFragments = sensitiveKeyFragments
    }

    public func redact(_ metadata: TelemetryMetadata) -> TelemetryMetadata {
        guard !metadata.isEmpty else {
            return metadata
        }

        var redacted = metadata

        for (key, value) in metadata where shouldRedact(key: key, value: value) {
            redacted[key] = .redacted
        }

        return redacted
    }

    private func shouldRedact(key: String, value: TelemetryValue) -> Bool {
        let lowercasedKey = key.lowercased()
        if sensitiveKeyFragments.contains(where: { lowercasedKey.contains($0) }) {
            return true
        }

        switch value {
        case .redacted:
            return true

        case .string(let stringValue):
            return looksLikeSecret(stringValue)

        case .int, .double, .bool:
            return false
        }
    }

    private func looksLikeSecret(_ value: String) -> Bool {
        if value.hasPrefix("Bearer ") {
            return true
        }

        // Heuristic: long single "word" tokens are likely secrets (JWTs, API keys, etc).
        if value.count >= 64, value.split(separator: " ").count == 1 {
            return true
        }

        // Heuristic: JWT-ish prefix.
        if value.hasPrefix("eyJ"), value.split(separator: ".").count == 3 {
            return true
        }

        return false
    }
}

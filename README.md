# GartnerObservability

Shared observability layer that provides a single, structured logging/telemetry abstraction with fan-out to multiple sinks.

## Public API

- `ObservabilityClient` (domain protocol)
- `DefaultObservabilityClient` (fan-out implementation)
- `TelemetrySignal` (structured payload)
- `ObservabilitySink` (destination interface)

## Provider Sinks

This module includes sinks that can forward signals to third-party SDKs when present, without requiring those SDKs at compile time.

- `OSLogObservabilitySink`
- `FirebaseObservabilitySink` (dynamic bridge to `FIRAnalytics` if integrated)
- `DynatraceObservabilitySink` (dynamic bridge placeholder)
- `FullStoryObservabilitySink` (dynamic bridge placeholder)

## Third-Party Bootstrapping

Some SDKs require one-time startup/configuration. `ThirdPartyObservabilityBootstrapper` performs best-effort startup using dynamic invocation, so your app still compiles and runs when SDKs are not present.

Call it early (App init is fine):

```swift
import GartnerObservability

ThirdPartyObservabilityBootstrapper.bootstrapIfPossible()
```

Configuration is optional:

- Firebase: requires `GoogleService-Info.plist` in the app bundle (otherwise bootstrap skips).
- FullStory: set `FullStoryOrgId` (or `FULLSTORY_ORG_ID`) in Info.plist to enable bootstrapping.
- Dynatrace: bootstrap attempts a generic `startup`/`start` if present, but vendor configuration may still be required.

## Security

- Default metadata redaction via `DefaultObservabilityRedactor`.
- Do not log PII or credentials.

## Examples

Create an observability client with multiple sinks:

```swift
import GartnerObservability

let observability = DefaultObservabilityClient(
    sinks: [
        OSLogObservabilitySink(),
        FirebaseObservabilitySink(),
        DynatraceObservabilitySink(),
        FullStoryObservabilitySink()
    ],
    baseMetadata: [
        "app_version": .string("1.0"),
        "build_number": .string("1")
    ]
)
```

Emit structured signals:

```swift
observability.screenView("sign_in")
observability.action("sign_in_go_to_login")
observability.event("notifications_status_refreshed", metadata: ["status": .string("authorized")])
observability.metric("api_latency", value: 120, unit: .milliseconds, metadata: ["endpoint": .string("/v1/profile")])
```

Add a custom sink (for any new provider) and plug it in without changing call-sites:

```swift
import GartnerObservability

struct MySink: ObservabilitySink, Sendable {
    func emit(_ signal: TelemetrySignal) {
        // Forward to your provider SDK here.
    }
}

let client = DefaultObservabilityClient(sinks: [MySink()])
```

## Links

- Module requirements: `GartnerObservability/requirement.md`
- Module rules: `GartnerObservability/rules.md`
- Global rules: `Gartner/Prompting/Architecture/rules.md`

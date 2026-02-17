# GartnerObservability Rules

These rules are additive to the global rules in `Gartner/Prompting/Architecture/rules.md`.

## Architecture

- `Domain/` contains only models + protocols.
- `Data/` contains implementations (client, sinks, redactor).
- Avoid compile-time imports of vendor SDKs in sinks; use adapters or dynamic bridging.

## Security

- Never emit credentials, tokens, or PII in metadata.
- Treat redaction as mandatory; sinks must assume metadata is already redacted but must not defeat redaction.

## Concurrency

- Emission must be fire-and-forget; do not block UI or network operations on logging.
- Avoid unbounded parallelism; prefer bounded fan-out and centralized dispatch.


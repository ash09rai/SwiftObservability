# GartnerObservability Requirements

## Purpose

Provide a single observability abstraction that can emit structured signals and forward them to multiple providers.

## Functional Requirements

- Must support emitting:
  - events
  - actions
  - screen views
  - logs (with severity)
  - metrics (with unit)
  - errors (fatal/non-fatal)
- Must support multiple sinks and fan-out.
- Must support base metadata applied to all signals.

## Non-Functional Requirements

- Logs must be structured, searchable, and safe by default (redaction).
- Must not require third-party SDKs to compile.
- Emission must be non-blocking for the caller.

## Acceptance Criteria

- Redaction is applied to all outbound metadata by default.
- Adding a new provider requires only a new sink implementation (no app-wide refactor).


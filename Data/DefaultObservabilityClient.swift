import Foundation

public struct DefaultObservabilityClient: ObservabilityClient, Sendable {
    private let hub: ObservabilityHub
    private let taskTracker: ObservabilityTaskTracker

    public init(
        sinks: [any ObservabilitySink],
        redactor: any ObservabilityRedactor = DefaultObservabilityRedactor(),
        baseMetadata: TelemetryMetadata = [:]
    ) {
        hub = ObservabilityHub(sinks: sinks, redactor: redactor, baseMetadata: baseMetadata)
        taskTracker = ObservabilityTaskTracker()
    }

    public func emit(_ signal: TelemetrySignal) {
        taskTracker.spawn { await hub.emit(signal) }
    }

    public func setUserId(_ userId: String?) {
        taskTracker.spawn { await hub.setUserId(userId) }
    }

    public func setUserProperties(_ properties: TelemetryMetadata) {
        taskTracker.spawn { await hub.setUserProperties(properties) }
    }

    public func flush() async {
        await taskTracker.waitForAll()
    }
}

actor ObservabilityHub {
    private let sinks: [any ObservabilitySink]
    private let redactor: any ObservabilityRedactor
    private let baseMetadata: TelemetryMetadata

    init(sinks: [any ObservabilitySink], redactor: any ObservabilityRedactor, baseMetadata: TelemetryMetadata) {
        self.sinks = sinks
        self.redactor = redactor
        self.baseMetadata = baseMetadata
    }

    func emit(_ signal: TelemetrySignal) {
        var enriched = signal
        enriched.metadata = redactor.redact(baseMetadata.merging(signal.metadata) { _, new in new })

        for sink in sinks {
            sink.emit(enriched)
        }
    }

    func setUserId(_ userId: String?) {
        for sink in sinks {
            sink.setUserId(userId)
        }
    }

    func setUserProperties(_ properties: TelemetryMetadata) {
        let redactedProperties = redactor.redact(properties)
        for sink in sinks {
            sink.setUserProperties(redactedProperties)
        }
    }
}

final class ObservabilityTaskTracker: @unchecked Sendable {
    private let lock = NSLock()
    private var tasks: [Task<Void, Never>] = []

    func spawn(_ operation: @Sendable @escaping () async -> Void) {
        let task: Task<Void, Never> = Task { await operation() }
        append(task)
    }

    func waitForAll() async {
        while true {
            let pending = drain()

            if pending.isEmpty {
                return
            }

            for task in pending {
                await task.value
            }
        }
    }

    private func append(_ task: Task<Void, Never>) {
        lock.lock()
        tasks.append(task)
        lock.unlock()
    }

    private func drain() -> [Task<Void, Never>] {
        lock.lock()
        let pending = tasks
        tasks.removeAll()
        lock.unlock()
        return pending
    }
}

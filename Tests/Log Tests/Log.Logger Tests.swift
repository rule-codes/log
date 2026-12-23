import Log
import Source
import Synchronization
import Testing

@Suite
struct `Log.Logger Tests` {}

extension `Log.Logger Tests` {

    final class Memory: Log.Handler {
        // swift-linter:disable:next lock without reason
        // REASON: a handler takes records synchronously, on any thread, outside any actor.
        let records = Mutex<[Log.Record]>([])

        func take(_ record: Log.Record) {
            records.withLock { $0.append(record) }
        }
    }

    enum Refusal: Swift.Error {
        case refused
    }
}

extension `Log.Logger Tests` {
    @Test(arguments: Log.Level.allCases, Log.Level.allCases)
    func `A record passes when its level is at least the minimum`(level: Log.Level, minimum: Log.Level) {
        let memory = `Log.Logger Tests`.Memory()
        Log.Logger(handler: memory, minimum: minimum).write(level, "ready")
        let levels = memory.records.withLock { $0.map(\.level) }

        #expect(levels == (level.rawValue >= minimum.rawValue ? [level] : []))
    }

    @Test
    func `The message, error and metadata of a call are built only when its level passes`() {
        let logger = Log.Logger(handler: `Log.Logger Tests`.Memory(), minimum: .info)
        var built: [String] = []
        func build<Value>(_ name: String, _ value: Value) -> Value {
            built.append(name)
            return value
        }
        func attempt(at level: Log.Level) {
            logger.write(
                level,
                build("message", "ready"),
                error: build("error", `Log.Logger Tests`.Refusal.refused),
                metadata: build("metadata", ["attempt": 1])
            )
        }

        attempt(at: .debug)
        #expect(built.isEmpty)

        attempt(at: .info)
        #expect(built == ["message", "error", "metadata"])
    }

    @Test
    func `The metadata of a call replaces that of the logger with the same key`() {
        let memory = `Log.Logger Tests`.Memory()
        let logger = Log.Logger(handler: memory, minimum: .trace, metadata: ["request": 7, "attempt": 1])
        logger.write(.info, "retried", metadata: ["attempt": 2, "last": true])
        logger.write(.info, "done")
        let metadata = memory.records.withLock { $0.map(\.metadata) }

        #expect(metadata == [["request": 7, "attempt": 2, "last": true], ["request": 7, "attempt": 1]])
    }

    @Test
    func `A changed copy leaves the first logger as it was`() {
        let memory = `Log.Logger Tests`.Memory()
        let first = Log.Logger(handler: memory, minimum: .error, metadata: ["request": 7])
        var copy = first
        copy.minimum = .debug
        copy.metadata["user"] = "guest"
        first.write(.debug, "first")
        copy.write(.debug, "copy")
        first.write(.error, "first")
        let records = memory.records.withLock { $0 }

        #expect(records.map(\.message) == ["copy", "first"])
        #expect(records.map(\.metadata) == [["request": 7, "user": "guest"], ["request": 7]])
    }

    @Test
    func `A record carries the error of its call`() {
        let memory = `Log.Logger Tests`.Memory()
        let logger = Log.Logger(handler: memory, minimum: .trace)
        logger.write(.error, "failed", error: `Log.Logger Tests`.Refusal.refused)
        logger.write(.info, "ready")
        let errors = memory.records.withLock { $0.map(\.error) }

        #expect(errors == [Log.Failure(`Log.Logger Tests`.Refusal.refused), nil])
    }

    @Test
    func `Write records the location of its caller`() {
        let memory = `Log.Logger Tests`.Memory()
        let line = #line + 1
        Log.Logger(handler: memory, minimum: .trace).write(.debug, "here")
        let record = memory.records.withLock { $0[0] }

        #expect(record.location.file.id == "Log_Tests/Log.Logger Tests.swift")
        #expect(record.location.line == Text.Line.Number(UInt(line)))
        #expect(record.location.file.path == #filePath)
    }
}

import Log
import Source
import Synchronization
import Testing

@Suite
struct `Log.Handler Tests` {}

extension `Log.Handler Tests` {

    final class Memory: Log.Handler {
        // swift-linter:disable:next lock without reason
        // REASON: a handler takes records synchronously, on any thread, outside any actor.
        let records = Mutex<[Log.Record]>([])

        func take(_ record: Log.Record) {
            records.withLock { $0.append(record) }
        }
    }

    struct Library {
        let logger: Log.Logger

        func run() {
            logger.write(.info, "started", metadata: ["attempt": "1"])
            logger.write(.error, "failed", metadata: ["reasons": ["timeout", "refused"]])
        }
    }
}

extension `Log.Handler Tests` {
    @Test
    func `A library writes records that a memory handler reads back`() {
        let memory = `Log.Handler Tests`.Memory()
        `Log.Handler Tests`.Library(logger: Log.Logger(handler: memory, minimum: .trace)).run()
        let records = memory.records.withLock { $0 }

        #expect(records.map(\.level) == [.info, .error])
        #expect(records.map(\.message) == ["started", "failed"])
        #expect(records[0].metadata == ["attempt": .string("1")])
        #expect(records[1].metadata == ["reasons": .array([.string("timeout"), .string("refused")])])
        #expect(records[0].location.file.id == "Log_Tests/Log.Handler Tests.swift")
    }
}

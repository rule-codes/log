import Log
import Source
import Synchronization
import Testing

enum `Log.Handler Tests` {}

extension `Log.Handler Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
    }
}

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
        let handler: any Log.Handler

        func run() {
            handler.write(.info, "started", metadata: ["attempt": "1"])
            handler.write(.error, "failed", metadata: ["reasons": ["timeout", "refused"]])
        }
    }
}

extension `Log.Handler Tests`.Test.Unit {
    @Test
    func `A library writes records that a memory handler reads back`() {
        let memory = `Log.Handler Tests`.Memory()
        `Log.Handler Tests`.Library(handler: memory).run()
        let records = memory.records.withLock { $0 }

        #expect(records.map(\.level) == [.info, .error])
        #expect(records.map(\.message) == ["started", "failed"])
        #expect(records[0].metadata == ["attempt": .string("1")])
        #expect(records[1].metadata == ["reasons": .array([.string("timeout"), .string("refused")])])
        #expect(records[0].location.file.id == "Log_Tests/Log.Handler Tests.swift")
    }

    @Test
    func `Write records the location of its caller`() {
        let memory = `Log.Handler Tests`.Memory()
        let line = #line + 1
        memory.write(.debug, "here")
        let record = memory.records.withLock { $0[0] }

        #expect(record.location.line == Text.Line.Number(UInt(line)))
        #expect(record.location.file.path == #filePath)
    }

    @Test
    func `A record keeps what it was given`() {
        let location = Source.Location(fileID: "Module/File.swift", line: 3, column: 5)
        let record = Log.Record(
            level: .warning,
            message: "low disk",
            metadata: ["free": ["bytes": "1024"]],
            location: location
        )
        #expect(record.level == .warning)
        #expect(record.message == "low disk")
        #expect(record.metadata["free"] == .dictionary(["bytes": .string("1024")]))
        #expect(record.location == location)
    }

    @Test
    func `A dictionary literal with a repeated key keeps the last value`() {
        let value = Log.Value(dictionaryLiteral: ("attempt", "1"), ("attempt", "2"))
        #expect(value == .dictionary(["attempt": .string("2")]))
    }
}

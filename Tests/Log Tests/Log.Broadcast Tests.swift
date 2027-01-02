import Log
import Log_Test_Support
import Source
import Synchronization
import Testing

@Suite
struct `Log.Broadcast Tests` {}

extension `Log.Broadcast Tests` {

    final class Memory: Log.Handler {
        // swift-linter:disable:next lock without reason
        // REASON: a handler takes records synchronously, on any thread, outside any actor.
        let records = Mutex<[Log.Record]>([])

        func take(_ record: Log.Record) {
            records.withLock { $0.append(record) }
        }
    }
}

extension `Log.Broadcast Tests` {
    @Test
    func `Each handler gets each record once, in order`() {
        let first = `Log.Broadcast Tests`.Memory()
        let second = `Log.Broadcast Tests`.Memory()
        let logger = Log.Logger(handler: Log.Broadcast(first, second), minimum: .trace)

        logger.write(.info, "one")
        logger.write(.error, "two")

        for memory in [first, second] {
            #expect(memory.records.withLock { $0.map(\.message) } == ["one", "two"])
        }
    }
    @Test
    func `A broadcast delivers each record to its handlers, once and in order`() {
        let memory = `Log.Broadcast Tests`.Memory()
        let records = ["one", "two"].map { message in
            Log.Record(
                level: .info,
                message: message,
                location: Source.Location(fileID: "Module/File.swift", filePath: "/File.swift", line: 1, column: 1)
            )
        }

        #expect(
            Log.Laws.delivers(records, to: Log.Broadcast(memory)) {
                memory.records.withLock { $0 }
            }
        )
    }
}

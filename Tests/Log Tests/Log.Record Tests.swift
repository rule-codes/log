import Log
import Source
import Testing

@Suite
struct `Log.Record Tests` {}

extension `Log.Record Tests` {

    enum Refusal: Swift.Error {
        case refused
        case expired
    }

    static func record(error: (any Swift.Error)?) -> Log.Record {
        Log.Record(
            level: .error,
            message: "failed",
            error: error,
            location: Source.Location(fileID: "Module/File.swift", line: 3, column: 5)
        )
    }
}

extension `Log.Record Tests` {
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
    func `Records are equal when their errors are`() {
        let record = `Log.Record Tests`.record(error: `Log.Record Tests`.Refusal.refused)
        let same = `Log.Record Tests`.record(error: `Log.Record Tests`.Refusal.refused)

        #expect(record == same)
        #expect(Set([record, same]).count == 1)
        #expect(record != `Log.Record Tests`.record(error: `Log.Record Tests`.Refusal.expired))
        #expect(record != `Log.Record Tests`.record(error: nil))
    }
}

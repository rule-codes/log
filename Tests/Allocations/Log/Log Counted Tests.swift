#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Log
    import Testing

    private struct Discard: Log.Handler {
        func take(_ record: Log.Record) {
            Benchmark.consume(record)
        }
    }

    private struct Refusal: Swift.Error {
        let reason: String
    }

    private struct Closed: Swift::Error, CustomStringConvertible {
        let description: String
    }

    extension Allocations {
        @Test
        func `Keeping an error that states its own text`() {
            let error: any Swift::Error = Closed(description: "the connection was closed by the other side")
            Self.record("Log.Failure.init(_:)", expected: 0) {
                Benchmark.consume(Log.Failure(error))
            }
        }

        @Test
        func `Writing below the minimum of a logger`() {
            let logger = Log.Logger(handler: Discard(), minimum: .error, metadata: ["request": 7])
            let reason = "the connection was closed by the other side"
            Self.record(
                "Log.Logger.write(_:_:error:metadata:fileID:filePath:line:column:)",
                expected: 0
            ) {
                logger.write(
                    .debug,
                    "failed: \(reason)",
                    error: Refusal(reason: reason),
                    metadata: ["reason": .string(reason), "attempts": [1, 2]]
                )
            }
        }

        @Test
        func `Building a value from a dictionary literal`() {
            let element = Log.Value.string("timeout")
            Self.record("Log.Value.init(dictionaryLiteral:)", expected: 1) {
                Benchmark.consume(Log.Value(dictionaryLiteral: ("reason", element)))
            }
        }
    }
#endif

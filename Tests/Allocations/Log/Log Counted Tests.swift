#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Log
    import Testing

    extension Allocations {
        @Test
        func `Building a value from a dictionary literal`() {
            let element = Log.Value.string("timeout")
            Self.record("Log.Value.init(dictionaryLiteral:)", expected: 1) {
                Benchmark.consume(Log.Value(dictionaryLiteral: ("reason", element)))
            }
        }
    }
#endif

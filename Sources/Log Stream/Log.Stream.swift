#if Stream
    import Byte
    public import Clock_Concurrency
    public import Log
    import Lock
    public import Terminal
    import Time

    #if os(Windows)
        import Microsoft_Windows_32_Kernel_Terminal
        import Microsoft_Windows_32_Kernel_Time
    #else
        import ISO_9945_Kernel_Terminal
        import ISO_9945_Kernel_Time
    #endif

    extension Log {

        public struct Stream: Handler {

            public let stream: Terminal.Stream

            public let clock: Clock.Wall

            public let place: Log.Place

            public init(
                _ stream: Terminal.Stream = .stderr,
                clock: Clock.Wall = Log.Stream.system,
                place: Log.Place = .omitted
            ) {
                self.stream = stream
                self.clock = clock
                self.place = place
            }
        }
    }

    extension Log.Stream {

        public static let system = Clock.Wall(read: { Time.Instant.realtime() })

        // SAFETY: a record is taken synchronously on any thread, and every stream handler of the
        // process shares this one lock so that the parts of two long lines never interleave.
        private static let lock = Lock<Void>(())

        public func take(_ record: Log.Record) {
            let text = Log.Line(record, at: clock.now, place: place).text + "\n"
            Self.lock.withLock { _ in
                do {
                    #if os(Windows)
                        try stream.write(text.utf8)
                    #else
                        try stream.write(text.utf8.lazy.map(Byte.init(bitPattern:)))
                    #endif
                } catch {
                }
            }
        }
    }
#endif

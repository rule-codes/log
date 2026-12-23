#if Stream && (os(macOS) || os(Linux))
    import Log
    import Log_Stream
    import Testing

    #if canImport(Darwin)
        import Darwin
    #else
        import Glibc
    #endif

    @Suite
    struct `Log.Stream Tests` {}

    extension `Log.Stream Tests` {

        static var clock: Clock.Wall {
            Clock.Wall(fixed: Time.Instant(secondsSinceUnixEpoch: 0))
        }

        static func lines(_ bytes: [UInt8]) -> [String] {
            bytes.split(separator: UInt8(ascii: "\n")).map { String(decoding: $0, as: UTF8.self) }
        }

        static func message(_ task: Int) -> String {
            String(repeating: String(UnicodeScalar(UInt8(ascii: "a") + UInt8(task))), count: 20_000)
        }
    }

    extension `Log.Stream Tests` {
        @Test
        func `A record is one line on standard error with the instant of the clock`() async throws {
            let result = try await #require(
                processExitsWith: .success,
                observing: [\.standardErrorContent]
            ) {
                Log.Logger(handler: Log.Stream(clock: `Log.Stream Tests`.clock), minimum: .info)
                    .write(.info, "started\nagain")
            }

            #expect(
                `Log.Stream Tests`.lines(result.standardErrorContent)
                    == [#"1970-01-01T00:00:00.000Z info "started\nagain""#]
            )
        }

        @Test
        func `A stream handler can write to standard output`() async throws {
            let result = try await #require(
                processExitsWith: .success,
                observing: [\.standardOutputContent]
            ) {
                Log.Logger(handler: Log.Stream(.stdout, clock: `Log.Stream Tests`.clock), minimum: .info)
                    .write(.notice, "ready")
            }

            #expect(
                String(decoding: result.standardOutputContent, as: UTF8.self)
                    .contains(" notice \"ready\"\n")
            )
        }

        @Test
        func `The system clock is read when none is given`() {
            #expect(Log.Stream().clock.now.seconds > 1_700_000_000)
        }

        @Test
        func `Records from many tasks at once never share a line`() async throws {
            let result = try await #require(
                processExitsWith: .success,
                observing: [\.standardErrorContent]
            ) {
                await withTaskGroup(of: Void.self) { group in
                    for task in 0..<16 {
                        group.addTask {
                            let logger = Log.Logger(
                                handler: Log.Stream(clock: `Log.Stream Tests`.clock),
                                minimum: .info
                            )
                            for _ in 0..<8 {
                                logger.write(.info, `Log.Stream Tests`.message(task))
                            }
                        }
                    }
                }
            }

            let lines = `Log.Stream Tests`.lines(result.standardErrorContent)
            #expect(lines.count == 128)
            for task in 0..<16 {
                let suffix = " info \"\(`Log.Stream Tests`.message(task))\""
                #expect(lines.count { $0.hasSuffix(suffix) } == 8)
            }
        }

        @Test
        func `A closed descriptor does not stop the program`() async {
            await #expect(processExitsWith: .success) {
                close(2)
                Log.Logger(handler: Log.Stream(), minimum: .info).write(.error, "lost")
            }
        }
    }
#endif

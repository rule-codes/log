#if Stream
    import Log
    import Log_Stream
    import Source
    import Testing

    @Suite
    struct `Log.Line Tests` {}

    extension `Log.Line Tests` {

        struct Refusal: Swift.Error, CustomStringConvertible {
            let description: String
        }

        static var instant: Time.Instant {
            Time.Instant(_unchecked: (), secondsSinceUnixEpoch: 1_798_064_340, nanosecondFraction: 45_000_000)
        }

        static func record(
            _ level: Log.Level = .info,
            _ message: String = "started",
            error: (any Swift.Error)? = nil,
            metadata: Log.Metadata = [:]
        ) -> Log.Record {
            Log.Record(
                level: level,
                message: message,
                error: error,
                metadata: metadata,
                location: Source.Location(fileID: "Module/File.swift", line: 3, column: 5)
            )
        }
    }

    extension `Log.Line Tests` {
        @Test(arguments: [
            (Log.Level.trace, "trace"), (.debug, "debug"), (.info, "info"), (.notice, "notice"),
            (.warning, "warning"), (.error, "error"), (.critical, "critical"),
        ])
        func `The line of each level`(level: Log.Level, name: String) {
            let line = Log.Line(`Log.Line Tests`.record(level), at: `Log.Line Tests`.instant).text
            #expect(line == "2026-12-23T22:19:00.045Z \(name) \"started\"")
        }

        @Test
        func `An instant outside the years 0 to 9999 is written as seconds, not as another date`() {
            let instant = Time.Instant(secondsSinceUnixEpoch: 253_402_300_800)
            let line = Log.Line(`Log.Line Tests`.record(), at: instant).text
            #expect(line == "@253402300800 info \"started\"")
        }

        @Test
        func `Metadata by key, then the error, then the place`() {
            let record = `Log.Line Tests`.record(
                .error,
                "failed",
                error: `Log.Line Tests`.Refusal(description: "refused"),
                metadata: [
                    "zone": "eu",
                    "request": ["retry": true, "id": 7, "of": ["a", 1.5]],
                    "a b": [],
                ]
            )

            #expect(
                Log.Line(record, at: `Log.Line Tests`.instant, place: .written).text
                    == #"2026-12-23T22:19:00.045Z error "failed" "a b"=[] "#
                    + #"request={"id": 7, "of": ["a", 1.5], "retry": true} zone="eu" "#
                    + #"error:"refused" at:"Module/File.swift:3:5""#
            )
        }

        @Test
        func `Quotes, line breaks and control characters stay inside one line`() {
            let forged = "a\"b\\c\r\nforged\t\u{0}\u{1B}\u{7F}\u{85}\u{2028}\u{2029}é"
            let record = `Log.Line Tests`.record(
                .info,
                forged,
                error: `Log.Line Tests`.Refusal(description: "x\ny"),
                metadata: ["k\n": "v\n", "n": ["m\n": "w\r"]]
            )
            let line = Log.Line(record, at: `Log.Line Tests`.instant).text

            #expect(
                !line.unicodeScalars.contains {
                    $0.value < 0x20 || (0x7F...0x9F).contains($0.value) || $0.value == 0x2028 || $0.value == 0x2029
                }
            )
            #expect(line.contains(#""a\"b\\c\r\nforged\t\u{0}\u{1B}\u{7F}\u{85}\u{2028}\u{2029}é""#))
            #expect(line.hasSuffix(#""k\n"="v\n" n={"m\n": "w\r"} error:"x\ny""#))
        }
    }
#endif

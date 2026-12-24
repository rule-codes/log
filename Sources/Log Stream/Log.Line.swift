#if Stream
    import Calendar
    import Calendar_Gregorian
    import Cardinal
    import IETF_RFC_3339
    public import Log
    import Source
    public import Time

    extension Log {

        public struct Line: Sendable, Hashable {

            public let text: Swift::String

            public init(_ record: Record, at instant: Time.Instant, place: Place = .omitted) {
                self.text = Self.text(of: record, at: instant, place: place)
            }
        }
    }

    extension Log.Line {

        private static func text(of record: Log.Record, at instant: Time.Instant, place: Log.Place) -> Swift::String {
            var text = stamp(instant)
            text += " "
            text += name(of: record.level)
            text += " "
            quote(record.message, into: &text)
            for (key, value) in record.metadata.sorted(by: { $0.key < $1.key }) {
                text += " "
                write(key: key, into: &text)
                text += "="
                write(value, into: &text)
            }
            if let error = record.error {
                text += " error:"
                quote(error.description, into: &text)
            }
            if place == .written {
                text += " at:"
                quote(record.location.description, into: &text)
            }
            return text
        }

        private static func stamp(_ instant: Time.Instant) -> Swift::String {
            do throws(IETF.RFC.`3339`.DateTime.Error) {
                return try IETF.RFC.`3339`.DateTime(instant, precision: Cardinal(3 as UInt)).description
            } catch {
                return "@" + Swift::String(instant.seconds)
            }
        }

        private static func name(of level: Log.Level) -> Swift::String {
            switch level {
            case .trace: "trace"
            case .debug: "debug"
            case .info: "info"
            case .notice: "notice"
            case .warning: "warning"
            case .error: "error"
            case .critical: "critical"
            }
        }

        private static func write(key: Swift::String, into text: inout Swift::String) {
            let plain =
                !key.isEmpty
                && key.utf8.allSatisfy { byte in
                    switch byte {
                    case UInt8(ascii: "a")...UInt8(ascii: "z"), UInt8(ascii: "A")...UInt8(ascii: "Z"),
                        UInt8(ascii: "0")...UInt8(ascii: "9"), UInt8(ascii: "_"), UInt8(ascii: "-"),
                        UInt8(ascii: "."):
                        true

                    default:
                        false
                    }
                }
            if plain {
                text += key
            } else {
                quote(key, into: &text)
            }
        }

        private static func write(_ value: Log.Value, into text: inout Swift::String) {
            switch value {
            case .string(let string):
                quote(string, into: &text)

            case .integer, .floating, .boolean:
                value.write(to: &text)

            case .array(let values):
                text += "["
                var separator = ""
                for element in values {
                    text += separator
                    write(element, into: &text)
                    separator = ", "
                }
                text += "]"

            case .dictionary(let values):
                text += "{"
                var separator = ""
                for (key, element) in values.sorted(by: { $0.key < $1.key }) {
                    text += separator
                    quote(key, into: &text)
                    text += ": "
                    write(element, into: &text)
                    separator = ", "
                }
                text += "}"
            }
        }

        private static func quote(_ string: Swift::String, into text: inout Swift::String) {
            text += "\""
            for scalar in string.unicodeScalars {
                switch scalar {
                case "\"": text += "\\\""
                case "\\": text += "\\\\"
                case "\n": text += "\\n"
                case "\r": text += "\\r"
                case "\t": text += "\\t"

                default:
                    switch scalar.properties.generalCategory {
                    case .control, .lineSeparator, .paragraphSeparator:
                        text += "\\u{" + Swift::String(scalar.value, radix: 16, uppercase: true) + "}"

                    default:
                        text.unicodeScalars.append(scalar)
                    }
                }
            }
            text += "\""
        }
    }
#endif

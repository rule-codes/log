public import Source

extension Log {

    public struct Record: Sendable, Hashable {

        public let level: Level

        public let message: Swift::String

        public let metadata: Metadata

        public let location: Source.Location

        @inlinable
        public init(
            level: Level,
            message: Swift::String,
            metadata: Metadata = [:],
            location: Source.Location
        ) {
            self.level = level
            self.message = message
            self.metadata = metadata
            self.location = location
        }
    }
}

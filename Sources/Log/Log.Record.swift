public import Source

extension Log {

    public struct Record: Sendable, Hashable {

        public let level: Level

        public let message: Swift::String

        public let error: Failure?

        public let metadata: Metadata

        public let location: Source.Location

        @inlinable
        public init(
            level: Level,
            message: Swift::String,
            error: (any Swift::Error)? = nil,
            metadata: Metadata = [:],
            location: Source.Location
        ) {
            self.level = level
            self.message = message
            self.error = error.map(Failure.init)
            self.metadata = metadata
            self.location = location
        }
    }
}

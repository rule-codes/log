public import Path
public import Source
public import Text

extension Log {

    public struct Logger: Sendable {

        public var handler: any Handler

        public var minimum: Level

        public var metadata: Metadata

        @inlinable
        public init(
            handler: some Handler,
            minimum: Level,
            metadata: Metadata = [:]
        ) {
            self.handler = handler
            self.minimum = minimum
            self.metadata = metadata
        }
    }
}

extension Log.Logger {

    @inlinable
    public func write(
        _ level: Log.Level,
        _ message: @autoclosure () -> Swift::String,
        error: @autoclosure () -> (any Swift::Error)? = nil,
        metadata: @autoclosure () -> Log.Metadata = [:],
        fileID: Swift::String = #fileID,
        filePath: @autoclosure () -> Path = #filePath,
        line: Text.Line.Number = #line,
        column: Text.Line.Column = #column
    ) {
        guard level >= minimum else { return }
        handler.take(
            Log.Record(
                level: level,
                message: message(),
                error: error(),
                metadata: self.metadata.merging(metadata()) { _, call in call },
                location: Source.Location(
                    fileID: fileID,
                    filePath: filePath(),
                    line: line,
                    column: column
                )
            )
        )
    }
}

public import Source
public import Text

extension Log {

    public protocol Handler: Sendable {

        func take(_ record: Record)
    }
}

extension Log.Handler {

    @inlinable
    public func write(
        _ level: Log.Level,
        _ message: Swift::String,
        metadata: Log.Metadata = [:],
        fileID: Swift::String = #fileID,
        // swift-linter:disable:next raw concept
        // REASON: The compiler's #filePath text, carried verbatim into Source.Location, which owns it.
        filePath: Swift::String = #filePath,
        line: Text.Line.Number = #line,
        column: Text.Line.Column = #column
    ) {
        take(
            Log.Record(
                level: level,
                message: message,
                metadata: metadata,
                location: Source.Location(
                    fileID: fileID,
                    filePath: filePath,
                    line: line,
                    column: column
                )
            )
        )
    }
}

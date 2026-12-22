public import Path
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
        filePath: Path = #filePath,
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

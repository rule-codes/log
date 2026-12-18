# log

Use this package when a library writes log records and must not choose where they go. The library writes `Log.Record` values to a `Log.Handler` it is given; its user chooses the handler, which may print the records, keep them, send them on or drop them. A record holds its `Log.Level`, its message, its `Log.Metadata` and the `Source.Location` where it was written. `write` on a handler builds the record at its caller's location and gives it to the handler.

## Laws

- `Log.Level` orders from least to most severe: trace, debug, info, notice, warning, error, critical.
- A handler takes each record it is given, once, in the order it is given. What it does with the record is its own choice; the package filters nothing.
- `write` records the file ID, file path, line and column of its caller.
- `Log.Metadata` maps a key to a `Log.Value`: a string, an array of values or a dictionary of metadata. In a dictionary literal with a repeated key, the last value is kept.

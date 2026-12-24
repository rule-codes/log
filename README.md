# log

Use this package when a library writes log records and must not choose where they go.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/log", branch: "main")`
- `.product(name: "Log", package: "log")`
- `.product(name: "Log Stream", package: "log")`, which needs `traits: ["Stream"]` on the `.package` line

## Products

- `Log` (library)
- `Log Stream` (library)

## Traits

- `Stream`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Log

- `Log` (enum)
- `Log.Broadcast` (struct)
- `Log.Failure` (struct)
- `Log.Handler` (protocol)
- `Log.Level` (enum)
- `Log.Logger` (struct)
- `Log.Metadata` (typealias)
- `Log.Record` (struct)
- `Log.Value` (enum)

### Log_Stream

- `Log.Line` (struct)
- `Log.Place` (enum)
- `Log.Stream` (struct)

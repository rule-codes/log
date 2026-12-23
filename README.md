# log

Use this package when a library writes log records and must not choose where they go.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/log", branch: "main")`
- `.product(name: "Log", package: "log")`

## Products

- `Log` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Log

- `Log` (enum)
- `Log.Failure` (struct)
- `Log.Handler` (protocol)
- `Log.Level` (enum)
- `Log.Logger` (struct)
- `Log.Metadata` (typealias)
- `Log.Record` (struct)
- `Log.Value` (enum)

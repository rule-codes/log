# log

Use this package when a library writes log records and must not choose where they go.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/log", branch: "main")`
- `.product(name: "Log", package: "log")`
- `.product(name: "Log Stream", package: "log")`, which needs `traits: ["Stream"]` on the `.package` line

Module `Log` here has the same name as the one of dmytro-anokhin/url-image, and no alias is known to build both into one app.

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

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

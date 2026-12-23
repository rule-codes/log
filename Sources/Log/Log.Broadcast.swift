extension Log {

    public struct Broadcast: Handler {

        public let handlers: [any Handler]

        public init<each Target: Handler>(_ handler: repeat each Target) {
            var handlers: [any Handler] = []
            repeat handlers.append(each handler)
            self.handlers = handlers
        }
    }
}

extension Log.Broadcast {

    @inlinable
    public func take(_ record: Log.Record) {
        for handler in handlers {
            handler.take(record)
        }
    }
}

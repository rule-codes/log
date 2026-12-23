extension Log {

    public protocol Handler: Sendable {

        func take(_ record: Record)
    }
}

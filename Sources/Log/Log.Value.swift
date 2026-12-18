extension Log {

    public indirect enum Value: Sendable, Hashable {
        case string(Swift::String)
        case array([Value])
        case dictionary(Metadata)
    }
}

extension Log.Value: ExpressibleByStringLiteral {

    @inlinable
    public init(stringLiteral value: Swift::String) {
        self = .string(value)
    }
}

extension Log.Value: ExpressibleByArrayLiteral {

    @inlinable
    public init(arrayLiteral elements: Log.Value...) {
        self = .array(elements)
    }
}

extension Log.Value: ExpressibleByDictionaryLiteral {

    @inlinable
    public init(dictionaryLiteral elements: (Swift::String, Log.Value)...) {
        self = .dictionary(Log.Metadata(elements, uniquingKeysWith: { _, last in last }))
    }
}

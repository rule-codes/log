extension Log {

    public enum Value: Sendable, Hashable {
        case string(Swift::String)
        case integer(Int64)
        case floating(Double)
        case boolean(Bool)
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

extension Log.Value: ExpressibleByIntegerLiteral {

    @inlinable
    public init(integerLiteral value: Int64) {
        self = .integer(value)
    }
}

extension Log.Value: ExpressibleByFloatLiteral {

    @inlinable
    public init(floatLiteral value: Double) {
        self = .floating(value)
    }
}

extension Log.Value: ExpressibleByBooleanLiteral {

    @inlinable
    public init(booleanLiteral value: Bool) {
        self = .boolean(value)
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

extension Log.Value: CustomStringConvertible {

    public var description: Swift::String {
        var text = ""
        write(to: &text)
        return text
    }
}

extension Log.Value: TextOutputStreamable {

    public func write(to target: inout some TextOutputStream) {
        switch self {
        case .string(let value): target.write(value)

        case .integer(let value): target.write(value.description)

        case .floating(let value): target.write(value.description)

        case .boolean(let value): target.write(value.description)

        case .array(let values):
            target.write("[")
            var separator = ""
            for value in values {
                target.write(separator)
                value.write(element: &target)
                separator = ", "
            }
            target.write("]")

        case .dictionary(let values):
            target.write(values.isEmpty ? "[:" : "[")
            var separator = ""
            for (key, value) in values.sorted(by: { $0.key < $1.key }) {
                target.write(separator)
                target.write(key.debugDescription)
                target.write(": ")
                value.write(element: &target)
                separator = ", "
            }
            target.write("]")
        }
    }

    private func write(element target: inout some TextOutputStream) {
        if case .string(let value) = self {
            target.write(value.debugDescription)
        } else {
            write(to: &target)
        }
    }
}

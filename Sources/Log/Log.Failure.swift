extension Log {

    public struct Failure: Sendable {

        public let base: any Swift::Error

        public let description: Swift::String

        public init(_ base: any Swift::Error) {
            self.base = base
            self.description = Swift::String(describing: base)
        }
    }
}

extension Log.Failure: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        type(of: lhs.base) == type(of: rhs.base) && lhs.description == rhs.description
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(type(of: base)))
        hasher.combine(description)
    }
}

extension Log.Failure: CustomStringConvertible {}

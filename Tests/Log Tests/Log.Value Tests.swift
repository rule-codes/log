import Log
import Testing

@Suite
struct `Log.Value Tests` {}

extension `Log.Value Tests` {
    @Test
    func `A dictionary literal with a repeated key keeps the last value`() {
        let value = Log.Value(dictionaryLiteral: ("attempt", "1"), ("attempt", "2"))
        #expect(value == .dictionary(["attempt": .string("2")]))
    }

    @Test
    func `Each literal makes the value of its kind`() {
        let values: [Log.Value] = ["1", 1, 1.0, true, [1], ["one": 1]]
        #expect(
            values == [
                .string("1"), .integer(1), .floating(1), .boolean(true), .array([.integer(1)]),
                .dictionary(["one": .integer(1)]),
            ]
        )
    }

    @Test(
        arguments: [
            ("a \"b\"", "a \"b\""),
            (-42, "-42"),
            (1.0, "1.0"),
            (.floating(.infinity), "inf"),
            (false, "false"),
            ([], "[]"),
            ([:], "[:]"),
            (["1", 1, 0.5, true], "[\"1\", 1, 0.5, true]"),
            (["b": ["c": "d"], "a": [1]], "[\"a\": [1], \"b\": [\"c\": \"d\"]]"),
        ] as [(Log.Value, String)]
    )
    func `A value is written as text in one way`(value: Log.Value, text: String) {
        #expect(value.description == text)
    }
}

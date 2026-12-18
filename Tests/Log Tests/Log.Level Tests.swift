import Log
import Testing

enum `Log.Level Tests` {}

extension `Log.Level Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
    }
}

extension `Log.Level Tests`.Test.Unit {
    @Test
    func `Levels order from least to most severe`() {
        #expect(Log.Level.allCases == [.trace, .debug, .info, .notice, .warning, .error, .critical])
        #expect(Log.Level.allCases.sorted() == Log.Level.allCases)
        #expect(Log.Level.debug < .error)
    }
}

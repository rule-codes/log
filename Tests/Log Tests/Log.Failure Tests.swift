import Log
import Testing

@Suite
struct `Log.Failure Tests` {}

extension `Log.Failure Tests` {

    enum Read: Swift.Error {
        case refused(code: Int)
    }

    enum Write: Swift.Error {
        case refused(code: Int)
    }
}

extension `Log.Failure Tests` {
    @Test
    func `A failure keeps its error and the text of it`() {
        let failure = Log.Failure(`Log.Failure Tests`.Read.refused(code: 5))

        #expect(failure.base is `Log.Failure Tests`.Read)
        #expect(failure.description == "refused(code: 5)")
    }

    @Test
    func `Failures are equal by the type and the text of their errors`() {
        let failure = Log.Failure(`Log.Failure Tests`.Read.refused(code: 5))

        #expect(failure == Log.Failure(`Log.Failure Tests`.Read.refused(code: 5)))
        #expect(failure.hashValue == Log.Failure(`Log.Failure Tests`.Read.refused(code: 5)).hashValue)
        #expect(failure != Log.Failure(`Log.Failure Tests`.Read.refused(code: 6)))
        #expect(failure != Log.Failure(`Log.Failure Tests`.Write.refused(code: 5)))
    }
}

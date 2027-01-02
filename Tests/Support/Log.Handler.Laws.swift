public import Log

extension Log {
    public enum Laws {}
}

extension Log.Laws {
    public static func delivers(
        _ records: [Log.Record],
        to handler: some Log.Handler,
        delivered: () -> [Log.Record]
    ) -> Bool {
        let before = delivered()
        for record in records { handler.take(record) }
        return delivered() == before + records
    }
}

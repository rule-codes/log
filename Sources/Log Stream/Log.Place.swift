#if Stream
    public import Log

    extension Log {

        public enum Place: Sendable, Hashable {
            case omitted
            case written
        }
    }
#endif

#if Lock
    extension ISO.`9945`.Kernel.Lock.Scope {

        public enum Error<E: Swift::Error>: Swift::Error, Sendable {

            case lock(ISO.`9945`.Kernel.Lock.Error)

            case body(E)
        }
    }
#endif

#if Lock
    extension ISO.`9945`.Kernel.Lock.Scope {

        public enum Error<E: Swift::Error>: Swift::Error {

            case lock(ISO.`9945`.Kernel.Lock.Error)

            case body(E)
        }
    }

    extension ISO.`9945`.Kernel.Lock.Scope.Error: Swift.Equatable where E: Swift.Equatable {}
    extension ISO.`9945`.Kernel.Lock.Scope.Error: Swift.Hashable where E: Swift.Hashable {}
#endif

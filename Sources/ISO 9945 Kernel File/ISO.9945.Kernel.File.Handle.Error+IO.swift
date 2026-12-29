#if File
    internal import Either

    extension ISO.`9945`.Kernel.File.Handle.Error {
        public init(
            from error: ISO.`9945`.Kernel.IO.Read.Error,
            operation: ISO.`9945`.Kernel.File.Handle.Operation
        ) {
            switch error {
            case .handle(let handleError):
                switch handleError {
                case .invalid, .limit:
                    self = .invalidHandle
                }

            case .blocking:

                self = .platform(code: Error::Error.Code.EAGAIN, operation: operation)

            case .platform(let platformError):

                self = .platform(code: platformError.code, operation: operation)
            }
        }

        public init(
            from error: ISO.`9945`.Kernel.IO.Write.Error,
            operation: ISO.`9945`.Kernel.File.Handle.Operation
        ) {
            switch error {
            case .handle(let handleError):
                switch handleError {
                case .invalid, .limit:
                    self = .invalidHandle
                }

            case .blocking:

                self = .platform(code: Error::Error.Code.EAGAIN, operation: operation)

            case .platform(let platformError):

                self = .platform(code: platformError.code, operation: operation)
            }
        }
    }

    extension Either
    where Left == ISO.`9945`.Kernel.File.Handle.Error, Right == ISO.`9945`.Kernel.Interrupt {

        internal init(_ error: ISO.`9945`.Kernel.IO.Read.Error) {
            self = error.code.isInterrupted ? .right(.occurred) : .left(Left(from: error, operation: .read))
        }

        internal init(_ error: ISO.`9945`.Kernel.IO.Write.Error) {
            self = error.code.isInterrupted ? .right(.occurred) : .left(Left(from: error, operation: .write))
        }
    }
#endif

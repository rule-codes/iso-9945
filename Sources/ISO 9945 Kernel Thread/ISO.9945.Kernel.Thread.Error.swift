extension ISO.`9945`.Kernel.Thread {

    public enum Error: Swift::Error, Sendable, Equatable, Hashable {

        case create(Error::Error.Code)

        case attributes(Error::Error.Code)

        case stack(Error::Error.Code)

        case scheduling(Error::Error.Code)

        case join(Error::Error.Code)

        case detach(Error::Error.Code)

        case keyCreate(Error::Error.Code)

        case keySet(Error::Error.Code)
    }
}

extension ISO.`9945`.Kernel.Thread.Error: CustomStringConvertible {
    public var description: Swift::String {
        switch self {
        case .create(let code):
            return "Thread creation failed: \(code)"

        case .attributes(let code):
            return "Thread attributes could not be initialized: \(code)"

        case .stack(let code):
            return "Thread stack size was refused: \(code)"

        case .scheduling(let code):
            return "Thread scheduling attributes were refused: \(code)"

        case .join(let code):
            return "Thread join failed: \(code)"

        case .detach(let code):
            return "Thread detach failed: \(code)"

        case .keyCreate(let code):
            return "Thread-local storage key creation failed: \(code)"

        case .keySet(let code):
            return "Thread-local storage slot write failed: \(code)"
        }
    }
}

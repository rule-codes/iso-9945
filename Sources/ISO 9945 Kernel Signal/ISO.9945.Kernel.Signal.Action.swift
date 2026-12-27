internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Signal {

    public enum Action {}
}

extension ISO.`9945`.Kernel.Signal.Action {

    @discardableResult

    @unsafe
    public static func set(
        signal: ISO.`9945`.Kernel.Signal.Number,
        _ configuration: Configuration
    ) throws(ISO.`9945`.Kernel.Signal.Error) -> Configuration {
        var newAction = unsafe sigaction(configuration)
        var oldAction = sigaction()

        guard unsafe sigaction(Int32(signal), &newAction, &oldAction) == 0 else {
            throw .action(Error::Error.Code.captureErrno())
        }

        return unsafe Configuration(oldAction)
    }

    @unsafe
    public static func get(
        signal: ISO.`9945`.Kernel.Signal.Number
    ) throws(ISO.`9945`.Kernel.Signal.Error) -> Configuration {
        var action = sigaction()

        guard unsafe sigaction(Int32(signal), nil, &action) == 0 else {
            throw .action(Error::Error.Code.captureErrno())
        }

        return unsafe Configuration(action)
    }
}

extension sigaction {

    @unsafe
    internal init(_ configuration: ISO.`9945`.Kernel.Signal.Action.Configuration) {
        self.init()

        self.sa_mask = configuration.mask.storage

        self.sa_flags = configuration.flags.rawValue

        #if canImport(Darwin)
            switch unsafe configuration.handler {
            case .default:
                unsafe self.__sigaction_u.__sa_handler = SIG_DFL

            case .ignore:
                unsafe self.__sigaction_u.__sa_handler = SIG_IGN

            case .custom(let handler):
                unsafe self.__sigaction_u.__sa_handler = handler

            case .customInfo(let handler):
                unsafe self.__sigaction_u.__sa_sigaction = handler
            }
        #elseif canImport(Glibc)
            switch unsafe configuration.handler {
            case .default:
                unsafe self.__sigaction_handler.sa_handler = SIG_DFL

            case .ignore:
                unsafe self.__sigaction_handler.sa_handler = SIG_IGN

            case .custom(let handler):
                unsafe self.__sigaction_handler.sa_handler = handler

            case .customInfo(let handler):
                unsafe self.__sigaction_handler.sa_sigaction = handler
            }
        #elseif canImport(Musl)
            switch unsafe configuration.handler {
            case .default:
                unsafe self.__sa_handler.sa_handler = SIG_DFL

            case .ignore:
                unsafe self.__sa_handler.sa_handler = SIG_IGN

            case .custom(let handler):
                unsafe self.__sa_handler.sa_handler = handler

            case .customInfo(let handler):
                unsafe self.__sa_handler.sa_sigaction = handler
            }
        #endif
    }
}

extension ISO.`9945`.Kernel.Signal.Action.Configuration {

    @unsafe
    internal init(_ action: sigaction) {
        let flags = ISO.`9945`.Kernel.Signal.Action.Options(rawValue: action.sa_flags)
        let mask = ISO.`9945`.Kernel.Signal.Set(storage: action.sa_mask)

        let handler: ISO.`9945`.Kernel.Signal.Action.Handler

        #if canImport(Darwin)
            let handlerPtr = unsafe action.__sigaction_u.__sa_handler
            let sigactionPtr = unsafe action.__sigaction_u.__sa_sigaction
        #elseif canImport(Glibc)
            let handlerPtr = unsafe action.__sigaction_handler.sa_handler
            let sigactionPtr = unsafe action.__sigaction_handler.sa_sigaction
        #elseif canImport(Musl)
            let handlerPtr = unsafe action.__sa_handler.sa_handler
            let sigactionPtr = unsafe action.__sa_handler.sa_sigaction
        #endif

        if let handlerPtr, let sigactionPtr = unsafe sigactionPtr {
            if address(of: handlerPtr) == address(of: SIG_IGN) {
                unsafe handler = .ignore
            } else if flags.contains(.sigInfo) {
                unsafe handler = .customInfo(sigactionPtr)
            } else {
                unsafe handler = .custom(handlerPtr)
            }
        } else {
            unsafe handler = .default
        }

        unsafe self.init(__unchecked: (), handler: handler, mask: mask, flags: flags)
    }
}

private func address(of handler: (@convention(c) (Int32) -> Void)?) -> Int {
    unsafe unsafeBitCast(handler, to: Int.self)
}

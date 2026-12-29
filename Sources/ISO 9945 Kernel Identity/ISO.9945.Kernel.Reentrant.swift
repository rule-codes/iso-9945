internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel {

    internal enum Reentrant {}
}

extension ISO.`9945`.Kernel.Reentrant {

    internal static func call<Value>(
        capacity: Int,
        limit: Int = 1 << 20,
        _ body: (UnsafeMutablePointer<CChar>, Int) -> (code: Int32, value: Value?)
    ) throws(Error::Error) -> Value? {
        var capacity = max(capacity, 1)
        while true {
            let answer = Swift::withUnsafeTemporaryAllocation(of: CChar.self, capacity: capacity) {
                buffer -> (code: Int32, value: Value?) in
                unsafe buffer.initialize(repeating: 0)
                guard let base = buffer.baseAddress else { return (ERANGE, nil) }
                return unsafe body(base, buffer.count)
            }
            if answer.code == 0 { return answer.value }
            guard answer.code == ERANGE, capacity < limit else {
                throw Error::Error(code: .posix(answer.code))
            }
            capacity = max(capacity &* 2, 1)
        }
    }
}

extension String {

    internal init(field: UnsafePointer<CChar>?) {
        guard let field = unsafe field else {
            self.init()
            return
        }
        unsafe self.init(cString: field)
    }
}

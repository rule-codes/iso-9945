internal import ISO_9945_C_Library
import Product_Macro

extension ISO.`9945`.Kernel.Socket.Address {

    @Memberwise
    public struct Info: Sendable, Equatable {

        public let family: ISO.`9945`.Kernel.Socket.Address.Family

        public let kind: ISO.`9945`.Kernel.Socket.Kind

        public let `protocol`: Int32

        public let address: ISO.`9945`.Kernel.Socket.Address.Storage

        public let length: ISO.`9945`.Kernel.Socket.Address.Length

        @Default(nil)
        public let canonical: String?
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Info {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        guard
            lhs.family == rhs.family,
            lhs.kind == rhs.kind,
            lhs.protocol == rhs.protocol,
            lhs.length == rhs.length,
            lhs.canonical == rhs.canonical,
            lhs.address.family == rhs.address.family,
            let data = MemoryLayout<sockaddr>.offset(of: \.sa_data),
            data >= 0
        else { return false }
        return unsafe lhs.address.withUnsafeBytes { left, leftCapacity in
            unsafe rhs.address.withUnsafeBytes { right, rightCapacity in
                let count = Int(min(leftCapacity, rightCapacity))
                let length = Int(clamping: lhs.length)
                guard length <= count else { return false }
                return unsafe UnsafeRawBufferPointer(start: left, count: length).dropFirst(data)
                    .elementsEqual(unsafe UnsafeRawBufferPointer(start: right, count: length).dropFirst(data))
            }
        }
    }
}

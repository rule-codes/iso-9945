#if Socket
    @_spi(Syscall) public import ISO_9945

    internal import ISO_9945_C_Library

    extension ISO.`9945`.Kernel.Socket.Interface {

        public struct Index: RawRepresentable, Sendable, Equatable, Hashable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension ISO.`9945`.Kernel.Socket.Interface.Index {

        public static let any = Self(rawValue: 0)

        public static func named(_ name: Swift::String) throws(ISO.`9945`.Kernel.Socket.Error) -> Self {
            let index = name.withCString { unsafe if_nametoindex($0) }
            guard index != 0 else { throw ISO.`9945`.Kernel.Socket.Error.current() }
            return Self(rawValue: index)
        }
    }

    extension UInt32 {

        @inlinable
        public init(_ index: ISO.`9945`.Kernel.Socket.Interface.Index) {
            self = index.rawValue
        }
    }
#endif

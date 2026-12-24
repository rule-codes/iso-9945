#if File
    @_spi(Syscall) import ISO_9945

    extension ISO.`9945`.Kernel.Descriptor {

        public struct Lent: Sendable, Equatable, Hashable {

            internal let number: Int32

            private init(number: Int32) {
                self.number = number
            }

            public init(_ descriptor: borrowing ISO.`9945`.Kernel.Descriptor) {
                self.number = descriptor._rawValue
            }
        }
    }

    extension ISO.`9945`.Kernel.Descriptor.Lent {

        public static let standardInput = Self(number: 0)

        public static let standardOutput = Self(number: 1)
    }
#endif

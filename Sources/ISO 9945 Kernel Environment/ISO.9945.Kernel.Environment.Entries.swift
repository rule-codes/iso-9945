#if Environment
    internal import ISO_9945_C_Library
    internal import ISO_9945_Shims

    extension ISO.`9945`.Kernel.Environment {

        @safe
        public struct Entries: ~Copyable, ~Escapable {
            @usableFromInline
            internal var index: Int

            @_lifetime(immortal)
            internal init() {
                self.index = 0
            }
        }
    }

    extension ISO.`9945`.Kernel.Environment {

        @_lifetime(immortal)
        public static func entries() -> Entries {
            Entries()
        }
    }

    extension ISO.`9945`.Kernel.Environment.Entries {

        @_lifetime(copy self)
        public mutating func next() -> ISO.`9945`.Kernel.Environment.Entry? {
            unsafe next(in: iso9945_environ())
        }

        @_lifetime(copy self)
        internal mutating func next(
            in environment: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?
        ) -> ISO.`9945`.Kernel.Environment.Entry? {
            guard let environment = unsafe environment else {
                return nil
            }

            while let entry = unsafe environment[index] {
                index += 1

                let bytes = unsafe UnsafePointer<UInt8>(UnsafePointer(entry))
                var name = 0
                while unsafe (bytes[name] != 0 && bytes[name] != 0x3D) {
                    name += 1
                }
                guard unsafe bytes[name] != 0 else { continue }

                let start = unsafe (bytes + name).successor()
                var value = 0
                while unsafe (start[value] != 0) {
                    value += 1
                }

                return unsafe _overrideLifetime(
                    ISO.`9945`.Kernel.Environment.Entry(
                        name: Span(_unsafeStart: bytes, count: name),
                        value: Span(_unsafeStart: start, count: value)
                    ),
                    copying: self
                )
            }
            return nil
        }
    }

    extension ISO.`9945`.Kernel.Environment.Entries: Swift.Sendable {}
    extension ISO.`9945`.Kernel.Environment.Entries: Swift.Equatable {}
    extension ISO.`9945`.Kernel.Environment.Entries: Swift.Hashable {}
#endif

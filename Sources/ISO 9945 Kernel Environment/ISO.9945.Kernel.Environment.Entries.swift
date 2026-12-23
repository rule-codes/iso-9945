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

            guard let entry = unsafe iso9945_environ()[index] else {
                return nil
            }
            index += 1

            var separator = -1
            var length = 0
            while unsafe (entry[length] != 0) {
                let byte = unsafe entry[length]
                if separator == -1 && byte == 0x3D {
                    separator = length
                }
                length += 1
            }

            guard separator != -1 else {

                return next()
            }

            let basePtr = unsafe UnsafePointer<UInt8>(UnsafePointer(entry))

            return unsafe _overrideLifetime(
                ISO.`9945`.Kernel.Environment.Entry(base: basePtr, separator: Cardinal(UInt(separator)), length: Cardinal(UInt(length))),
                copying: self
            )
        }
    }
#endif

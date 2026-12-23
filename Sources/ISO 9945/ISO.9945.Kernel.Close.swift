internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel {

    public enum Close: Sendable {}
}

#if !os(Windows)

    extension ISO.`9945`.Kernel.Close {

        public static func close(_ descriptor: consuming ISO.`9945`.Kernel.Descriptor) throws(Error) {
            guard descriptor.isValid else {
                throw .handle(.invalid)
            }
            let raw = descriptor._raw

            descriptor._raw = -1

            let result: Int32
            result = ISO_9945_C_Library::close(raw)
            if result == -1 {
                throw .platform(Error::Error(code: .posix(errno)))
            }
        }
    }

#endif

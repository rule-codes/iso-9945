#if File
    extension ISO.`9945`.Kernel.Pipe {

        public enum Close: Sendable {}
    }

    extension ISO.`9945`.Kernel.Pipe.Close {

        public static func write(
            _ descriptors: consuming ISO.`9945`.Kernel.Pipe.Descriptors
        ) throws(ISO.`9945`.Kernel.Close.Error) -> ISO.`9945`.Kernel.Descriptor {
            try descriptors.map {
                (
                    pair: consuming Pair<ISO.`9945`.Kernel.Descriptor, ISO.`9945`.Kernel.Descriptor>
                ) throws(ISO.`9945`.Kernel.Close.Error) -> ISO.`9945`.Kernel.Descriptor in
                try pair.apply {
                    (
                        read: consuming ISO.`9945`.Kernel.Descriptor,
                        write: consuming ISO.`9945`.Kernel.Descriptor
                    ) throws(ISO.`9945`.Kernel.Close.Error) -> ISO.`9945`.Kernel.Descriptor in
                    try ISO.`9945`.Kernel.Close.close(write)
                    return read
                }
            }.underlying
        }

        public static func read(
            _ descriptors: consuming ISO.`9945`.Kernel.Pipe.Descriptors
        ) throws(ISO.`9945`.Kernel.Close.Error) -> ISO.`9945`.Kernel.Descriptor {
            try descriptors.map {
                (
                    pair: consuming Pair<ISO.`9945`.Kernel.Descriptor, ISO.`9945`.Kernel.Descriptor>
                ) throws(ISO.`9945`.Kernel.Close.Error) -> ISO.`9945`.Kernel.Descriptor in
                try pair.apply {
                    (
                        read: consuming ISO.`9945`.Kernel.Descriptor,
                        write: consuming ISO.`9945`.Kernel.Descriptor
                    ) throws(ISO.`9945`.Kernel.Close.Error) -> ISO.`9945`.Kernel.Descriptor in
                    try ISO.`9945`.Kernel.Close.close(read)
                    return write
                }
            }.underlying
        }
    }
#endif

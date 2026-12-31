#if !os(Windows)

    public import String

    extension ISO.`9945`.Kernel.Directory {

        // swift-linter:disable:next unfrozen public type
        // REASON: rawName is a stored property behind @_spi(Syscall), which a frozen struct may not hold.
        public struct Entry: Sendable {

            @_spi(Syscall)
            public let rawName: [UInt8]

            public let inode: ISO.`9945`.Kernel.Inode?

            public let type: ISO.`9945`.Kernel.File.Stats.Kind?

            @_spi(Syscall)
            public init(
                rawName: consuming [UInt8],
                inode: ISO.`9945`.Kernel.Inode? = nil,
                type: ISO.`9945`.Kernel.File.Stats.Kind? = nil
            ) {
                if rawName.last != 0 { rawName.append(0) }
                self.rawName = rawName
                self.inode = inode
                self.type = type
            }

        }
    }

    extension ISO.`9945`.Kernel.Directory.Entry {

        public var isDotOrDotDot: Bool {
            rawName == [0x2E, 0x00] || rawName == [0x2E, 0x2E, 0x00]
        }

        public func withName<R, E: Swift::Error>(
            _ body: (borrowing Path.Borrowed) throws(E) -> R
        ) throws(E) -> R {
            try unsafe withName(at: rawName, body)
        }

        private func withName<R, E: Swift::Error>(
            at name: UnsafePointer<UInt8>,
            _ body: (borrowing Path.Borrowed) throws(E) -> R
        ) throws(E) -> R {
            try body(unsafe Path.Borrowed(name, count: Cardinal(UInt(rawName.dropLast().count))))
        }
    }

    extension ISO.`9945`.Kernel.Directory.Entry: Swift.Equatable {}
    extension ISO.`9945`.Kernel.Directory.Entry: Swift.Hashable {}
#endif

#if File
    extension ISO.`9945` {

        /// The components of a pathname, in order, without separators.
        public struct Components: Sendable {

            public let path: Path

            @inlinable
            public init(_ path: Path) {
                self.path = path
            }
        }
    }

    extension ISO.`9945`.Components: Swift.BidirectionalCollection {

        @inlinable
        public var startIndex: Int { path._firstNonSeparator(from: 0) }

        @inlinable
        public var endIndex: Int { path.count }

        @inlinable
        public subscript(position: Int) -> ISO.`9945`.Filename {
            let end = path._firstSeparator(from: position) ?? endIndex
            return ISO.`9945`.Filename(unchecked: path.content.extracting(position..<end))
        }

        @inlinable
        public func index(after index: Int) -> Int {
            let end = path._firstSeparator(from: index) ?? endIndex
            return path._firstNonSeparator(from: end)
        }

        @inlinable
        public func index(before index: Int) -> Int {
            let end = path._lastNonSeparator(before: index)
            return path._lastSeparator(before: end).map { $0 + 1 } ?? 0
        }
    }
#endif

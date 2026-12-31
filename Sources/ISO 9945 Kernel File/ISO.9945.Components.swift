#if File
    extension ISO.`9945` {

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
            precondition(position >= 0, "A component stands at the position")
            let end = path._firstSeparator(from: position) ?? endIndex
            precondition(position < end, "A component stands at the position")
            return ISO.`9945`.Filename(
                unchecked: path.content.extracting(first: end).extracting(droppingFirst: position)
            )
        }

        @inlinable
        public func index(after index: Int) -> Int {
            precondition(index >= 0, "A component stands at the position")
            let end = path._firstSeparator(from: index) ?? endIndex
            precondition(index < end, "A component stands at the position")
            return path._firstNonSeparator(from: end)
        }

        @inlinable
        public func index(before index: Int) -> Int {
            precondition(index > 0 && index <= path.count, "The position is past the start of the components")
            return path._componentStart(before: path._lastNonSeparator(before: index))
        }
    }

    extension ISO.`9945`.Components: Swift.Equatable {}
    extension ISO.`9945`.Components: Swift.Hashable {}
#endif

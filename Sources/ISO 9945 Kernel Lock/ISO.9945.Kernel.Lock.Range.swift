#if Lock
    extension ISO.`9945`.Kernel.Lock {

        public enum Range: Sendable, Equatable, Hashable {

            case file

            case bytes(start: ISO.`9945`.Kernel.File.Offset, end: ISO.`9945`.Kernel.File.Offset)

            @inlinable
            public init(
                forMappingAt offset: ISO.`9945`.Kernel.File.Offset,
                length: ISO.`9945`.Kernel.File.Size,
                granularity: Memory.Allocation.Granularity
            ) {

                let (sum, overflow) = offset.underlying.addingReportingOverflow(length.underlying)
                guard !overflow else {
                    self = .bytes(start: offset, end: .max)
                    return
                }
                let rounded = granularity.underlying.align(upReportingOverflow: sum)
                self = .bytes(
                    start: offset,
                    end: rounded.overflow ? .max : ISO.`9945`.Kernel.File.Offset(rounded.partialValue)
                )
            }
        }
    }

    extension ISO.`9945`.Kernel.Lock.Range {

        @inlinable
        public static func bytes(
            start: ISO.`9945`.Kernel.File.Offset,
            length: ISO.`9945`.Kernel.File.Size
        ) -> Self {

            let (sum, overflow) = start.underlying.addingReportingOverflow(length.underlying)
            return .bytes(start: start, end: overflow ? .max : ISO.`9945`.Kernel.File.Offset(sum))
        }
    }
#endif

internal import ISO_9945_C_Library

#if !os(Windows)

    extension Error::Error {

        public static func current(
            operation: Swift::String,
            function: Swift::String = #function,
            fileID: Swift::String = #fileID,
            line: UInt32 = #line
        ) -> Self {
            .capturing(
                .posix(errno),
                operation: operation,
                function: function,
                file: .init(id: fileID),
                line: line
            )
        }
    }

#endif

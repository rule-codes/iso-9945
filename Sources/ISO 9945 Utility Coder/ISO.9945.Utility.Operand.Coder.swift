#if Coder
    internal import Coder
    public import ISO_9945
    public import ISO_9945_Utility
    import Parser
    import Serializer

    extension ISO.`9945`.Utility.Operand {

        public struct Coder: ISO.`9945`.Utility.Coding<
            ISO.`9945`.Utility.Operand,
            ISO.`9945`.Utility.Operand.Coder.Error
        >
        {

            public init() {}
        }
    }

    extension ISO.`9945`.Utility.Operand.Coder {

        public borrowing func parse(
            _ input: inout ArraySlice<Swift::String>
        ) throws(ISO.`9945`.Utility.Operand.Coder.Error) -> ISO.`9945`.Utility.Operand {
            guard let word = input.popFirst() else { throw .absent }
            return .init(word)
        }

        public borrowing func serialize(
            _ output: ISO.`9945`.Utility.Operand,
            into buffer: inout [Swift::String]
        ) throws(ISO.`9945`.Utility.Operand.Coder.Error) {
            buffer.append(output.description)
        }
    }

    extension ISO.`9945`.Utility.Operand.Coder: Swift.Sendable {}
    extension ISO.`9945`.Utility.Operand.Coder: Swift.Equatable {}
    extension ISO.`9945`.Utility.Operand.Coder: Swift.Hashable {}
#endif

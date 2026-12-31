#if Coder
    internal import Coder
    public import ISO_9945
    public import ISO_9945_Utility
    import Parser
    import Serializer

    extension ISO.`9945`.Utility.Name {

        public struct Coder: ISO.`9945`.Utility.Coding<
            ISO.`9945`.Utility.Name,
            ISO.`9945`.Utility.Name.Coder.Error
        >
        {

            public init() {}
        }
    }

    extension ISO.`9945`.Utility.Name.Coder {

        public borrowing func parse(
            _ input: inout ArraySlice<Swift::String>
        ) throws(ISO.`9945`.Utility.Name.Coder.Error) -> ISO.`9945`.Utility.Name {
            guard let word = input.popFirst() else { throw .absent }
            do throws(ISO.`9945`.Utility.Name.Error) {
                return try ISO.`9945`.Utility.Name(word)
            } catch {
                throw .invalid(error)
            }
        }

        public borrowing func serialize(
            _ output: ISO.`9945`.Utility.Name,
            into buffer: inout [Swift::String]
        ) throws(ISO.`9945`.Utility.Name.Coder.Error) {
            do throws(ISO.`9945`.Utility.Name.Error) {
                try ISO.`9945`.Utility.Name.validate(output.description)
            } catch {
                throw .invalid(error)
            }
            buffer.append(output.description)
        }
    }

    extension ISO.`9945`.Utility.Name.Coder: Swift.Sendable {}
    extension ISO.`9945`.Utility.Name.Coder: Swift.Equatable {}
    extension ISO.`9945`.Utility.Name.Coder: Swift.Hashable {}
#endif

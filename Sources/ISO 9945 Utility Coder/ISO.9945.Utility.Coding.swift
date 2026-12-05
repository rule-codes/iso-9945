#if Coder
    public import Coder
    public import ISO_9945
    public import ISO_9945_Utility
    internal import Parser
    internal import Serializer

    extension ISO.`9945`.Utility {

        public typealias Coding<Output: ~Copyable & ~Escapable, Failure: Swift::Error> =
            Coder::Coding
            & Parsing<ArraySlice<Swift::String>, Output, Failure>
            & Serializing<Output, [Swift::String], Failure>
    }
#endif

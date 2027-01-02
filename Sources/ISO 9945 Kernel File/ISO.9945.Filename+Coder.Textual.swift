#if File && Coder
    public import Coder

    extension ISO.`9945`.Filename: Coder::Coder.Textual {

        public init(coded text: Swift::String) throws(Coder::Coder.Refusal) {
            do throws(ISO.`9945`.Filename.Error) {
                try self.init(text)
            } catch {
                throw Coder::Coder.Refusal(expected: "file name", text: text, reason: error)
            }
        }

        public var coded: Swift::String { string }
    }
#endif

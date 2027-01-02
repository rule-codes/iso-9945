#if File && Coder
    import Coder
    import ISO_9945_Kernel_File
    import Testing

    @Suite struct `ISO.9945.Filename+Coder.Textual Tests` {

        @Test func `a file name is coded as its text`() throws {
            #expect(try ISO.`9945`.Filename(coded: "notes.txt").coded == "notes.txt")
        }

        @Test func `a text that is not a file name is refused in exact words`() {
            #expect(throws: Coder::Coder.Refusal(expected: "file name", found: #""a/b" (Component contains path separator)"#)) { try ISO.`9945`.Filename(coded: "a/b") }
        }
    }
#endif

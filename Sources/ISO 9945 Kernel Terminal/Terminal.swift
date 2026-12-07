#if Terminal
    import Error
    public import Terminal

    extension Terminal.Stream.Interactive {

        public func callAsFunction() -> Bool {
            ISO.`9945`.Kernel.TTY.isTTY(fd: Int32(stream))
        }
    }

    extension Terminal.Size {

        public static func query(stream: Terminal.Stream = .stdout) throws(Terminal.Error) -> Self {
            do throws(Error::Error) {
                let kernelSize = try ISO.`9945`.Kernel.TTY.Size.query(fd: Int32(stream))
                return Terminal.Size(rows: kernelSize.rows, columns: kernelSize.columns)
            } catch let error {
                throw Terminal.Error(operation: .querySize, underlying: .kernel(error))
            }
        }
    }

    extension Int32 {

        /// The C value `stream` stands for.
        init(_ stream: Terminal.Stream) {
            self = stream.rawValue
        }
    }
#endif

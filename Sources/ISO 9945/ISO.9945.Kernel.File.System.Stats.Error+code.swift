extension ISO.`9945`.Kernel.File.System.Stats.Error {

    /// The error a platform code stands for.
    public init(code: Error::Error.Code) {
        if let e = Path.Resolution.Error(code: code) {
            self = .path(e)
            return
        }
        if let e = ISO.`9945`.Kernel.Descriptor.Validity.Error(code: code) {
            self = .handle(e)
            return
        }
        self = .platform(Error::Error(code: code))
    }
}

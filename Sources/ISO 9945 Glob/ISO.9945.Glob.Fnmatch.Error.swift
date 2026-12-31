extension ISO.`9945`.Glob.Fnmatch {

    public enum Error: Swift::Error, Equatable {

        case failed(code: Int32)
    }
}

extension ISO.`9945`.Glob.Fnmatch.Error: Swift.Hashable {}

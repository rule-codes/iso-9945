internal import ISO_9945_C_Library

extension ISO.`9945`.Glob.Expand {

    public enum Error: Swift::Error, Equatable {

        case noSpace

        case aborted

        case noMatch

        case unrecognized(code: Int32)
    }
}

extension ISO.`9945`.Glob.Expand.Error {

    init(_ result: Int32) {
        switch result {
        case GLOB_NOSPACE: self = .noSpace
        case GLOB_ABORTED: self = .aborted
        case GLOB_NOMATCH: self = .noMatch
        default: self = .unrecognized(code: result)
        }
    }
}

extension ISO.`9945`.Glob.Expand.Error: Swift.Hashable {}

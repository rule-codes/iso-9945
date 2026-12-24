extension ISO.`9945`.Kernel.Process.Spawn {

    public struct Failure: Swift::Error, Sendable, Equatable, Hashable {

        public let step: ISO.`9945`.Kernel.Process.Spawn.Step

        public let code: Error::Error.Code

        public init(step: ISO.`9945`.Kernel.Process.Spawn.Step, code: Error::Error.Code) {
            self.step = step
            self.code = code
        }
    }
}

extension ISO.`9945`.Kernel.Process.Spawn.Failure: CustomStringConvertible {
    public var description: Swift::String {
        "starting the child failed at \(step): \(code)"
    }
}

extension ISO.`9945`.Kernel.Process.Spawn.Step {
    internal init(_ raw: Int32) {
        let steps = Self.allCases
        self = steps.indices.contains(Int(raw)) ? steps[Int(raw)] : .fork
    }
}

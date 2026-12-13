extension ISO.`9945`.Kernel.Thread {

    public struct Attributes: Sendable, Equatable, Hashable {

        public var stack: Stack?

        public var scheduling: ISO.`9945`.Kernel.Thread.Scheduling?

        public init(
            stack: Stack? = nil,
            scheduling: ISO.`9945`.Kernel.Thread.Scheduling? = nil
        ) {
            self.stack = stack
            self.scheduling = scheduling
        }
    }
}

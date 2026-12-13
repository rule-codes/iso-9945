extension ISO.`9945`.Kernel.Thread {

    public struct Scheduling: Sendable, Equatable, Hashable {

        public var policy: Policy

        public var priority: Int32

        public init(policy: Policy, priority: Int32) {
            self.policy = policy
            self.priority = priority
        }
    }
}

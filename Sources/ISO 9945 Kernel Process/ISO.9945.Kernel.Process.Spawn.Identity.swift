extension ISO.`9945`.Kernel.Process.Spawn {

    public struct Identity: Sendable, Equatable, Hashable {

        public var user: ISO.`9945`.Kernel.User.ID?

        public var group: ISO.`9945`.Kernel.Group.ID?

        public var supplementary: [ISO.`9945`.Kernel.Group.ID]?

        public init(
            user: ISO.`9945`.Kernel.User.ID? = nil,
            group: ISO.`9945`.Kernel.Group.ID? = nil,
            supplementary: [ISO.`9945`.Kernel.Group.ID]? = nil
        ) {
            self.user = user
            self.group = group
            self.supplementary = supplementary
        }
    }
}

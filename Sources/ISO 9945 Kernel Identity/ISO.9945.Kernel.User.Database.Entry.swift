extension ISO.`9945`.Kernel.User.Database {

    public struct Entry: Sendable {

        public let name: String

        public let uid: ISO.`9945`.Kernel.User.ID

        public let gid: ISO.`9945`.Kernel.Group.ID

        public let home: String

        public let shell: String
    }
}

extension ISO.`9945`.Kernel.User.Database.Entry: Swift.Equatable {}
extension ISO.`9945`.Kernel.User.Database.Entry: Swift.Hashable {}

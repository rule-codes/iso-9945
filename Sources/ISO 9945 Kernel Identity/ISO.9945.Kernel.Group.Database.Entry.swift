extension ISO.`9945`.Kernel.Group.Database {

    public struct Entry: Sendable {

        public let name: String

        public let gid: ISO.`9945`.Kernel.Group.ID

        public let members: [String]
    }
}

extension ISO.`9945`.Kernel.Group.Database.Entry: Swift.Equatable {}
extension ISO.`9945`.Kernel.Group.Database.Entry: Swift.Hashable {}

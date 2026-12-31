extension ISO.`9945`.Kernel.File {

    public struct Stats: Sendable, Equatable {

        public let size: ISO.`9945`.Kernel.File.Size

        public let type: Kind

        public let permissions: ISO.`9945`.Kernel.File.Permissions

        public let uid: ISO.`9945`.Kernel.User.ID

        public let gid: ISO.`9945`.Kernel.Group.ID

        public let inode: ISO.`9945`.Kernel.Inode

        public let device: ISO.`9945`.Kernel.Device

        public let linkCount: ISO.`9945`.Kernel.Link.Count

        public let accessTime: Time::Time.Instant

        public let modificationTime: Time::Time.Instant

        public let changeTime: Time::Time.Instant

        @inlinable
        public init(
            size: ISO.`9945`.Kernel.File.Size,
            type: Kind,
            permissions: ISO.`9945`.Kernel.File.Permissions,
            uid: ISO.`9945`.Kernel.User.ID,
            gid: ISO.`9945`.Kernel.Group.ID,
            inode: ISO.`9945`.Kernel.Inode,
            device: ISO.`9945`.Kernel.Device,
            linkCount: ISO.`9945`.Kernel.Link.Count,
            accessTime: Time::Time.Instant,
            modificationTime: Time::Time.Instant,
            changeTime: Time::Time.Instant
        ) {
            self.size = size
            self.type = type
            self.permissions = permissions
            self.uid = uid
            self.gid = gid
            self.inode = inode
            self.device = device
            self.linkCount = linkCount
            self.accessTime = accessTime
            self.modificationTime = modificationTime
            self.changeTime = changeTime
        }
    }
}

extension ISO.`9945`.Kernel.File.Stats: Swift.Hashable {}

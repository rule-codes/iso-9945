internal import ISO_9945_C_Library

extension ISO.`9945`.Kernel.Socket.Address.Unix {

    public enum Error: Swift::Error, Equatable {

        case pathTooLong(length: Int, capacity: Int)
    }

    internal static var pathOffset: Int {
        MemoryLayout<sockaddr_un>.size &- pathCapacity
    }

    public static var pathCapacity: Int {
        withUnsafeBytes(of: sockaddr_un().sun_path) { $0.count }
    }

    public init(path: Path) throws(Error) {
        let length = path.utf8.count
        guard length < Self.pathCapacity else {
            throw .pathTooLong(length: length, capacity: Self.pathCapacity)
        }
        self.init()
        withUnsafeMutableBytes(of: &cValue.sun_path) { room in
            unsafe room.copyBytes(from: path.utf8)
        }
    }

    public var path: Path {
        withUnsafeBytes(of: cValue.sun_path) { bytes in
            Path(unsafe Swift::String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self))
        }
    }
}

extension ISO.`9945`.Kernel.Socket.Address.Unix.Error: Swift.Hashable {}

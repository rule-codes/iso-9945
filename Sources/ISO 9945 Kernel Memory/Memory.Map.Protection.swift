internal import ISO_9945_C_Library
import Memory

extension Memory.Map.Protection {

    public static let read = Self(rawValue: PROT_READ)

    public static let write = Self(rawValue: PROT_WRITE)

    public static let execute = Self(rawValue: PROT_EXEC)

    public static let readWrite = read | write
}

extension Int32 {

    init(_ protection: Memory.Map.Protection) {
        self = protection.rawValue
    }
}

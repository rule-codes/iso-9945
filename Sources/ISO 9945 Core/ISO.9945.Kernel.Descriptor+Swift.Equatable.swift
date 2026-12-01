extension ISO.`9945`.Kernel.Descriptor: Swift::Equatable {
    @inlinable
    public static func == (
        lhs: borrowing ISO.`9945`.Kernel.Descriptor,
        rhs: borrowing ISO.`9945`.Kernel.Descriptor
    ) -> Bool {
        lhs._raw == rhs._raw
    }
}

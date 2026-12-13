extension ISO.`9945`.Kernel.Thread.Attributes {

    public struct Stack: Sendable, Equatable, Hashable {

        public var size: Int

        public init(size: Int) {
            self.size = size
        }
    }
}

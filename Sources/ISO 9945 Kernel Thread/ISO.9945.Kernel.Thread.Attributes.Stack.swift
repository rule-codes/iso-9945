extension ISO.`9945`.Kernel.Thread.Attributes {

    public struct Stack: Sendable, Equatable, Hashable {

        public var size: Cardinal

        public init(size: Cardinal) {
            self.size = size
        }
    }
}

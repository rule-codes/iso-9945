public import Tagged

#if canImport(Darwin)
    internal import Darwin
#elseif canImport(Glibc)
    internal import Glibc
#elseif canImport(Musl)
    internal import Musl
#endif

extension ISO.`9945`.Kernel.Process.Group {

    public typealias ID = Tagged<ISO.`9945`.Kernel.Process.Group, Int32>
}

extension Tagged where Tag == ISO.`9945`.Kernel.Process.Group, Underlying == Int32 {

    public static var current: Self { Self(_unchecked: getpgrp()) }
}

import Error
import ISO_9945_Kernel_Test_Support
import Path
import Tagged
import Testing

enum `ISO.9945.Kernel.Signal Tests` {}

extension `ISO.9945.Kernel.Signal Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `ISO.9945.Kernel.Signal Tests`.Test.Unit {
    #if canImport(Darwin) || canImport(Glibc) || canImport(Musl)

    #endif
}

import ISO_9945_Kernel_Test_Support
import Tagged
import Testing

enum `ISO.9945.Kernel.IO.Blocking Tests` {}

extension `ISO.9945.Kernel.IO.Blocking Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

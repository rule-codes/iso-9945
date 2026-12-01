import Error
import ISO_9945_Kernel_Test_Support
import Path
import Tagged
import Testing

@testable import ISO_9945_Kernel

extension `ISO.9945.Kernel.Thread Tests`.Test.Unit {
    @Test
    func `create function signature exists`() {

        typealias CreateType = (@escaping @Sendable () -> Void) throws ->
            ISO.`9945`.Kernel.Thread.Handle

    }
}

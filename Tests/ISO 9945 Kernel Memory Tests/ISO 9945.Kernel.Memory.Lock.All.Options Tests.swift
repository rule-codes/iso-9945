import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Testing

@testable import ISO_9945_Kernel_Memory

@Suite
struct `ISO 9945.Kernel.Memory.Lock.All.Options Tests` {
    @Test
    func `the options carry the platform's flags`() {
        #expect(Int32(Memory.Lock.All.Options.current) == MCL_CURRENT)
        #expect(Int32(Memory.Lock.All.Options.future) == MCL_FUTURE)
    }
}

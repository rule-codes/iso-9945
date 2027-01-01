import Error
import ISO_9945_Kernel_Test_Support
import Path
import Standard_Library_Extensions_Test_Support
import Tagged
import Testing

enum `ISO 9945.Kernel.Thread.Yield Tests` {}

extension `ISO 9945.Kernel.Thread.Yield Tests` {
    @Suite
    struct `Thread Yield Tests` {

        @Test
        func `yield completes without error`() {

            ISO.`9945`.Kernel.Thread.yield()
        }

        @Test
        func `yield can be called repeatedly`() {

            for _ in 0..<100 {
                ISO.`9945`.Kernel.Thread.yield()
            }
        }

        @Test(.hang)
        func `yield from concurrent tasks`() async {

            let iterations = 100
            let taskCount = 4

            await withTaskGroup(of: Void.self) { group in
                for _ in 0..<taskCount {
                    group.addTask {
                        for _ in 0..<iterations {
                            ISO.`9945`.Kernel.Thread.yield()
                        }
                    }
                }
            }
        }
    }
}

extension `ISO 9945.Kernel.Thread.Yield Tests`.`Thread Yield Tests` {
    @Test(.hang)
    func `yield from multiple OS threads`() throws {
        let threadCount = 4
        let harness = KernelThreadTest.Harness(0)
        for _ in 0..<threadCount {
            let thread = try ISO.`9945`.Kernel.Thread.create {
                for _ in 0..<100 {
                    ISO.`9945`.Kernel.Thread.yield()
                }
                harness.update { $0 += 1 }
            }
            try thread.detach()
        }
        try harness.wait(until: { $0 == threadCount })
    }
}

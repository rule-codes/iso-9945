import ISO_9945_Kernel_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

enum `ISO.9945.Kernel.Resource.Limit Tests` {}

extension `ISO.9945.Kernel.Resource.Limit Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ISO.9945.Kernel.Resource.Limit Tests`.Test.Unit {
    @Test
    func `the descriptor limit reads back with current at most maximum`() throws {
        let limit = try ISO.`9945`.Kernel.Resource.Limit.get(.descriptors)
        #expect(limit.current > 0)
        #expect(limit.current <= limit.maximum)
    }

    #if os(macOS) || os(Linux)
        @Test(.hang)
        func `lowering and restoring the current descriptor limit round-trips`() async {
            await #expect(processExitsWith: .success) {
                let original = try ISO.`9945`.Kernel.Resource.Limit.get(.descriptors)

                var lowered = original
                lowered.current = original.current - 1
                try ISO.`9945`.Kernel.Resource.Limit.set(lowered, for: .descriptors)
                #expect(try ISO.`9945`.Kernel.Resource.Limit.get(.descriptors).current == lowered.current)

                try ISO.`9945`.Kernel.Resource.Limit.set(original, for: .descriptors)
                #expect(try ISO.`9945`.Kernel.Resource.Limit.get(.descriptors) == original)
            }
        }
    #endif
}

extension `ISO.9945.Kernel.Resource.Limit Tests`.Test.`Edge Case` {
    @Test
    func `a current limit above the maximum is invalid`() throws {
        var limit = try ISO.`9945`.Kernel.Resource.Limit.get(.stack)
        guard limit.maximum != ISO.`9945`.Kernel.Resource.Limit.infinity else { return }
        limit.current = limit.maximum + 1
        #expect(throws: ISO.`9945`.Kernel.Resource.Limit.Error.invalid) {
            try ISO.`9945`.Kernel.Resource.Limit.set(limit, for: .stack)
        }
    }

    @Test
    func `every resource reads without error`() throws {
        for resource: ISO.`9945`.Kernel.Resource in [.core, .cpu, .data, .file, .descriptors, .stack, .address] {
            _ = try ISO.`9945`.Kernel.Resource.Limit.get(resource)
        }
    }

    @Test(arguments: [-1, .min, .max] as [Int32])
    func `a number that names no resource is invalid`(_ number: Int32) {
        let resource = ISO.`9945`.Kernel.Resource(rawValue: number)
        #expect(throws: ISO.`9945`.Kernel.Resource.Limit.Error.invalid) {
            try ISO.`9945`.Kernel.Resource.Limit.get(resource)
        }
        #expect(throws: ISO.`9945`.Kernel.Resource.Limit.Error.invalid) {
            try ISO.`9945`.Kernel.Resource.Limit.set(.init(current: 0, maximum: 0), for: resource)
        }
    }
}

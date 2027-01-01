import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing
import Time

enum `ISO 9945.Kernel.Time.Zone Tests` {}

extension `ISO 9945.Kernel.Time.Zone Tests` {
    @Suite
    struct `Kernel Time Zone Tests` {
        @Suite struct Unit {}
    }
}

#if os(macOS) || os(Linux)
    extension `ISO 9945.Kernel.Time.Zone Tests`.`Kernel Time Zone Tests`.Unit {
        @Test(.hang)
        func `POSIX.1-2024 localtime_r in a zone without an offset gives UTC`() async {
            await #expect(processExitsWith: .success) {
                unsafe setenv("TZ", "UTC0", 1)
                let zone = Time.Zone.Rule.local.offset(at: Time::Time.Instant.realtime())
                #expect(zone.isUTC)
            }
        }

        @Test(.hang)
        func `POSIX.1-2024 localtime_r gives the offset east of UTC, the inverse of the TZ sign`() async {
            await #expect(processExitsWith: .success) {
                unsafe setenv("TZ", "XXX-2", 1)
                let zone = Time.Zone.Rule.local.offset(at: Time::Time.Instant.realtime())
                #expect(zone.hours == 2)
                #expect(zone.minutes == 0)
            }
        }

        @Test(.hang)
        func `POSIX.1-2024 localtime_r reads TZ again when it changes`() async {
            await #expect(processExitsWith: .success) {
                unsafe setenv("TZ", "XXX-2", 1)
                let before = Time.Zone.Rule.local.offset(at: Time::Time.Instant.realtime())
                #expect(before.hours == 2)
                unsafe setenv("TZ", "XXX+5:30", 1)
                let after = Time.Zone.Rule.local.offset(at: Time::Time.Instant.realtime())
                #expect(after.hours == -5)
                #expect(after.minutes == 30)
            }
        }

        @Test(.hang)
        func `POSIX.1-2024 localtime_r has no year for the last second, which reads as UTC`() async {
            await #expect(processExitsWith: .success) {
                unsafe setenv("TZ", "XXX-2", 1)
                let zone = Time.Zone.Rule.local.offset(at: Time::Time.Instant(secondsSinceUnixEpoch: .max))
                #expect(zone.isUTC)
            }
        }
    }
#endif

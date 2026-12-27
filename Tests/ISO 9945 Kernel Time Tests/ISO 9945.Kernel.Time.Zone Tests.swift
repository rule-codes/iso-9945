import ISO_9945_C_Library
import ISO_9945_Kernel_Test_Support
import Testing
import Time

enum `ISO 9945.Kernel.Time.Zone Tests` {}

extension `ISO 9945.Kernel.Time.Zone Tests` {
    @Suite(.serialized)
    struct `Kernel Time Zone Tests` {
        @Suite(.serialized) struct Unit {}
    }
}

extension `ISO 9945.Kernel.Time.Zone Tests`.`Kernel Time Zone Tests`.Unit {
    private static func with(zone: Swift.String, _ body: () -> Void) {
        let previous = unsafe getenv("TZ").map { unsafe Swift.String(cString: $0) }
        unsafe setenv("TZ", zone, 1)
        defer {
            if let previous { unsafe setenv("TZ", previous, 1) } else { unsafe unsetenv("TZ") }
        }
        body()
    }

    @Test
    func `POSIX.1-2024 localtime_r in a zone without an offset gives UTC`() {
        Self.with(zone: "UTC0") {
            let zone = Time.Zone.Rule.local.offset(at: Time::Time.Instant.realtime())
            #expect(zone.isUTC)
        }
    }

    @Test
    func `POSIX.1-2024 localtime_r gives the offset east of UTC, the inverse of the TZ sign`() {
        Self.with(zone: "XXX-2") {
            let zone = Time.Zone.Rule.local.offset(at: Time::Time.Instant.realtime())
            #expect(zone.hours == 2)
            #expect(zone.minutes == 0)
        }
    }

    @Test
    func `POSIX.1-2024 localtime_r reads TZ again when it changes`() {
        Self.with(zone: "XXX+5:30") {
            let zone = Time.Zone.Rule.local.offset(at: Time::Time.Instant.realtime())
            #expect(zone.hours == -5)
            #expect(zone.minutes == 30)
        }
    }

    @Test
    func `POSIX.1-2024 localtime_r has no year for the last second, which reads as UTC`() {
        Self.with(zone: "XXX-2") {
            let zone = Time.Zone.Rule.local.offset(at: Time::Time.Instant(secondsSinceUnixEpoch: .max))
            #expect(zone.isUTC)
        }
    }
}

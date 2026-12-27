internal import ISO_9945_C_Library
public import Time

extension Time.Zone.Rule {

    public static let local = Self { instant in
        tzset()
        var seconds = time_t(instant.seconds)
        var broken = unsafe ISO_9945_C_Library::tm()
        guard unsafe localtime_r(&seconds, &broken) != nil else { return .utc }
        return .seconds(Difference(exactly: Int(unsafe broken.tm_gmtoff)))
    }
}

public import Time

extension ISO.`9945`.Kernel {
    @available(*, deprecated, renamed: "Time.Instant")
    public typealias Time = Time::Time.Instant
}

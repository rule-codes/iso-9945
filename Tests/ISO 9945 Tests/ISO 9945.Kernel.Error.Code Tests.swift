import ISO_9945
import Testing

#if canImport(Darwin)
    import Darwin
#elseif canImport(Glibc)
    import Glibc
#elseif canImport(Musl)
    import Musl
#endif

extension Error::Error.Code.Test.Unit {
    @Test
    func `ENOBUFS equals the C library's ENOBUFS`() {
        #expect(Error::Error.Code.ENOBUFS.posix == ENOBUFS)
    }
}

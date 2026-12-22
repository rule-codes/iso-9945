import ISO_9945
import ISO_9945_C_Library
import Testing

extension Error::Error.Code.Test.Unit {
    @Test
    func `ENOBUFS equals the C library's ENOBUFS`() {
        #expect(Error::Error.Code.ENOBUFS.posix == ENOBUFS)
    }
}

import NIST_FIPS_180_4
import Testing

@Suite
struct `NIST FIPS 180-4 Tests` {
    @Test
    func `the old path names the same type as the new one`() {
        #expect(NIST.FIPS.`180-4`.SHA256.self == NIST.FIPS.`180`.SHA256.self)
    }
}

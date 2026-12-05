public import Byte
public import Standard_Library_Extensions_Span

extension NIST.FIPS.`180`.`4`.SHA384 {
    /// A SHA-384 digest of bytes fed a piece at a time, each piece read where it lies: feeding the pieces of a
    /// message gives the digest of the whole message, as `SHA384.digest(_:)` does.
    public struct Hasher: Sendable {
        var base = NIST.FIPS.`180`.`4`.SHA512.Hasher(
            initial: (
                0xcbbb_9d5d_c105_9ed8, 0x629a_292a_367c_d507, 0x9159_015a_3070_dd17, 0x152f_ecd8_f70e_5939,
                0x6733_2667_ffc0_0b31, 0x8eb4_4a87_6858_1511, 0xdb0c_2e0d_64f9_8fa7, 0x47b5_481d_befa_4fa4
            ),
            outputWords: 6
        )

        public init() {}
    }
}

extension NIST.FIPS.`180`.`4`.SHA384.Hasher {

    /// Feeds the next bytes of the message.
    public mutating func update(_ bytes: borrowing Span.Raw) {
        base.update(bytes)
    }

    /// Feeds the next bytes of the message.
    public mutating func update(_ bytes: [Byte]) {
        base.update(bytes)
    }

    /// The digest of every byte fed so far. Feeding more afterwards continues the same message.
    public func finalize() -> NIST.FIPS.`180`.`4`.Digest {
        base.finalize()
    }
}

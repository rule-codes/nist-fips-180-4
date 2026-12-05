public import Byte
public import Standard_Library_Extensions_Span

extension NIST.FIPS.`180`.`4`.SHA512 {
    /// A SHA-512 digest of bytes fed a piece at a time, each piece read where it lies: feeding the pieces of a
    /// message gives the digest of the whole message, as `SHA512.digest(_:)` does. SHA-384 runs on it with its own
    /// initial values and a shorter output.
    public struct Hasher: Sendable {
        var h0: UInt64
        var h1: UInt64
        var h2: UInt64
        var h3: UInt64
        var h4: UInt64
        var h5: UInt64
        var h6: UInt64
        var h7: UInt64
        /// The 64-bit words of the digest.
        let outputWords: Int
        /// The bytes fed since the last whole block, in its first `pending`.
        var buffer = InlineArray<128, UInt8>(repeating: 0)
        var pending = 0
        var totalBytes: UInt64 = 0

        public init() {
            self.init(
                initial: (
                    0x6a09_e667_f3bc_c908, 0xbb67_ae85_84ca_a73b, 0x3c6e_f372_fe94_f82b, 0xa54f_f53a_5f1d_36f1,
                    0x510e_527f_ade6_82d1, 0x9b05_688c_2b3e_6c1f, 0x1f83_d9ab_fb41_bd6b, 0x5be0_cd19_137e_2179
                ),
                outputWords: 8
            )
        }

        init(
            initial: (UInt64, UInt64, UInt64, UInt64, UInt64, UInt64, UInt64, UInt64),
            outputWords: Int
        ) {
            (h0, h1, h2, h3, h4, h5, h6, h7) = initial
            self.outputWords = outputWords
        }
    }
}

extension NIST.FIPS.`180`.`4`.SHA512.Hasher {
    static let k: InlineArray<80, UInt64> = [
        0x428a_2f98_d728_ae22, 0x7137_4491_23ef_65cd, 0xb5c0_fbcf_ec4d_3b2f, 0xe9b5_dba5_8189_dbbc,
        0x3956_c25b_f348_b538, 0x59f1_11f1_b605_d019, 0x923f_82a4_af19_4f9b, 0xab1c_5ed5_da6d_8118,
        0xd807_aa98_a303_0242, 0x1283_5b01_4570_6fbe, 0x2431_85be_4ee4_b28c, 0x550c_7dc3_d5ff_b4e2,
        0x72be_5d74_f27b_896f, 0x80de_b1fe_3b16_96b1, 0x9bdc_06a7_25c7_1235, 0xc19b_f174_cf69_2694,
        0xe49b_69c1_9ef1_4ad2, 0xefbe_4786_384f_25e3, 0x0fc1_9dc6_8b8c_d5b5, 0x240c_a1cc_77ac_9c65,
        0x2de9_2c6f_592b_0275, 0x4a74_84aa_6ea6_e483, 0x5cb0_a9dc_bd41_fbd4, 0x76f9_88da_8311_53b5,
        0x983e_5152_ee66_dfab, 0xa831_c66d_2db4_3210, 0xb003_27c8_98fb_213f, 0xbf59_7fc7_beef_0ee4,
        0xc6e0_0bf3_3da8_8fc2, 0xd5a7_9147_930a_a725, 0x06ca_6351_e003_826f, 0x1429_2967_0a0e_6e70,
        0x27b7_0a85_46d2_2ffc, 0x2e1b_2138_5c26_c926, 0x4d2c_6dfc_5ac4_2aed, 0x5338_0d13_9d95_b3df,
        0x650a_7354_8baf_63de, 0x766a_0abb_3c77_b2a8, 0x81c2_c92e_47ed_aee6, 0x9272_2c85_1482_353b,
        0xa2bf_e8a1_4cf1_0364, 0xa81a_664b_bc42_3001, 0xc24b_8b70_d0f8_9791, 0xc76c_51a3_0654_be30,
        0xd192_e819_d6ef_5218, 0xd699_0624_5565_a910, 0xf40e_3585_5771_202a, 0x106a_a070_32bb_d1b8,
        0x19a4_c116_b8d2_d0c8, 0x1e37_6c08_5141_ab53, 0x2748_774c_df8e_eb99, 0x34b0_bcb5_e19b_48a8,
        0x391c_0cb3_c5c9_5a63, 0x4ed8_aa4a_e341_8acb, 0x5b9c_ca4f_7763_e373, 0x682e_6ff3_d6b2_b8a3,
        0x748f_82ee_5def_b2fc, 0x78a5_636f_4317_2f60, 0x84c8_7814_a1f0_ab72, 0x8cc7_0208_1a64_39ec,
        0x90be_fffa_2363_1e28, 0xa450_6ceb_de82_bde9, 0xbef9_a3f7_b2c6_7915, 0xc671_78f2_e372_532b,
        0xca27_3ece_ea26_619c, 0xd186_b8c7_21c0_c207, 0xeada_7dd6_cde0_eb1e, 0xf57d_4f7f_ee6e_d178,
        0x06f0_67aa_7217_6fba, 0x0a63_7dc5_a2c8_98a6, 0x113f_9804_bef9_0dae, 0x1b71_0b35_131c_471b,
        0x28db_77f5_2304_7d84, 0x32ca_ab7b_40c7_2493, 0x3c9e_be0a_15c9_bebc, 0x431d_67c4_9c10_0d4c,
        0x4cc5_d4be_cb3e_42b6, 0x597f_299c_fc65_7e2a, 0x5fcb_6fab_3ad6_faec, 0x6c44_198c_4a47_5817,
    ]

    /// Feeds the next bytes of the message.
    public mutating func update(_ bytes: borrowing Span.Raw) {
        let count = bytes.byteCount
        totalBytes &+= UInt64(count)
        var offset = 0
        if pending > 0 {
            while pending < 128, offset < count {
                buffer[pending] = unsafe bytes.unsafeLoad(fromByteOffset: offset, as: UInt8.self)
                pending &+= 1
                offset &+= 1
            }
            guard pending == 128 else { return }
            compressBuffer()
        }
        let whole = (count &- offset) / 128
        compress(bytes, from: offset, blocks: whole)
        offset &+= whole &* 128
        while offset < count {
            buffer[pending] = unsafe bytes.unsafeLoad(fromByteOffset: offset, as: UInt8.self)
            pending &+= 1
            offset &+= 1
        }
    }

    /// Feeds the next bytes of the message.
    public mutating func update(_ bytes: [Byte]) {
        unsafe update(bytes.span.bytes)
    }

    private mutating func compressBuffer() {
        let block = buffer
        compress(block.span.bytes, from: 0, blocks: 1)
        pending = 0
    }

    /// Takes in whole blocks, each read where it lies. `bytes` holds at least `blocks` of them past `offset`.
    private mutating func compress(_ bytes: borrowing Span.Raw, from offset: Int, blocks: Int) {
        guard blocks > 0 else { return }
        let k = Self.k
        var w = InlineArray<16, UInt64>(repeating: 0)
        var start = offset
        let end = offset &+ blocks &* 128
        while start < end {
            var a = h0
            var b = h1
            var c = h2
            var d = h3
            var e = h4
            var f = h5
            var g = h6
            var h = h7

            var round = 0
            while round < 80 {
                let slot = round & 15
                let word: UInt64
                if round < 16 {
                    word = unsafe bytes.unsafeLoadUnaligned(fromByteOffset: start &+ round &* 8, as: UInt64.self).bigEndian
                } else {
                    let w15 = w[(round &+ 1) & 15]
                    let s0 = ((w15 >> 1) | (w15 << 63)) ^ ((w15 >> 8) | (w15 << 56)) ^ (w15 >> 7)
                    let w2 = w[(round &+ 14) & 15]
                    let s1 = ((w2 >> 19) | (w2 << 45)) ^ ((w2 >> 61) | (w2 << 3)) ^ (w2 >> 6)
                    word = w[slot] &+ s0 &+ w[(round &+ 9) & 15] &+ s1
                }
                w[slot] = word

                let s1 = ((e >> 14) | (e << 50)) ^ ((e >> 18) | (e << 46)) ^ ((e >> 41) | (e << 23))
                let ch = (e & f) ^ ((~e) & g)
                let temp1 = h &+ s1 &+ ch &+ k[round] &+ word
                let s0 = ((a >> 28) | (a << 36)) ^ ((a >> 34) | (a << 30)) ^ ((a >> 39) | (a << 25))
                let maj = (a & b) ^ (a & c) ^ (b & c)
                let temp2 = s0 &+ maj

                h = g
                g = f
                f = e
                e = d &+ temp1
                d = c
                c = b
                b = a
                a = temp1 &+ temp2
                round &+= 1
            }

            h0 &+= a
            h1 &+= b
            h2 &+= c
            h3 &+= d
            h4 &+= e
            h5 &+= f
            h6 &+= g
            h7 &+= h
            start &+= 128
        }
    }

    /// The digest of every byte fed so far. Feeding more afterwards continues the same message.
    public func finalize() -> NIST.FIPS.`180`.`4`.Digest {
        var copy = self
        let bitLengthHigh = copy.totalBytes >> 61
        let bitLengthLow = copy.totalBytes &<< 3
        copy.buffer[copy.pending] = 0x80
        copy.pending &+= 1
        if copy.pending > 112 {
            while copy.pending < 128 {
                copy.buffer[copy.pending] = 0
                copy.pending &+= 1
            }
            copy.compressBuffer()
        }
        while copy.pending < 112 {
            copy.buffer[copy.pending] = 0
            copy.pending &+= 1
        }
        var shift = 56
        while shift >= 0 {
            copy.buffer[copy.pending] = UInt8(truncatingIfNeeded: bitLengthHigh >> shift)
            copy.pending &+= 1
            shift -= 8
        }
        shift = 56
        while shift >= 0 {
            copy.buffer[copy.pending] = UInt8(truncatingIfNeeded: bitLengthLow >> shift)
            copy.pending &+= 1
            shift -= 8
        }
        copy.compressBuffer()
        var result = InlineArray<64, Byte>(repeating: Byte(bitPattern: 0))
        result.store(copy.h0, at: 0)
        result.store(copy.h1, at: 8)
        result.store(copy.h2, at: 16)
        result.store(copy.h3, at: 24)
        result.store(copy.h4, at: 32)
        result.store(copy.h5, at: 40)
        if copy.outputWords == 8 {
            result.store(copy.h6, at: 48)
            result.store(copy.h7, at: 56)
        }
        return NIST.FIPS.`180`.`4`.Digest(storage: result, count: copy.outputWords &* 8)
    }
}

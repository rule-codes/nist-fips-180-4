public import Byte
public import Standard_Library_Extensions_Span

extension NIST.FIPS.`180`.`4`.SHA1 {
    /// A SHA-1 digest of bytes fed a piece at a time, each piece read where it lies: feeding the pieces of a
    /// message gives the digest of the whole message, as `SHA1.digest(_:)` does.
    public struct Hasher: Sendable {
        var h0: UInt32 = 0x6745_2301
        var h1: UInt32 = 0xefcd_ab89
        var h2: UInt32 = 0x98ba_dcfe
        var h3: UInt32 = 0x1032_5476
        var h4: UInt32 = 0xc3d2_e1f0
        /// The bytes fed since the last whole block, in its first `pending`.
        var buffer = InlineArray<64, UInt8>(repeating: 0)
        var pending = 0
        var totalBytes: UInt64 = 0

        public init() {}
    }
}

extension NIST.FIPS.`180`.`4`.SHA1.Hasher {

    /// Feeds the next bytes of the message.
    public mutating func update(_ bytes: borrowing Span.Raw) {
        let count = bytes.byteCount
        totalBytes &+= UInt64(count)
        var offset = 0
        if pending > 0 {
            while pending < 64, offset < count {
                buffer[pending] = unsafe bytes.unsafeLoad(fromByteOffset: offset, as: UInt8.self)
                pending &+= 1
                offset &+= 1
            }
            guard pending == 64 else { return }
            compressBuffer()
        }
        let whole = (count &- offset) / 64
        compress(bytes, from: offset, blocks: whole)
        offset &+= whole &* 64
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
        var w = InlineArray<16, UInt32>(repeating: 0)
        var start = offset
        let end = offset &+ blocks &* 64
        while start < end {
            var a = h0
            var b = h1
            var c = h2
            var d = h3
            var e = h4

            var round = 0
            while round < 80 {
                let slot = round & 15
                let word: UInt32
                if round < 16 {
                    word = unsafe bytes.unsafeLoadUnaligned(fromByteOffset: start &+ round &* 4, as: UInt32.self).bigEndian
                } else {
                    let x = w[(round &+ 13) & 15] ^ w[(round &+ 8) & 15] ^ w[(round &+ 2) & 15] ^ w[slot]
                    word = (x << 1) | (x >> 31)
                }
                w[slot] = word

                let f: UInt32
                let k: UInt32
                if round < 20 {
                    f = (b & c) | ((~b) & d)
                    k = 0x5a82_7999
                } else if round < 40 {
                    f = b ^ c ^ d
                    k = 0x6ed9_eba1
                } else if round < 60 {
                    f = (b & c) | (b & d) | (c & d)
                    k = 0x8f1b_bcdc
                } else {
                    f = b ^ c ^ d
                    k = 0xca62_c1d6
                }
                let temp = ((a << 5) | (a >> 27)) &+ f &+ e &+ k &+ word
                e = d
                d = c
                c = (b << 30) | (b >> 2)
                b = a
                a = temp
                round &+= 1
            }

            h0 &+= a
            h1 &+= b
            h2 &+= c
            h3 &+= d
            h4 &+= e
            start &+= 64
        }
    }

    /// The digest of every byte fed so far. Feeding more afterwards continues the same message.
    public func finalize() -> NIST.FIPS.`180`.`4`.Digest {
        var copy = self
        let bitLength = copy.totalBytes &* 8
        copy.buffer[copy.pending] = 0x80
        copy.pending &+= 1
        if copy.pending > 56 {
            while copy.pending < 64 {
                copy.buffer[copy.pending] = 0
                copy.pending &+= 1
            }
            copy.compressBuffer()
        }
        while copy.pending < 56 {
            copy.buffer[copy.pending] = 0
            copy.pending &+= 1
        }
        var shift = 56
        while shift >= 0 {
            copy.buffer[copy.pending] = UInt8(truncatingIfNeeded: bitLength >> shift)
            copy.pending &+= 1
            shift -= 8
        }
        copy.compressBuffer()
        var result = InlineArray<64, Byte>(repeating: Byte(bitPattern: 0))
        result.store(copy.h0, at: 0)
        result.store(copy.h1, at: 4)
        result.store(copy.h2, at: 8)
        result.store(copy.h3, at: 12)
        result.store(copy.h4, at: 16)
        return NIST.FIPS.`180`.`4`.Digest(storage: result, count: 20)
    }
}

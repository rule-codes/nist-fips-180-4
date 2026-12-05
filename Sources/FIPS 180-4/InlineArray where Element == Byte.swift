internal import Byte

extension InlineArray where Element == Byte {
    /// Writes `word` big-endian at `offset`.
    mutating func store(_ word: UInt32, at offset: Int) {
        self[offset] = Byte(bitPattern: UInt8(truncatingIfNeeded: word >> 24))
        self[offset &+ 1] = Byte(bitPattern: UInt8(truncatingIfNeeded: word >> 16))
        self[offset &+ 2] = Byte(bitPattern: UInt8(truncatingIfNeeded: word >> 8))
        self[offset &+ 3] = Byte(bitPattern: UInt8(truncatingIfNeeded: word))
    }

    /// Writes `word` big-endian at `offset`.
    mutating func store(_ word: UInt64, at offset: Int) {
        store(UInt32(truncatingIfNeeded: word >> 32), at: offset)
        store(UInt32(truncatingIfNeeded: word), at: offset &+ 4)
    }
}

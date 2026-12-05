public import Byte

extension NIST.FIPS.`180`.`4` {

    /// The bytes a FIPS 180-4 hash function produces, held in the value itself: at most 64, the length of SHA-512.
    public struct Digest: Sendable {
        package var storage: InlineArray<64, Byte>

        /// The number of bytes: 20, 28, 32, 48 or 64 for a digest a hash function produced.
        public let count: Int

        package init(storage: InlineArray<64, Byte>, count: Int) {
            self.storage = storage
            self.count = count
        }

        /// A digest of `bytes`, at most 64 of them.
        public init(bytes: [Byte]) {
            precondition(bytes.count <= 64, "a FIPS 180-4 digest holds at most 64 bytes")
            var storage = InlineArray<64, Byte>(repeating: Byte(bitPattern: 0))
            for index in bytes.indices {
                storage[index] = bytes[index]
            }
            self.init(storage: storage, count: bytes.count)
        }
    }
}

extension NIST.FIPS.`180`.`4`.Digest {

    /// The bytes, read where they lie.
    public var span: Span<Byte> {
        @_lifetime(borrow self)
        borrowing get {
            storage.span.extracting(0..<count)
        }
    }

    /// The bytes as a new array.
    public var bytes: [Byte] {
        var result: [Byte] = []
        result.reserveCapacity(count)
        let bytes = span
        for index in bytes.indices {
            result.append(bytes[index])
        }
        return result
    }
}

extension NIST.FIPS.`180`.`4`.Digest: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        guard lhs.count == rhs.count else { return false }
        let left = lhs.span
        let right = rhs.span
        for index in left.indices where left[index] != right[index] {
            return false
        }
        return true
    }
}

extension NIST.FIPS.`180`.`4`.Digest: Hashable {
    public func hash(into hasher: inout Swift.Hasher) {
        hasher.combine(count)
        let bytes = span
        for index in bytes.indices {
            hasher.combine(bytes[index].bitPattern)
        }
    }
}

extension NIST.FIPS.`180`.`4`.Digest {

    /// The byte counts FIPS 180-4's hash functions produce: SHA-1, SHA-224, SHA-256, SHA-384 and SHA-512. SHA-512/224
    /// and SHA-512/256 share 28 and 32.
    public static let lengths: Swift::Set<Int> = [20, 28, 32, 48, 64]

    /// Whether a FIPS 180-4 hash function produces digests of `count` bytes.
    static func isLength(_ count: Int) -> Bool {
        switch count {
        case 20, 28, 32, 48, 64: true
        default: false
        }
    }

    /// The digest in lowercase hexadecimal, two digits a byte.
    public var hex: String {
        String(unsafeUninitializedCapacity: count &* 2) { buffer in
            let bytes = span
            for index in bytes.indices {
                let byte = bytes[index].bitPattern
                unsafe buffer[index &* 2] = Self.digit(byte >> 4)
                unsafe buffer[index &* 2 &+ 1] = Self.digit(byte & 0x0f)
            }
            return count &* 2
        }
    }

    /// The digest lowercase `hex` spells, or `nil` when it isn't lowercase hex of a length FIPS 180-4 produces.
    public init?(hex: String) {
        let utf8 = hex.utf8
        guard utf8.count % 2 == 0, Self.isLength(utf8.count / 2) else { return nil }
        var storage = InlineArray<64, Byte>(repeating: Byte(bitPattern: 0))
        var index = 0
        var high: UInt8?
        for unit in utf8 {
            guard let value = Self.value(unit) else { return nil }
            if let first = high {
                storage[index] = Byte(bitPattern: first << 4 | value)
                index &+= 1
                high = nil
            } else {
                high = value
            }
        }
        self.init(storage: storage, count: index)
    }

    private static func digit(_ value: UInt8) -> UInt8 {
        value < 10 ? 0x30 &+ value : 0x61 &+ (value &- 10)
    }

    private static func value(_ unit: UInt8) -> UInt8? {
        switch unit {
        case 0x30...0x39: unit &- 0x30
        case 0x61...0x66: unit &- 0x61 &+ 10
        default: nil
        }
    }
}

extension NIST.FIPS.`180`.`4`.Digest: Codable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        guard let digest = Self(hex: text) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "not a FIPS 180-4 digest: \(text)")
        }
        self = digest
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(hex)
    }
}

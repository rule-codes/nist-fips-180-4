#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import FIPS_180_4_Digest
    import Foundation
    import Testing

    extension Allocations {
        @Test
        func `NIST.FIPS.180.4.Digest.init(bytes:)`() {
            let bytes = [Byte](repeating: Byte(bitPattern: 0x61), count: 32)
            Self.record("NIST.FIPS.`180`.`4`.Digest.init(bytes:)", expected: 0) {
                Benchmark.consume(NIST.FIPS.`180`.`4`.Digest(bytes: bytes))
            }
        }

        @Test
        func `NIST.FIPS.180.4.Digest.bytes`() {
            let digest = NIST.FIPS.`180`.`4`.Digest(bytes: [Byte](repeating: Byte(bitPattern: 0x61), count: 32))
            Self.record("NIST.FIPS.`180`.`4`.Digest.bytes", expected: 1) {
                Benchmark.consume(digest.bytes)
            }
        }

        @Test
        func `NIST.FIPS.180.4.Digest.span`() {
            let digest = NIST.FIPS.`180`.`4`.Digest(bytes: [Byte](repeating: Byte(bitPattern: 0x61), count: 32))
            Self.record("NIST.FIPS.`180`.`4`.Digest.span", expected: 0) {
                Benchmark.consume(digest.span.count)
            }
        }

        @Test
        func `NIST.FIPS.180.4.Digest.hex`() {
            let digest = NIST.FIPS.`180`.`4`.Digest(bytes: [Byte](repeating: Byte(bitPattern: 0x61), count: 32))
            Self.record("NIST.FIPS.`180`.`4`.Digest.hex", expected: 1) {
                Benchmark.consume(digest.hex)
            }
        }

        @Test
        func `NIST.FIPS.180.4.Digest equality`() {
            let left = NIST.FIPS.`180`.`4`.Digest(bytes: [Byte](repeating: Byte(bitPattern: 0x61), count: 32))
            let right = NIST.FIPS.`180`.`4`.Digest(bytes: [Byte](repeating: Byte(bitPattern: 0x61), count: 32))
            Self.record("NIST.FIPS.`180`.`4`.Digest.==(_:_:)", expected: 0) {
                Benchmark.consume(left == right)
            }
        }

        @Test
        func `NIST.FIPS.180.4.Digest.hash(into:)`() {
            let digest = NIST.FIPS.`180`.`4`.Digest(bytes: [Byte](repeating: Byte(bitPattern: 0x61), count: 32))
            Self.record("NIST.FIPS.`180`.`4`.Digest.hash(into:)", expected: 0) {
                var hasher = Swift.Hasher()
                digest.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test
        func `NIST.FIPS.180.4.Digest.encode(to:)`() {
            let digest = NIST.FIPS.`180`.`4`.Digest(bytes: [Byte](repeating: Byte(bitPattern: 0x61), count: 32))
            let encoder = JSONEncoder()
            Self.record("NIST.FIPS.`180`.`4`.Digest.encode(to:)", expected: 6) {
                Benchmark.consume(try? encoder.encode(digest))
            }
        }

        @Test
        func `NIST.FIPS.180.4.Digest.init(from:)`() {
            let digest = NIST.FIPS.`180`.`4`.Digest(bytes: [Byte](repeating: Byte(bitPattern: 0x61), count: 32))
            let data = (try? JSONEncoder().encode(digest)) ?? Data()
            let decoder = JSONDecoder()
            Self.record("NIST.FIPS.`180`.`4`.Digest.init(from:)", expected: 6) {
                Benchmark.consume(try? decoder.decode(NIST.FIPS.`180`.`4`.Digest.self, from: data))
            }
        }
    }
#endif

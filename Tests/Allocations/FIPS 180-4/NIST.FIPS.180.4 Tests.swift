#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import FIPS_180_4
    import Testing

    extension Allocations {
        @Test
        func `NIST.FIPS.180.4.SHA1.digest(_:)`() {
            let message = [Byte](repeating: Byte(bitPattern: 0x61), count: 100)
            Self.record("NIST.FIPS.`180`.`4`.SHA1.digest(_:)", expected: 0) {
                Benchmark.consume(NIST.FIPS.`180`.`4`.SHA1.digest(message))
            }
        }

        @Test
        func `NIST.FIPS.180.4.SHA1.Hasher.update(_:)`() {
            let message = [Byte](repeating: Byte(bitPattern: 0x61), count: 100)
            var hasher = NIST.FIPS.`180`.`4`.SHA1.Hasher()
            Self.record("NIST.FIPS.`180`.`4`.SHA1.Hasher.update(_:)", expected: 0) {
                hasher.update(message)
            }
            Benchmark.consume(hasher.finalize())
        }

        @Test
        func `NIST.FIPS.180.4.SHA256.digest(_:)`() {
            let message = [Byte](repeating: Byte(bitPattern: 0x61), count: 100)
            Self.record("NIST.FIPS.`180`.`4`.SHA256.digest(_:)", expected: 0) {
                Benchmark.consume(NIST.FIPS.`180`.`4`.SHA256.digest(message))
            }
        }

        @Test
        func `NIST.FIPS.180.4.SHA256.Hasher.update(_:)`() {
            let message = [Byte](repeating: Byte(bitPattern: 0x61), count: 100)
            var hasher = NIST.FIPS.`180`.`4`.SHA256.Hasher()
            Self.record("NIST.FIPS.`180`.`4`.SHA256.Hasher.update(_:)", expected: 0) {
                hasher.update(message)
            }
            Benchmark.consume(hasher.finalize())
        }

        @Test
        func `NIST.FIPS.180.4.SHA384.digest(_:)`() {
            let message = [Byte](repeating: Byte(bitPattern: 0x61), count: 100)
            Self.record("NIST.FIPS.`180`.`4`.SHA384.digest(_:)", expected: 0) {
                Benchmark.consume(NIST.FIPS.`180`.`4`.SHA384.digest(message))
            }
        }

        @Test
        func `NIST.FIPS.180.4.SHA384.Hasher.update(_:)`() {
            let message = [Byte](repeating: Byte(bitPattern: 0x61), count: 100)
            var hasher = NIST.FIPS.`180`.`4`.SHA384.Hasher()
            Self.record("NIST.FIPS.`180`.`4`.SHA384.Hasher.update(_:)", expected: 0) {
                hasher.update(message)
            }
            Benchmark.consume(hasher.finalize())
        }

        @Test
        func `NIST.FIPS.180.4.SHA512.digest(_:)`() {
            let message = [Byte](repeating: Byte(bitPattern: 0x61), count: 100)
            Self.record("NIST.FIPS.`180`.`4`.SHA512.digest(_:)", expected: 0) {
                Benchmark.consume(NIST.FIPS.`180`.`4`.SHA512.digest(message))
            }
        }

        @Test
        func `NIST.FIPS.180.4.SHA512.Hasher.update(_:)`() {
            let message = [Byte](repeating: Byte(bitPattern: 0x61), count: 100)
            var hasher = NIST.FIPS.`180`.`4`.SHA512.Hasher()
            Self.record("NIST.FIPS.`180`.`4`.SHA512.Hasher.update(_:)", expected: 0) {
                hasher.update(message)
            }
            Benchmark.consume(hasher.finalize())
        }
    }
#endif

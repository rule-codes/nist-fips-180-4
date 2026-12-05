#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import FIPS_180_4
    import Testing

    #if os(macOS)
        import Apple_Darwin
        import Apple_Darwin_Memory
    #else
        import Linux_Kernel
        import Linux_Kernel_Memory_Standard
    #endif

    extension `NIST.FIPS.180.4 Tests` {
        /// The allocation calls of each named call, counted on the thread that runs it, past those of an empty body.
        /// A call runs once before it is counted, so a value made once per process is not in the count. The counts
        /// hold for optimized code, so the suite runs in a release build (`swift test -c release`) only.
        @Suite(.serialized)
        struct Performance {
            static let short: [Byte] = Array("abc".utf8).map(Byte.init(_:))
            static let long: [Byte] = Array(repeating: Byte(bitPattern: 0x61), count: 100_000)
            static let sha1 = "a9993e364706816aba3e25717850c26c9cd0d89d"
            static let sha256 = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"

            static func calls(_ body: () -> Void) -> UInt {
                body()
                let idle = count {}
                let counted = count(body)
                return counted > idle ? counted - idle : 0
            }

            /// The allocation calls `body` makes on the calling thread.
            static func count(_ body: () -> Void) -> UInt {
                #if os(macOS)
                    Apple_Darwin::Darwin.Memory.Allocation.Count.measure(body).calls.rawValue
                #else
                    Linux.Memory.Allocation.Count.measure(body).calls.rawValue
                #endif
            }

            @Test
            func `a digest makes no allocation`() {
                #expect(Self.calls { Benchmark.consume(NIST.FIPS.`180`.`4`.SHA1.digest(Self.short)) } == 0)
                #expect(Self.calls { Benchmark.consume(NIST.FIPS.`180`.`4`.SHA1.digest(Self.long)) } == 0)
                #expect(Self.calls { Benchmark.consume(NIST.FIPS.`180`.`4`.SHA256.digest(Self.short)) } == 0)
                #expect(Self.calls { Benchmark.consume(NIST.FIPS.`180`.`4`.SHA256.digest(Self.long)) } == 0)
                #expect(Self.calls { Benchmark.consume(NIST.FIPS.`180`.`4`.SHA384.digest(Self.short)) } == 0)
                #expect(Self.calls { Benchmark.consume(NIST.FIPS.`180`.`4`.SHA384.digest(Self.long)) } == 0)
                #expect(Self.calls { Benchmark.consume(NIST.FIPS.`180`.`4`.SHA512.digest(Self.short)) } == 0)
                #expect(Self.calls { Benchmark.consume(NIST.FIPS.`180`.`4`.SHA512.digest(Self.long)) } == 0)
            }

            @Test
            func `a digest of bytes read where they lie makes no allocation`() {
                let text = "abc"
                #expect(Self.calls { Benchmark.consume(NIST.FIPS.`180`.`4`.SHA1.digest(text.utf8.span.bytes)) } == 0)
                #expect(Self.calls { Benchmark.consume(NIST.FIPS.`180`.`4`.SHA256.digest(text.utf8.span.bytes)) } == 0)
            }

            @Test
            func `reading a digest from hex makes no allocation`() {
                #expect(Self.calls { Benchmark.consume(NIST.FIPS.`180`.`4`.SHA1.isDigestHex(Self.sha1)) } == 0)
                #expect(Self.calls { Benchmark.consume(NIST.FIPS.`180`.`4`.SHA256.isDigestHex(Self.sha256)) } == 0)
                #expect(Self.calls { Benchmark.consume(NIST.FIPS.`180`.`4`.Digest(hex: Self.sha256)) } == 0)
            }

            @Test
            func `comparing and hashing digests makes no allocation`() {
                let one = NIST.FIPS.`180`.`4`.SHA256.digest(Self.short)
                let two = NIST.FIPS.`180`.`4`.SHA256.digest(Self.long)
                #expect(Self.calls { Benchmark.consume(one == two) } == 0)
                #expect(Self.calls { Benchmark.consume(one.hashValue) } == 0)
            }

            /// A new string or array is the allocation the caller asks for, and the only one.
            @Test
            func `hex and bytes make the one allocation of their result`() {
                let digest = NIST.FIPS.`180`.`4`.SHA256.digest(Self.short)
                #expect(Self.calls { Benchmark.consume(digest.hex) } == 1)
                #expect(Self.calls { Benchmark.consume(digest.bytes) } == 1)
            }
        }
    }
#endif

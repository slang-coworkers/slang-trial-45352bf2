//TEST(compute):COMPARE_COMPUTE(filecheck-buffer=CHECK):-cpu -output-using-type -Xslang -Wno-32004

// An implicit enum value that overflows the tag type wraps around, and the
// next case continues from the value the previous case holds.

enum Wrap
{
    A = 2147483647,
    B,
    C,
}

[Flags]
enum SmallFlags : uint8_t
{
    High = 0x80,
    Lost,
    Next,
    After,
}

// `~0u` and `0u - 1u` are the largest `uint`, so the next value fits in
// `uint64_t`.
enum Wide : uint64_t
{
    A = ~0u,
    B,
}

enum WideSub : uint64_t
{
    A = 0u - 1u,
    B,
}

// Unsigned 64-bit operands shift, divide and take a remainder as unsigned
// values.
enum WideOps : uint64_t
{
    Shifted = ~0ull >> 1,
    AfterShifted,
    Divided = ~0ull / 2ull,
    AfterDivided,
    Remainder = ~0ull % 2ull,
    AfterRemainder,
}

//TEST_INPUT: set outputBuffer = out ubuffer(data=[0 0 0 0 0 0 0 0 0 0 0 0 0 0], stride=4)
RWStructuredBuffer<int> outputBuffer;

[numthreads(1, 1, 1)]
void computeMain()
{
    // CHECK: 2147483647
    outputBuffer[0] = int(Wrap.A);
    // CHECK: -2147483648
    outputBuffer[1] = int(Wrap.B);
    // CHECK: -2147483647
    outputBuffer[2] = int(Wrap.C);
    // CHECK: 128
    outputBuffer[3] = int(SmallFlags.High);
    // CHECK: 0
    outputBuffer[4] = int(SmallFlags.Lost);
    // CHECK: 1
    outputBuffer[5] = int(SmallFlags.Next);
    // CHECK: 2
    outputBuffer[6] = int(SmallFlags.After);
    // CHECK: 1
    outputBuffer[7] = int(uint64_t(Wide.B) >> 32);
    // CHECK: 0
    outputBuffer[8] = int(uint64_t(Wide.B) & 0xFFFFFFFF);
    // CHECK: 1
    outputBuffer[9] = int(uint64_t(WideSub.B) >> 32);
    // CHECK: 0
    outputBuffer[10] = int(uint64_t(WideSub.B) & 0xFFFFFFFF);
    // CHECK: -2147483648
    outputBuffer[11] = int(uint64_t(WideOps.AfterShifted) >> 32);
    // CHECK: -2147483648
    outputBuffer[12] = int(uint64_t(WideOps.AfterDivided) >> 32);
    // CHECK: 2
    outputBuffer[13] = int(uint64_t(WideOps.AfterRemainder));
}

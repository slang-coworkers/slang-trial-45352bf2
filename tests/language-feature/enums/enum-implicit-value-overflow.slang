//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):

// An enum case without an explicit value gets one more than the previous
// case. When that step goes past the largest value of the tag type, the value
// wraps around, and the compiler should warn on the case that gets it.

enum TestEnum
{
    Value1 = 2147483647,
    Value2,
/*CHECK:
    ^^^^^^ warning E32004
    ^^^^^^ implicit value of enum case 'Value2' overflows tag type 'int'
*/
    // Later cases follow on from the wrapped value without further warnings.
    Value3,
}

enum UIntEnum : uint
{
    A = 4294967295u,
    B,
/*CHECK:
    ^ enum case value overflow
    ^ implicit value of enum case 'B' overflows tag type 'uint'
*/
}

// An explicit value computed by an operator is checked by its bits in the tag
// type, as is an explicit value that names an earlier case.
enum UIntOpEnum : uint
{
    A = ~0u,
    B,
/*CHECK:
    ^ enum case value overflow
    ^ implicit value of enum case 'B' overflows tag type 'uint'
*/
}

enum CaseRefEnum
{
    A = 2147483647,
    B = A,
    C,
/*CHECK:
    ^ enum case value overflow
    ^ implicit value of enum case 'C' overflows tag type 'int'
*/
}

enum Int8Enum : int8_t
{
    A = 127,
    B,
/*CHECK:
    ^ enum case value overflow
    ^ implicit value of enum case 'B' overflows tag type 'int8_t'
*/
}

enum UInt8Enum : uint8_t
{
    A = 255,
    B,
/*CHECK:
    ^ enum case value overflow
    ^ implicit value of enum case 'B' overflows tag type 'uint8_t'
*/
}

enum Int64Enum : int64_t
{
    A = 9223372036854775807ll,
    B,
/*CHECK:
    ^ enum case value overflow
    ^ implicit value of enum case 'B' overflows tag type 'int64_t'
*/
}

enum UInt64Enum : uint64_t
{
    A = 18446744073709551615ull,
    B,
/*CHECK:
    ^ enum case value overflow
    ^ implicit value of enum case 'B' overflows tag type 'uint64_t'
*/
}

// A `bool` case holds whether its value is nonzero, so every implicit case
// after the first `true` one is also `true`.
enum BoolEnum : bool
{
    A,
    B,
    C,
/*CHECK:
    ^ enum case value overflow
    ^ implicit value of enum case 'C' overflows tag type 'bool'
*/
    D,
/*CHECK:
    ^ enum case value overflow
    ^ implicit value of enum case 'D' overflows tag type 'bool'
*/
}

// A `[Flags]` enum shifts the previous value left by one. The sign bit of a
// signed tag type is a valid flag; shifting a set bit out of the type is not.
[Flags]
enum FlagsEnum
{
    A = 0x40000000,
    B,
    C,
/*CHECK:
    ^ enum case value overflow
    ^ implicit value of enum case 'C' overflows tag type 'int'
*/
    // C holds zero, so the next flag starts again at one.
    D,
}

[Flags]
enum UInt8FlagsEnum : uint8_t
{
    A = 0x80,
    B,
/*CHECK:
    ^ enum case value overflow
    ^ implicit value of enum case 'B' overflows tag type 'uint8_t'
*/
    C,
}

[Flags]
enum UIntFlagsEnum : uint
{
    A = 0x80000000u,
    B,
/*CHECK:
    ^ enum case value overflow
    ^ implicit value of enum case 'B' overflows tag type 'uint'
*/
}

[Flags]
enum UInt64FlagsEnum : uint64_t
{
    A = 0x4000000000000000ull,
    B,
    C,
/*CHECK:
    ^ enum case value overflow
    ^ implicit value of enum case 'C' overflows tag type 'uint64_t'
*/
}

// No warning when the case after the largest value has an explicit value,
// when the largest value is the last case, or when no step wraps around.
enum NoOverflow
{
    A = 2147483647,
    B = 0,
    C,
    D = -1,
    E,
    F = 2147483647,
}

// `~0u` and `0u - 1u` are the largest `uint`, so the next value fits in
// `uint64_t`.
enum NoOverflowWide : uint64_t
{
    A = ~0u,
    B,
}

enum NoOverflowWideSub : uint64_t
{
    A = 0u - 1u,
    B,
}

// Unsigned 64-bit operands shift, divide and compare as unsigned values.
enum NoOverflowWideOps : uint64_t
{
    A = ~0ull >> 1,
    B,
    C = ~0ull % 2ull,
    D,
}

enum CompareEnum : bool
{
    A = (0ull < ~0ull),
    B,
/*CHECK:
    ^ enum case value overflow
    ^ implicit value of enum case 'B' overflows tag type 'bool'
*/
}

enum NoOverflowInt8 : int8_t
{
    A = 126,
    B,
}

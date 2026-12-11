// The console's v_cvt_f16_f32 with its default rounding: the float of bits `x` as a half's bits, rounded to the
// nearest even half; a NaN keeps its sign and the top of its payload.
//
// Not float16_t(): its rounding is the driver's. AMD's is toward zero (measured on an RX 9060 XT over all 2^32
// inputs): every finite float from 65520 up becomes 65504 instead of infinity, and about half of the others that a
// half can hold come out one step nearer zero.
//
// The sum with 2^(e+13) has a half's last place as its own, so the float addition, which is to nearest even on every
// device, does the rounding. An exponent under a half's least is taken as that one (the half's subnormals), and
// 65536 stands for everything above it: both come out right with no case of their own.
#ifndef F16_NEAREST_HLSLI
#define F16_NEAREST_HLSLI
uint f16_nearest(uint x)
{
    uint a = x & 0x7fffffffu;
    uint b = min(a, 0x47800000u);
    uint e = max(b & 0x7f800000u, 0x38800000u);
    uint m = e + (13u << 23u);
    precise float sum = asfloat(b) + asfloat(m);
    uint h = (((e >> 23u) - 113u) << 10u) + (asuint(sum) - m);
    return ((x >> 16u) & 0x8000u) | ((a > 0x7f800000u) ? (0x7e00u | ((x >> 13u) & 0x3ffu)) : h);
}
#endif

// Made by mac/shaders.sh from shaders/common.glsl and shaders/cells.glsl, do not edit.
#pragma clang diagnostic ignored "-Wmissing-prototypes"
#pragma clang diagnostic ignored "-Wmissing-braces"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

template<typename T, size_t Num>
struct spvUnsafeArray
{
    T elements[Num ? Num : 1];
    
    thread T& operator [] (size_t pos) thread
    {
        return elements[pos];
    }
    constexpr const thread T& operator [] (size_t pos) const thread
    {
        return elements[pos];
    }
    
    device T& operator [] (size_t pos) device
    {
        return elements[pos];
    }
    constexpr const device T& operator [] (size_t pos) const device
    {
        return elements[pos];
    }
    
    constexpr const constant T& operator [] (size_t pos) const constant
    {
        return elements[pos];
    }
    
    threadgroup T& operator [] (size_t pos) threadgroup
    {
        return elements[pos];
    }
    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup
    {
        return elements[pos];
    }
};

// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()
template<typename Tx, typename Ty>
inline Tx mod(Tx x, Ty y)
{
    return x - y * floor(x / y);
}

struct Params
{
    float2 uGrid;
    float2 uRes;
    float2 uCell;
    float uTime;
    float uBlack;
    int uRain;
    int uIntro;
    int4 uOrder[14];
};

constant spvUnsafeArray<float4, 14> _161 = spvUnsafeArray<float4, 14>({ float4(229.8000030517578125, -20.700000762939453125, -0.0, 23.700000762939453125), float4(287.29998779296875, -20.1000003814697265625, 1.2999999523162841796875, 16.700000762939453125), float4(224.600006103515625, -14.8999996185302734375, 1.10000002384185791015625, 28.200000762939453125), float4(187.899993896484375, -25.799999237060546875, -0.699999988079071044921875, 16.799999237060546875), float4(177.600006103515625, -16.700000762939453125, 0.20000000298023223876953125, 17.299999237060546875), float4(126.5, -19.8999996185302734375, 0.800000011920928955078125, 26.6000003814697265625), float4(86.8000030517578125, -10.0, -1.2999999523162841796875, 14.8999996185302734375), float4(68.90000152587890625, -12.80000019073486328125, -0.89999997615814208984375, 16.3999996185302734375), float4(52.59999847412109375, -35.5, 2.2999999523162841796875, 16.8999996185302734375), float4(36.799999237060546875, -51.299999237060546875, 1.5, 15.1000003814697265625), float4(60.40000152587890625, -36.09999847412109375, -0.60000002384185791015625, 17.5), float4(77.8000030517578125, -13.19999980926513671875, 0.60000002384185791015625, 16.700000762939453125), float4(183.399993896484375, -16.5, -1.60000002384185791015625, 17.700000762939453125), float4(210.1999969482421875, -10.69999980926513671875, -0.89999997615814208984375, 15.69999980926513671875) });
constant spvUnsafeArray<int, 14> _466 = spvUnsafeArray<int, 14>({ 14, 26, 12, 27, 29, 11, 73, 79, 65, 88, 5, 16, 24, 32 });
constant spvUnsafeArray<float3, 14> _617 = spvUnsafeArray<float3, 14>({ float3(890.9000244140625, 658.20001220703125, 172.8000030517578125), float3(1060.5, 907.9000244140625, 160.1999969482421875), float3(1191.5, 767.70001220703125, 162.8000030517578125), float3(1170.5, 760.5999755859375, 202.600006103515625), float3(1189.5999755859375, 702.29998779296875, 181.8000030517578125), float3(1037.300048828125, 734.79998779296875, 152.399993896484375), float3(1540.699951171875, 605.0999755859375, 90.3000030517578125), float3(1339.5, 863.29998779296875, 152.0), float3(938.9000244140625, 948.9000244140625, 203.899993896484375), float3(1113.0999755859375, 924.9000244140625, 175.0), float3(1394.5, 709.4000244140625, 268.79998779296875), float3(1170.800048828125, 817.29998779296875, 170.899993896484375), float3(1197.0, 773.5, 206.1999969482421875), float3(1086.9000244140625, 871.70001220703125, 170.899993896484375) });
constant spvUnsafeArray<float3, 14> _661 = spvUnsafeArray<float3, 14>({ float3(1120.0, 650.0, 470.0), float3(1270.0, 840.0, 600.0), float3(1250.0, 740.0, 540.0), float3(1200.0, 740.0, 560.0), float3(1240.0, 720.0, 470.0), float3(1180.0, 730.0, 520.0), float3(1225.0, 830.0, 620.0), float3(1090.0, 720.0, 570.0), float3(1120.0, 890.0, 560.0), float3(1190.0, 880.0, 500.0), float3(1180.0, 690.0, 625.0), float3(1230.0, 810.0, 520.0), float3(1250.0, 720.0, 570.0), float3(1200.0, 810.0, 560.0) });

struct cellsMain_out
{
    float4 frag [[color(0)]];
};

static inline __attribute__((always_inline))
void setup(constant Params& v_29, thread float& T_LEN, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    MID[0] = 23.5;
    float before = 0.0;
    float _203;
    float _215;
    for (int i = 0; i < 14; i++)
    {
        float v = before;
        if (i < 13)
        {
            float d = _161[v_29.uOrder[i + 1].x].x - _161[v_29.uOrder[i].x].x;
            float len = fast::max(17.0, 16.0 + (0.070000000298023223876953125 * abs(d)));
            MID[i + 1] = MID[i] + len;
            v = d / len;
        }
        if (i == 0)
        {
            _203 = sign(v);
        }
        else
        {
            _203 = sign(before);
        }
        float dir = _203;
        if (i == 0)
        {
            _215 = abs(v);
        }
        else
        {
            _215 = fast::min(abs(v), abs(before));
        }
        float m = _215;
        TURN[i] = dir * fast::clamp(m, 0.449999988079071044921875, 1.25);
        before = v;
    }
    T_BACK = MID[13] + 5.0;
    T_LEN = (T_BACK + 9.0) + 5.0;
}

static inline __attribute__((always_inline))
float cycleT(constant Params& v_29, thread float& T_LEN)
{
    return mod(v_29.uTime, T_LEN);
}

static inline __attribute__((always_inline))
float hash(thread float2& p)
{
    p = fract(p * float2(123.339996337890625, 456.209991455078125));
    p += float2(dot(p, p + float2(45.31999969482421875)));
    return fract(p.x * p.y);
}

fragment cellsMain_out cellsMain(constant Params& v_29 [[buffer(15)]], texture2d<float> uScene [[texture(0)]], texture2d<float> uShape [[texture(1)]], sampler uSceneSmplr [[sampler(0)]], sampler uShapeSmplr [[sampler(1)]], float4 gl_FragCoord [[position]])
{
    cellsMain_out out = {};
    float gWait = 0.0;
    float gP = 0.0;
    float gBack = 0.0;
    int2 c = int2(gl_FragCoord.xy);
    float3 sum = float3(0.0);
    float rn = 0.0;
    float top = 0.0;
    float low = 1.0;
    float T_LEN;
    spvUnsafeArray<float, 14> MID;
    spvUnsafeArray<float, 14> TURN;
    float T_BACK;
    spvUnsafeArray<float, 8> v;
    for (int y = 0; y < 4; y++)
    {
        for (int x = 0; x < 2; x++)
        {
            float4 q = uScene.read(uint2(int2((c.x * 2) + x, ((c.y * 4) + 3) - y)), 0);
            float3 s = q.xyz;
            rn = fast::max(rn, q.w);
            float l = fast::max(fast::max(s.x, s.y), fast::max(s.z, dot(s, float3(0.4000000059604644775390625, 0.699999988079071044921875, 0.20000000298023223876953125))));
            v[(y * 2) + x] = l;
            sum += s;
            top = fast::max(top, l);
            low = fast::min(low, l);
        }
    }
    setup(v_29, T_LEN, MID, TURN, T_BACK);
    float t = cycleT(v_29, T_LEN);
    float best = 1000000000.0;
    float id = 0.0;
    if (top > 0.02999999932944774627685546875)
    {
        float want = pow(top, 0.62000000476837158203125);
        float4 a = float4(v[0], v[1], v[2], v[3]) / float4(top);
        float4 b = float4(v[4], v[5], v[6], v[7]) / float4(top);
        a = (a * a) * want;
        b = (b * b) * want;
        for (int i = 1; i < 95; i++)
        {
            float4 da = a - uShape.read(uint2(int2(i, 0)), 0);
            float4 db = b - uShape.read(uint2(int2(i, 1)), 0);
            float e = dot(da, da) + dot(db, db);
            if (e < best)
            {
                best = e;
                id = float(i);
            }
        }
        if (low > (top * 0.660000026226043701171875))
        {
            float2 param = float2(c) + float2(5.0);
            float _477 = hash(param);
            id = float(_466[int(fast::clamp(((want * 14.0) - 1.60000002384185791015625) + ((_477 - 0.5) * 0.89999997615814208984375), 0.0, 13.0))]);
        }
        if (rn > 0.100000001490116119384765625)
        {
            float2 param_1 = float2(c);
            float _503 = hash(param_1);
            float2 param_2 = float2(c) + float2(floor((t * 5.0) + (_503 * 9.0)) * 1.7000000476837158203125);
            float _512 = hash(param_2);
            id = 1.0 + floor(_512 * 93.0);
        }
    }
    float3 col = sum / float3(8.0);
    float l_1 = fast::max(col.x, fast::max(col.y, col.z));
    float3 _533;
    if (l_1 > 0.0)
    {
        _533 = (col / float3(l_1)) * pow(fast::min(l_1 * 1.25, 1.0), 0.660000026226043701171875);
    }
    else
    {
        _533 = col;
    }
    col = _533;
    out.frag = float4(col, id / 255.0);
    return out;
}


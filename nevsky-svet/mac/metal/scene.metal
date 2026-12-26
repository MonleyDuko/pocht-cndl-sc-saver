// Made by mac/shaders.sh from shaders/common.glsl and shaders/scene.glsl, do not edit.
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

// Implementation of the GLSL radians() function
template<typename T>
inline T radians(T d)
{
    return d * T(0.01745329251);
}

struct Cam
{
    float az;
    float el;
    float roll;
    float dist;
    float2 off;
    float s;
    int i;
    float k;
    float b;
    float x;
};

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

constant spvUnsafeArray<float4, 14> _374 = spvUnsafeArray<float4, 14>({ float4(229.8000030517578125, -20.700000762939453125, -0.0, 23.700000762939453125), float4(287.29998779296875, -20.1000003814697265625, 1.2999999523162841796875, 16.700000762939453125), float4(224.600006103515625, -14.8999996185302734375, 1.10000002384185791015625, 28.200000762939453125), float4(187.899993896484375, -25.799999237060546875, -0.699999988079071044921875, 16.799999237060546875), float4(177.600006103515625, -16.700000762939453125, 0.20000000298023223876953125, 17.299999237060546875), float4(126.5, -19.8999996185302734375, 0.800000011920928955078125, 26.6000003814697265625), float4(86.8000030517578125, -10.0, -1.2999999523162841796875, 14.8999996185302734375), float4(68.90000152587890625, -12.80000019073486328125, -0.89999997615814208984375, 16.3999996185302734375), float4(52.59999847412109375, -35.5, 2.2999999523162841796875, 16.8999996185302734375), float4(36.799999237060546875, -51.299999237060546875, 1.5, 15.1000003814697265625), float4(60.40000152587890625, -36.09999847412109375, -0.60000002384185791015625, 17.5), float4(77.8000030517578125, -13.19999980926513671875, 0.60000002384185791015625, 16.700000762939453125), float4(183.399993896484375, -16.5, -1.60000002384185791015625, 17.700000762939453125), float4(210.1999969482421875, -10.69999980926513671875, -0.89999997615814208984375, 15.69999980926513671875) });
constant spvUnsafeArray<float3, 14> _511 = spvUnsafeArray<float3, 14>({ float3(1120.0, 650.0, 470.0), float3(1270.0, 840.0, 600.0), float3(1250.0, 740.0, 540.0), float3(1200.0, 740.0, 560.0), float3(1240.0, 720.0, 470.0), float3(1180.0, 730.0, 520.0), float3(1225.0, 830.0, 620.0), float3(1090.0, 720.0, 570.0), float3(1120.0, 890.0, 560.0), float3(1190.0, 880.0, 500.0), float3(1180.0, 690.0, 625.0), float3(1230.0, 810.0, 520.0), float3(1250.0, 720.0, 570.0), float3(1200.0, 810.0, 560.0) });
constant spvUnsafeArray<float3, 14> _748 = spvUnsafeArray<float3, 14>({ float3(890.9000244140625, 658.20001220703125, 172.8000030517578125), float3(1060.5, 907.9000244140625, 160.1999969482421875), float3(1191.5, 767.70001220703125, 162.8000030517578125), float3(1170.5, 760.5999755859375, 202.600006103515625), float3(1189.5999755859375, 702.29998779296875, 181.8000030517578125), float3(1037.300048828125, 734.79998779296875, 152.399993896484375), float3(1540.699951171875, 605.0999755859375, 90.3000030517578125), float3(1339.5, 863.29998779296875, 152.0), float3(938.9000244140625, 948.9000244140625, 203.899993896484375), float3(1113.0999755859375, 924.9000244140625, 175.0), float3(1394.5, 709.4000244140625, 268.79998779296875), float3(1170.800048828125, 817.29998779296875, 170.899993896484375), float3(1197.0, 773.5, 206.1999969482421875), float3(1086.9000244140625, 871.70001220703125, 170.899993896484375) });
constant spvUnsafeArray<float2, 14> _2243 = spvUnsafeArray<float2, 14>({ float2(30.0, 43.40000152587890625), float2(83.0, 92.0), float2(101.40000152587890625, 102.1999969482421875), float2(0.5, 5.0), float2(16.0, 29.0), float2(6.599999904632568359375, 15.3999996185302734375), float2(88.59999847412109375, 100.40000152587890625), float2(61.0, 76.0), float2(80.0, 91.59999847412109375), float2(101.40000152587890625, 102.1999969482421875), float2(27.0, 43.0), float2(45.0, 60.0), float2(101.40000152587890625, 102.1999969482421875), float2(29.0, 42.0) });
constant spvUnsafeArray<float, 14> _3388 = spvUnsafeArray<float, 14>({ 1.0, 1.5, 0.949999988079071044921875, 1.60000002384185791015625, 1.35000002384185791015625, 1.35000002384185791015625, 1.85000002384185791015625, 1.10000002384185791015625, 1.14999997615814208984375, 0.949999988079071044921875, 1.89999997615814208984375, 1.89999997615814208984375, 1.10000002384185791015625, 1.25 });

struct sceneMain_out
{
    float4 frag [[color(0)]];
};

static inline __attribute__((always_inline))
void setup(constant Params& v_194, thread float& T_LEN, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    MID[0] = 23.5;
    float before = 0.0;
    float _416;
    float _428;
    for (int i = 0; i < 14; i++)
    {
        float v = before;
        if (i < 13)
        {
            float d = _374[v_194.uOrder[i + 1].x].x - _374[v_194.uOrder[i].x].x;
            float len = fast::max(17.0, 16.0 + (0.070000000298023223876953125 * abs(d)));
            MID[i + 1] = MID[i] + len;
            v = d / len;
        }
        if (i == 0)
        {
            _416 = sign(v);
        }
        else
        {
            _416 = sign(before);
        }
        float dir = _416;
        if (i == 0)
        {
            _428 = abs(v);
        }
        else
        {
            _428 = fast::min(abs(v), abs(before));
        }
        float m = _428;
        TURN[i] = dir * fast::clamp(m, 0.449999988079071044921875, 1.25);
        before = v;
    }
    T_BACK = MID[13] + 5.0;
    T_LEN = (T_BACK + 9.0) + 5.0;
}

static inline __attribute__((always_inline))
float cycleT(constant Params& v_194, thread float& T_LEN)
{
    return mod(v_194.uTime, T_LEN);
}

static inline __attribute__((always_inline))
float ss(thread const float& a, thread const float& b, thread const float& x)
{
    return smoothstep(a, b, x);
}

static inline __attribute__((always_inline))
float logoRide(thread const float& t, constant Params& v_194)
{
    return fast::clamp((t - 0.800000011920928955078125) / (((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) - 1.0), 0.0, 1.0);
}

static inline __attribute__((always_inline))
float logoFrom(constant Params& v_194)
{
    return (v_194.uIntro == 0) ? 0.699999988079071044921875 : 0.62000000476837158203125;
}

static inline __attribute__((always_inline))
float logoEase(thread const float& t, constant Params& v_194)
{
    float _988;
    if (v_194.uIntro == 0)
    {
        _988 = ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125) + 3.7999999523162841796875;
    }
    else
    {
        _988 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) - 0.60000002384185791015625;
    }
    float v = pow(fast::clamp((t - 0.60000002384185791015625) / (_988 - 0.60000002384185791015625), 0.0, 1.0), 1.2000000476837158203125);
    return (v * v) * (3.0 - (2.0 * v));
}

static inline __attribute__((always_inline))
float logoSize(thread const float& t, constant Params& v_194, thread float& T_BACK)
{
    if (true && (t > T_BACK))
    {
        return 0.89999997615814208984375 + (0.007000000216066837310791015625 * (t - T_BACK));
    }
    float param = t;
    float v = logoRide(param, v_194);
    bool _1041;
    if (true)
    {
        _1041 = v_194.uIntro != 1;
    }
    else
    {
        _1041 = true;
    }
    if (_1041)
    {
        float param_1 = t;
        return logoFrom(v_194) * exp(log(1.58000004291534423828125 / logoFrom(v_194)) * logoEase(param_1, v_194));
    }
    if (v_194.uIntro != 1)
    {
        return 0.819999992847442626953125 * exp(0.4199999868869781494140625 * v);
    }
    return 0.579999983310699462890625 * exp(3.2999999523162841796875 * ((0.25 * v) + (((0.75 * v) * v) * v)));
}

static inline __attribute__((always_inline))
float viewH(thread const int& i, constant Params& v_194)
{
    float a = v_194.uRes.x / v_194.uRes.y;
    return _511[i].z * fast::min(1.0, 1.77779996395111083984375 / a);
}

static inline __attribute__((always_inline))
float push(thread const float& d)
{
    return 1.0 - (0.00650000013411045074462890625 * fast::clamp(d, -20.0, 20.0));
}

static inline __attribute__((always_inline))
float tall(constant Params& v_194)
{
    return fast::min(1.0, (v_194.uRes.x / v_194.uRes.y) / 1.2000000476837158203125);
}

static inline __attribute__((always_inline))
Cam camera(thread const float& t, thread const float& side, constant Params& v_194, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN)
{
    int i = 0;
    for (int j = 1; j < 14; j++)
    {
        if (t > MID[j])
        {
            i = j;
        }
    }
    int n = min((i + 1), 13);
    int a = v_194.uOrder[i].x;
    int b = v_194.uOrder[n].x;
    float _579;
    if (n > i)
    {
        _579 = fast::clamp((t - MID[i]) / (MID[n] - MID[i]), 0.0, 1.0);
    }
    else
    {
        _579 = 0.0;
    }
    float x = _579;
    float param = 0.2199999988079071044921875;
    float param_1 = 0.7799999713897705078125;
    float param_2 = x;
    float k = ss(param, param_1, param_2);
    k = mix(k, (k * k) * (3.0 - (2.0 * k)), 0.25);
    float da = t - MID[i];
    float db = t - MID[n];
    float4 A = _374[a] + float4(TURN[i] * da, (-1.0499999523162841796875) * sin(da * 0.20999999344348907470703125), 0.0, 0.0);
    float4 B = _374[b] + float4(TURN[n] * db, (-1.0499999523162841796875) * sin(db * 0.20999999344348907470703125), 0.0, 0.0);
    float4 p = mix(A, B, float4((side < 0.0) ? k : side));
    int param_3 = a;
    float param_4 = da;
    float ha = viewH(param_3, v_194) * push(param_4);
    int param_5 = b;
    float param_6 = db;
    float hb = viewH(param_5, v_194) * push(param_6);
    float2 oa = float2(_511[a].x - _748[a].x, _748[a].y - _511[a].y) / float2(ha);
    float2 ob = float2(_511[b].x - _748[b].x, _748[b].y - _511[b].y) / float2(hb);
    oa.x *= tall(v_194);
    ob.x *= tall(v_194);
    float u = fast::max((((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) + 4.599999904632568359375) - t, 0.0);
    p.x -= ((((v_194.uIntro != 1) ? 0.3499999940395355224609375 : 1.89999997615814208984375) * u) * u);
    Cam c;
    c.az = radians(p.x);
    c.el = radians(p.y);
    c.roll = radians(p.z);
    c.dist = p.w;
    c.off = mix(oa, ob, float2(k));
    c.s = exp(mix(log(_748[a].z / ha), log(_748[b].z / hb), k));
    c.i = i;
    c.k = k;
    c.x = x;
    float _881;
    if (side < 0.0)
    {
        float param_7 = 0.319999992847442626953125;
        float param_8 = 0.680000007152557373046875;
        float param_9 = x;
        _881 = ss(param_7, param_8, param_9);
    }
    else
    {
        _881 = side;
    }
    c.b = _881;
    return c;
}

static inline __attribute__((always_inline))
Cam camera(thread const float& t, constant Params& v_194, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN)
{
    float param = t;
    float param_1 = -1.0;
    return camera(param, param_1, v_194, MID, TURN);
}

static inline __attribute__((always_inline))
float2 lampCell(thread const Cam& c, constant Params& v_194)
{
    return (v_194.uGrid * 0.5) + ((float2(-c.off.x, c.off.y * 0.5) * v_194.uGrid.y) * float2(1.0));
}

static inline __attribute__((always_inline))
float2 lastPos(thread const float& t, constant Params& v_194, thread float& T_LEN, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    float e = t - T_BACK;
    float run = 4.762790679931640625;
    float stop = (T_LEN - 2.0) - 2.0;
    float param = stop - run;
    float param_1 = stop;
    float param_2 = t;
    float q = ss(param, param_1, param_2);
    float x = mix(0.449999988079071044921875, -0.189999997615814208984375, q);
    float param_3 = t;
    float w = fast::min(v_194.uGrid.x * 0.800000011920928955078125, (v_194.uGrid.y * 1.5) * 1.39705884456634521484375) * logoSize(param_3, v_194, T_BACK);
    float _1482;
    if (false)
    {
        float param_4 = 0.449999988079071044921875;
        float param_5 = 0.589999973773956298828125;
        float param_6 = x;
        _1482 = ss(param_4, param_5, param_6);
    }
    else
    {
        _1482 = q;
    }
    float y = mix(0.23999999463558197021484375, 0.21199999749660491943359375, _1482);
    float param_7 = t;
    Cam param_8 = camera(param_7, v_194, MID, TURN);
    float param_9 = 1.7999999523162841796875;
    float param_10 = 5.400000095367431640625;
    float param_11 = e;
    return mix(lampCell(param_8, v_194), (v_194.uGrid * 0.5) + (float2(x, ((y + (0.0199999995529651641845703125 * sin(t * 1.2999999523162841796875))) / 1.39705884456634521484375) * 0.5) * w), float2(ss(param_9, param_10, param_11)));
}

static inline __attribute__((always_inline))
float lampSide(constant Params& v_194, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN)
{
    float _1085;
    if (true)
    {
        _1085 = 1.0;
    }
    else
    {
        float param = (v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0;
        Cam param_1 = camera(param, v_194, MID, TURN);
        _1085 = (lampCell(param_1, v_194).x > (v_194.uGrid.x * 0.5)) ? 1.0 : (-1.0);
    }
    return _1085;
}

static inline __attribute__((always_inline))
float2 logoMid(thread const float& t, constant Params& v_194, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    bool _1113;
    if (!false)
    {
        _1113 = v_194.uIntro == 1;
    }
    else
    {
        _1113 = false;
    }
    bool _1124;
    if (!_1113)
    {
        _1124 = t > (((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) + 2.0);
    }
    else
    {
        _1124 = _1113;
    }
    if (_1124)
    {
        return v_194.uGrid * 0.5;
    }
    float w = fast::min(v_194.uGrid.x * 0.800000011920928955078125, (v_194.uGrid.y * 1.5) * 1.39705884456634521484375) * 1.58000004291534423828125;
    float param = t;
    float p = (logoSize(param, v_194, T_BACK) - logoFrom(v_194)) / (1.58000004291534423828125 - logoFrom(v_194));
    float param_1 = t;
    Cam param_2 = camera(param_1, v_194, MID, TURN);
    return mix(v_194.uGrid * float2(0.5, 0.545000016689300537109375), lampCell(param_2, v_194) - ((float2(-0.189999997615814208984375, 0.21199999749660491943359375) * w) * float2(1.0, 0.3578947484493255615234375)), float2(p));
}

static inline __attribute__((always_inline))
float2 lightPos(thread const float& t, constant Params& v_194, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    float param = t;
    float w = fast::min(v_194.uGrid.x * 0.800000011920928955078125, (v_194.uGrid.y * 1.5) * 1.39705884456634521484375) * logoSize(param, v_194, T_BACK);
    float param_1 = 0.20000000298023223876953125;
    float param_2 = 6.599999904632568359375;
    float param_3 = t;
    float x = lampSide(v_194, MID, TURN) * mix(0.36000001430511474609375, -0.5, ss(param_1, param_2, param_3));
    float param_4 = -0.2800000011920928955078125;
    float param_5 = 0.0199999995529651641845703125;
    float param_6 = x;
    float y = mix(0.07999999821186065673828125, 0.2199999988079071044921875, ss(param_4, param_5, param_6));
    float param_7 = t;
    Cam param_8 = camera(param_7, v_194, MID, TURN);
    float2 b = lampCell(param_8, v_194);
    float param_9 = t;
    float2 mid = logoMid(param_9, v_194, MID, TURN, T_BACK);
    if (true)
    {
        if (t > (((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) + ((v_194.uIntro == 0) ? 1.10000002384185791015625 : 0.0)))
        {
            return b;
        }
        float _1338;
        if (v_194.uIntro == 2)
        {
            _1338 = 1.0;
        }
        else
        {
            float param_10 = 0.4000000059604644775390625;
            float param_11 = 4.80000019073486328125;
            float param_12 = t;
            _1338 = ss(param_10, param_11, param_12);
        }
        float in1 = _1338;
        float2 from = float2(0.36000001430511474609375, mix(0.25, 0.20000000298023223876953125, in1));
        float2 to = float2(-0.189999997615814208984375, 0.21199999749660491943359375);
        float param_13 = (v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125;
        float param_14 = ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125) + 1.60000002384185791015625;
        float param_15 = t;
        float2 drift = (float2(0.0240000002086162567138671875 * sin((t * 1.14999997615814208984375) + 0.60000002384185791015625), 0.03599999845027923583984375 * sin((t * 0.829999983310699462890625) + 2.0)) * in1) * (1.0 - ss(param_13, param_14, param_15));
        if (v_194.uIntro == 2)
        {
            drift = float2(0.0);
        }
        return mid + (((mix(from, to, float2(in1)) + drift) * w) * float2(1.0, 0.3578947484493255615234375));
    }
    float2 a = mid + (float2(x, ((y + (0.0500000007450580596923828125 * sin((t * 1.0499999523162841796875) - 0.60000002384185791015625))) / 1.39705884456634521484375) * 0.5) * w);
    float param_16 = 6.0;
    float param_17 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) - 1.60000002384185791015625;
    float param_18 = t;
    return mix(a, b, float2(ss(param_16, param_17, param_18)));
}

static inline __attribute__((always_inline))
float logoTurn(thread const float& t, constant Params& v_194)
{
    bool _937 = v_194.uIntro != 1;
    bool _948;
    if (!_937)
    {
        _948 = t > (((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) + 2.0);
    }
    else
    {
        _948 = _937;
    }
    float _949;
    if (_948)
    {
        _949 = 0.0;
    }
    else
    {
        float param = t;
        _949 = 1.08210408687591552734375 * pow(logoRide(param, v_194), 2.2999999523162841796875);
    }
    return _949;
}

static inline __attribute__((always_inline))
float2 spotPos(thread const float& t, constant Params& v_194, thread float& T_LEN, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    if (true && (t > T_BACK))
    {
        float param = t;
        return lastPos(param, v_194, T_LEN, MID, TURN, T_BACK);
    }
    if ((v_194.uIntro != 1) && (t < T_BACK))
    {
        float param_1 = t;
        return lightPos(param_1, v_194, MID, TURN, T_BACK);
    }
    float param_2 = t;
    float param_3 = t;
    float w = ((v_194.uGrid.x * 0.37000000476837158203125) * fast::min(logoSize(param_2, v_194, T_BACK), 1.0)) * cos(logoTurn(param_3, v_194));
    float2 a = (v_194.uGrid * 0.5) + float2((-cos((t - 5.0) * 0.800000011920928955078125)) * w, v_194.uGrid.y * (0.0599999986588954925537109375 + (0.070000000298023223876953125 * sin(t * 0.89999997615814208984375))));
    float2 m = v_194.uGrid * 0.5;
    float2 _1594;
    if (t > T_BACK)
    {
        _1594 = m;
    }
    else
    {
        float param_4 = 0.0;
        float param_5 = 3.400000095367431640625;
        float param_6 = t;
        float param_7 = 1.60000002384185791015625;
        float param_8 = 5.19999980926513671875;
        float param_9 = t;
        _1594 = mix((m + ((v_194.uGrid * float2(0.085000000894069671630859375, -0.0599999986588954925537109375)) * (1.0 - ss(param_4, param_5, param_6)))) + float2(0.0, (v_194.uGrid.y * 0.0199999995529651641845703125) * sin(t * 1.2999999523162841796875)), a, float2(ss(param_7, param_8, param_9)));
    }
    a = _1594;
    float param_10 = t;
    Cam c = camera(param_10, v_194, MID, TURN);
    Cam param_11 = c;
    float2 b = lampCell(param_11, v_194);
    float _1646;
    if (t > T_BACK)
    {
        float param_12 = T_BACK + 2.5;
        float param_13 = T_LEN - 1.5;
        float param_14 = t;
        _1646 = 1.0 - ss(param_12, param_13, param_14);
    }
    else
    {
        float param_15 = (v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125;
        float param_16 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) - 0.4000000059604644775390625;
        float param_17 = t;
        _1646 = ss(param_15, param_16, param_17);
    }
    float k = _1646;
    return mix(a, b, float2(k)) - float2(0.0, (sin(k * 3.141590118408203125) * v_194.uGrid.y) * 0.0500000007450580596923828125);
}

static inline __attribute__((always_inline))
float firstRain(thread const float& t, constant Params& v_194)
{
    return fast::clamp((t - ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125)) / 8.0, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float hash(thread float2& p)
{
    p = fract(p * float2(123.339996337890625, 456.209991455078125));
    p += float2(dot(p, p + float2(45.31999969482421875)));
    return fract(p.x * p.y);
}

static inline __attribute__((always_inline))
float _noise(thread const float2& p)
{
    float2 i = floor(p);
    float2 f = fract(p);
    f = (f * f) * (float2(3.0) - (f * 2.0));
    float2 param = i;
    float _253 = hash(param);
    float2 param_1 = i + float2(1.0, 0.0);
    float _259 = hash(param_1);
    float2 param_2 = i + float2(0.0, 1.0);
    float _267 = hash(param_2);
    float2 param_3 = i + float2(1.0);
    float _272 = hash(param_3);
    return mix(mix(_253, _259, f.x), mix(_267, _272, f.x), f.y);
}

static inline __attribute__((always_inline))
float4 rain(thread const float2& ci, thread const float& p, thread const float& k, thread const float& t, thread const float2& src, thread const float& rad, thread float& gWait, thread float& gP, thread float& gBack, constant Params& v_194)
{
    gP = p;
    gBack = p;
    if ((p <= 0.0) || (p >= 1.0))
    {
        return float4(p, 0.0, 0.0, 0.0);
    }
    gBack = 0.0;
    float y = (ci.y + 0.5) / v_194.uGrid.y;
    float px = 1.0 / v_194.uGrid.y;
    float2 param = float2(ci.x, k + 3.0);
    float _1723 = hash(param);
    float shift = _1723;
    float open = 0.0;
    float slide = 0.0;
    float glow = 0.0;
    float head = 0.0;
    float2 m = float2(0.5 * px, px);
    float far = length(fast::max(src, v_194.uGrid - src) * m);
    float r = length((ci - src) * m);
    float2 param_1 = ci + float2(k);
    float _1756 = hash(param_1);
    float edge = (_1756 - 0.5) * 0.0350000001490116119384765625;
    float gate = 0.0;
    float wait = 0.0;
    float2 param_2 = (ci + float2(k)) + float2(0.5);
    float _1779 = hash(param_2);
    float2 param_3 = (ci * float2(0.0599999986588954925537109375, 0.119999997317790985107421875)) + float2(k);
    wait = ((0.2700000107288360595703125 + ((0.25 * fast::max(r - rad, 0.0)) / far)) + (0.119999997317790985107421875 * _1779)) + (0.100000001490116119384765625 * _noise(param_3));
    gWait = wait;
    float param_4 = rad * 0.60000002384185791015625;
    float param_5 = rad * 1.60000002384185791015625;
    float param_6 = r;
    gate = ss(param_4, param_5, param_6) * wait;
    for (int j = 0; j < 6; j++)
    {
        float top = (float(j) - shift) * 0.20000000298023223876953125;
        if (top > y)
        {
            break;
        }
        float2 at = float2(ci.x, fast::max(top + 0.0500000007450580596923828125, 0.0) * v_194.uGrid.y);
        float2 param_7 = float2(ci.x + (float(j) * 257.0), k + 1.0);
        float _1847 = hash(param_7);
        float h = _1847;
        float2 param_8 = (at * float2(0.0500000007450580596923828125, 0.100000001490116119384765625)) + float2(k);
        float n = _noise(param_8);
        float z = length((at - src) * m);
        float param_9 = rad * 0.60000002384185791015625;
        float param_10 = rad * 1.60000002384185791015625;
        float param_11 = z;
        float s = mix(0.0199999995529651641845703125 + (0.1500000059604644775390625 * h), ((0.25 + ((0.2700000107288360595703125 * fast::max(z - rad, 0.0)) / far)) + (0.1599999964237213134765625 * h)) + (0.1599999964237213134765625 * (n - 0.3499999940395355224609375)), ss(param_9, param_10, param_11));
        float a = p - fast::max(s, 0.00999999977648258209228515625);
        if (a <= 0.0)
        {
            continue;
        }
        float d = ((top + (0.89999997615814208984375 * pow(a / 0.300000011920928955078125, 1.35000002384185791015625))) - y) - edge;
        bool own = p >= gate;
        if (d > 0.0)
        {
            if (own)
            {
                open = 1.0;
                if (p >= wait)
                {
                    gBack = 1.0;
                }
            }
            float w = own ? 1.0 : 0.449999988079071044921875;
            glow = fast::max(glow, w * exp((-d) * 7.0));
            head = fast::max(head, w * step(d, 1.60000002384185791015625 * px));
        }
        else
        {
            if (own)
            {
                slide = fast::max(slide, fast::min((y - top) + d, 0.25) * exp(d * 7.0));
            }
        }
    }
    float param_12 = 0.0;
    float param_13 = 0.100000001490116119384765625;
    float param_14 = p - (0.100000001490116119384765625 + ((0.550000011920928955078125 * r) / far));
    float here = ss(param_12, param_13, param_14);
    for (int j_1 = 0; j_1 < 2; j_1++)
    {
        float2 h_1 = float2(ci.x + (float(j_1) * 511.0), k + 9.0);
        float2 param_15 = h_1;
        float _2007 = hash(param_15);
        if (_2007 > 0.4199999868869781494140625)
        {
            continue;
        }
        float2 param_16 = h_1 + float2(5.0);
        float _2017 = hash(param_16);
        float2 param_17 = h_1 + float2(8.0);
        float _2024 = hash(param_17);
        float d_1 = (fract(_2017 + (t * mix(0.1599999964237213134765625, 0.3400000035762786865234375, _2024))) * 1.5) - y;
        if (d_1 > 0.0)
        {
            glow = fast::max(glow, (0.75 * exp((-d_1) * 9.0)) * here);
            head = fast::max(head, step(d_1, px) * here);
        }
    }
    float param_18 = 0.87999999523162841796875;
    float param_19 = 1.0;
    float param_20 = p;
    float end = 1.0 - ss(param_18, param_19, param_20);
    return float4(open, slide, glow * end, head * end);
}

static inline __attribute__((always_inline))
float4 rainAt(thread const float2& ci, thread const float& p, thread const float& k, thread const float& t, thread const Cam& from, thread float& gWait, thread float& gP, thread float& gBack, constant Params& v_194)
{
    Cam param = from;
    float2 param_1 = ci;
    float param_2 = p;
    float param_3 = k;
    float param_4 = t;
    float2 param_5 = lampCell(param, v_194);
    float param_6 = from.s * 0.800000011920928955078125;
    float4 _2168 = rain(param_1, param_2, param_3, param_4, param_5, param_6, gWait, gP, gBack, v_194);
    return _2168;
}

static inline __attribute__((always_inline))
float logoLit(thread const float& t, constant Params& v_194, thread float& T_BACK)
{
    float _1182;
    if ((v_194.uIntro == 2) && (t < T_BACK))
    {
        float param = ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125) - 1.89999997615814208984375;
        float param_1 = ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125) - 0.699999988079071044921875;
        float param_2 = t;
        _1182 = ss(param, param_1, param_2);
    }
    else
    {
        _1182 = 1.0;
    }
    return _1182;
}

static inline __attribute__((always_inline))
Cam riding(thread Cam& c, thread const float& t, constant Params& v_194, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    bool _1210;
    if (!false)
    {
        _1210 = v_194.uIntro != 0;
    }
    else
    {
        _1210 = false;
    }
    bool _1221;
    if (!_1210)
    {
        _1221 = t > (((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125) + 3.7999999523162841796875);
    }
    else
    {
        _1221 = _1210;
    }
    if (_1221)
    {
        return c;
    }
    float param = t;
    float k = logoSize(param, v_194, T_BACK);
    float param_1 = t;
    float2 at = (logoMid(param_1, v_194, MID, TURN, T_BACK) + ((float2(-0.189999997615814208984375, 0.21199999749660491943359375) * (fast::min(v_194.uGrid.x * 0.800000011920928955078125, (v_194.uGrid.y * 1.5) * 1.39705884456634521484375) * k)) * float2(1.0, 0.3578947484493255615234375))) - (v_194.uGrid * 0.5);
    c.off = float2(-at.x, 2.0 * at.y) / float2(v_194.uGrid.y);
    c.s *= (k / 1.58000004291534423828125);
    return c;
}

static inline __attribute__((always_inline))
float3 rec(thread const int& i, thread const float& t, thread const float& h, constant Params& v_194, thread spvUnsafeArray<float, 14>& MID, thread float& T_BACK, texture2d<float> uLight, sampler uLightSmplr)
{
    float _2174;
    if (i == 0)
    {
        _2174 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) - 1.0;
    }
    else
    {
        _2174 = mix(MID[i - 1], MID[i], 0.3499999940395355224609375);
    }
    float a = _2174;
    float _2195;
    if (i == 13)
    {
        _2195 = T_BACK;
    }
    else
    {
        _2195 = mix(MID[i], MID[min((i + 1), 13)], 0.680000007152557373046875);
    }
    float b = _2195;
    float2 r = _2243[v_194.uOrder[i].x];
    float v = mix(r.x, r.y, fast::clamp((t - a) / (b - a), 0.0, 1.0));
    return uLight.sample(uLightSmplr, float2((v * 5.0) / 512.0, 0.125 + (0.75 * (1.0 - h))), level(0.0)).xyz;
}

static inline __attribute__((always_inline))
float3 lampAt(thread const Cam& c, thread const float& t, thread const float& h, thread const float& side, constant Params& v_194, thread spvUnsafeArray<float, 14>& MID, thread float& T_BACK, texture2d<float> uLight, sampler uLightSmplr)
{
    int param = c.i;
    float param_1 = t;
    float param_2 = h;
    int param_3 = min((c.i + 1), 13);
    float param_4 = t;
    float param_5 = h;
    float3 l = mix(rec(param, param_1, param_2, v_194, MID, T_BACK, uLight, uLightSmplr), rec(param_3, param_4, param_5, v_194, MID, T_BACK, uLight, uLightSmplr), float3(c.b));
    float2 param_6 = float2((side * 3.7000000476837158203125) + (t * 0.89999997615814208984375), (h * 1.60000002384185791015625) - (t * 1.7000000476837158203125));
    float2 param_7 = float2((side * 9.1000003814697265625) - (t * 2.2999999523162841796875), (h * 3.0) - (t * 4.099999904632568359375));
    float f = (0.62000000476837158203125 * _noise(param_6)) + (0.37999999523162841796875 * _noise(param_7));
    return l * (0.800000011920928955078125 + (0.62000000476837158203125 * f));
}

static inline __attribute__((always_inline))
float2 hexFold(thread const float2& p)
{
    float s = 1.0471975803375244140625;
    float a = precise::atan2(p.y, p.x);
    a = mod(a + (0.5 * s), s) - (0.5 * s);
    return float2(cos(a), sin(a)) * length(p);
}

static inline __attribute__((always_inline))
float glassR(thread const float& y)
{
    return mix(0.48500001430511474609375, 0.954999983310699462890625, (y - 0.300000011920928955078125) / 1.440000057220458984375);
}

static inline __attribute__((always_inline))
float capsule(thread const float3& p, thread const float3& a, thread const float3& b, thread const float& r)
{
    float3 pa = p - a;
    float3 ba = b - a;
    return length(pa - (ba * fast::clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0))) - r;
}

static inline __attribute__((always_inline))
float ring(thread float2& q, thread const float& at, thread const float& r, thread const float& h)
{
    q.y -= at;
    float2 d = abs(q) - float2(r, h);
    return length(fast::max(d, float2(0.0))) - 0.02500000037252902984619140625;
}

static inline __attribute__((always_inline))
float box3(thread const float3& p, thread const float3& b)
{
    float3 q = abs(p) - b;
    return length(fast::max(q, float3(0.0))) + fast::min(fast::max(q.x, fast::max(q.y, q.z)), 0.0);
}

static inline __attribute__((always_inline))
float2 lantern(thread const float3& p)
{
    float2 param = p.xz;
    float2 h = hexFold(param);
    float m = 1.0;
    float param_1 = fast::clamp(p.y, 0.300000011920928955078125, 1.7400000095367431640625);
    float R = glassR(param_1);
    float face = (h.x - (0.865999996662139892578125 * R)) * 0.954999983310699462890625;
    float slab = abs(p.y - 1.019999980926513671875) - 0.7200000286102294921875;
    float glass = fast::max(face + 0.02999999932944774627685546875, slab);
    float edge = (R * 0.5) - abs(h.y);
    float post = fast::max(fast::max(face, slab), fast::min(edge - 0.070000000298023223876953125, fast::min((p.y - 0.300000011920928955078125) - 0.0500000007450580596923828125, 1.66999995708465576171875 - p.y)));
    float d = fast::max(post, -(face + 0.119999997317790985107421875));
    if (glass < d)
    {
        d = glass;
        m = 2.0;
    }
    float ys = fast::clamp(p.y, -0.0199999995529651641845703125, 0.300000011920928955078125);
    float sk = (h.x - (0.865999996662139892578125 * mix(0.62999999523162841796875, 0.48500001430511474609375, (ys + 0.0199999995529651641845703125) / 0.319999992847442626953125))) * 0.89999997615814208984375;
    float skirt = fast::max(fast::max(sk, -(sk + 0.04500000178813934326171875)), abs(p.y - 0.14000000059604644775390625) - 0.1599999964237213134765625);
    if (skirt < d)
    {
        d = skirt;
        m = 1.0;
    }
    float led = fast::max(h.x - 0.4699999988079071044921875, abs(p.y - 0.12999999523162841796875) - 0.02999999932944774627685546875);
    if (led < d)
    {
        d = led;
        m = 3.0;
    }
    float eave = fast::max(h.x - (0.865999996662139892578125 * mix(1.12000000476837158203125, 0.60000002384185791015625, fast::clamp((p.y - 1.86000001430511474609375) / 0.20000000298023223876953125, 0.0, 1.0))), abs(p.y - 1.89999997615814208984375) - 0.1599999964237213134765625) * 0.7200000286102294921875;
    float yr = fast::clamp((p.y - 2.019999980926513671875) / 0.579999983310699462890625, 0.0, 1.0);
    float roof = fast::max(h.x - (0.865999996662139892578125 * mix(0.560000002384185791015625, 0.23999999463558197021484375, pow(yr, 0.800000011920928955078125))), abs(p.y - 2.309999942779541015625) - 0.300000011920928955078125) * 0.75;
    eave = fast::min(eave, roof);
    if (eave < d)
    {
        d = eave;
        m = 1.0;
    }
    float2 param_2 = float2((p.x * 0.866025388240814208984375) - (p.z * 0.5), (p.x * 0.5) + (p.z * 0.866025388240814208984375));
    float2 k = hexFold(param_2);
    float3 c = float3(k.x - 0.980000019073486328125, p.y - 1.86000001430511474609375, k.y);
    float3 param_3 = c;
    float3 param_4 = float3(0.0599999986588954925537109375, 0.0, 0.0);
    float3 param_5 = float3(0.17000000178813934326171875, 0.4199999868869781494140625, 0.0);
    float param_6 = 0.0240000002086162567138671875;
    float cr = capsule(param_3, param_4, param_5, param_6);
    cr = fast::min(cr, length(float2(length(c.xy - float2(-0.02999999932944774627685546875, 0.1599999964237213134765625)) - 0.085000000894069671630859375, c.z)) - 0.02199999988079071044921875);
    cr = fast::min(cr, length(float2(length(c.xy - float2(0.02999999932944774627685546875, 0.3300000131130218505859375)) - 0.054999999701976776123046875, c.z)) - 0.02199999988079071044921875);
    float3 e = float3(h.x - 0.86000001430511474609375, p.y - 1.89999997615814208984375, abs(h.y));
    cr = fast::min(cr, length(float2(length(e.zy - float2(0.2199999988079071044921875, 0.0500000007450580596923828125)) - 0.070000000298023223876953125, e.x)) - 0.0199999995529651641845703125);
    float3 param_7 = e;
    float3 param_8 = float3(0.0);
    float3 param_9 = float3(0.0, 0.23999999463558197021484375, 0.0);
    float param_10 = 0.02999999932944774627685546875;
    cr = fast::min(cr, capsule(param_7, param_8, param_9, param_10));
    float2 q = float2(length(p.xz), p.y);
    float st = fast::min(cr, fast::max(q.x - 0.0900000035762786865234375, abs(q.y - 3.25) - 0.75));
    float2 param_11 = q;
    float param_12 = 2.61999988555908203125;
    float param_13 = 0.17000000178813934326171875;
    float param_14 = 0.0199999995529651641845703125;
    float _2760 = ring(param_11, param_12, param_13, param_14);
    st = fast::min(st, _2760);
    float2 param_15 = q;
    float param_16 = 2.9500000476837158203125;
    float param_17 = 0.10999999940395355224609375;
    float param_18 = 0.0500000007450580596923828125;
    float _2770 = ring(param_15, param_16, param_17, param_18);
    st = fast::min(st, _2770);
    float2 param_19 = q;
    float param_20 = 3.2999999523162841796875;
    float param_21 = 0.119999997317790985107421875;
    float param_22 = 0.02999999932944774627685546875;
    float _2778 = ring(param_19, param_20, param_21, param_22);
    st = fast::min(st, _2778);
    float2 param_23 = q;
    float param_24 = 3.480000019073486328125;
    float param_25 = 0.12999999523162841796875;
    float param_26 = 0.0199999995529651641845703125;
    float _2787 = ring(param_23, param_24, param_25, param_26);
    st = fast::min(st, _2787);
    float2 param_27 = q;
    float param_28 = 3.61999988555908203125;
    float param_29 = 0.119999997317790985107421875;
    float param_30 = 0.0199999995529651641845703125;
    float _2796 = ring(param_27, param_28, param_29, param_30);
    st = fast::min(st, _2796);
    float3 param_31 = p - float3(0.0, 3.900000095367431640625, 0.0);
    float3 param_32 = float3(0.12999999523162841796875, 0.180000007152557373046875, 0.12999999523162841796875);
    st = fast::min(st, box3(param_31, param_32));
    float2 param_33 = q;
    float param_34 = 4.139999866485595703125;
    float param_35 = 0.10999999940395355224609375;
    float param_36 = 0.0199999995529651641845703125;
    float _2816 = ring(param_33, param_34, param_35, param_36);
    st = fast::min(st, _2816);
    st = fast::min(st, length(p - float3(0.0, 4.3299999237060546875, 0.0)) - 0.07500000298023223876953125);
    st = fast::min(st, length(p - float3(-0.439999997615814208984375, 3.900000095367431640625, 0.0)) - 0.07500000298023223876953125);
    float2 a = float2(length(p.zy - float2(0.0, 3.900000095367431640625)), p.x);
    st = fast::min(st, fast::max(a.x - 0.070000000298023223876953125, abs(a.y - 1.2000000476837158203125) - 1.60000002384185791015625));
    float2 param_37 = a;
    float param_38 = 0.300000011920928955078125;
    float param_39 = 0.119999997317790985107421875;
    float param_40 = 0.039999999105930328369140625;
    float _2862 = ring(param_37, param_38, param_39, param_40);
    st = fast::min(st, _2862);
    float2 param_41 = a;
    float param_42 = 0.439999997615814208984375;
    float param_43 = 0.12999999523162841796875;
    float param_44 = 0.0199999995529651641845703125;
    float _2871 = ring(param_41, param_42, param_43, param_44);
    st = fast::min(st, _2871);
    float2 param_45 = a;
    float param_46 = 0.60000002384185791015625;
    float param_47 = 0.10999999940395355224609375;
    float param_48 = 0.0199999995529651641845703125;
    float _2879 = ring(param_45, param_46, param_47, param_48);
    st = fast::min(st, _2879);
    float3 b = p - float3(1.5499999523162841796875, 2.8399999141693115234375, 0.0);
    bool _2889 = b.x > 0.0;
    bool _2895;
    if (_2889)
    {
        _2895 = b.y > 0.0;
    }
    else
    {
        _2895 = _2889;
    }
    if (_2895)
    {
        st = fast::min(st, length(float2(length(b.xy) - 0.730000019073486328125, b.z)) - 0.048000000417232513427734375);
    }
    float3 param_49 = p;
    float3 param_50 = float3(2.2799999713897705078125, 2.8399999141693115234375, 0.0);
    float3 param_51 = float3(2.2799999713897705078125, 0.0, 0.0);
    float param_52 = 0.0500000007450580596923828125;
    st = fast::min(st, capsule(param_49, param_50, param_51, param_52));
    float3 param_53 = p;
    float3 param_54 = float3(1.5499999523162841796875, 3.5699999332427978515625, 0.0);
    float3 param_55 = float3(0.7200000286102294921875, 3.5699999332427978515625, 0.0);
    float param_56 = 0.0500000007450580596923828125;
    st = fast::min(st, capsule(param_53, param_54, param_55, param_56));
    st = fast::min(st, length(p - float3(0.62999999523162841796875, 3.5699999332427978515625, 0.0)) - 0.07999999821186065673828125);
    st = fast::min(st, fast::min(length(p - float3(0.86000001430511474609375, 3.5699999332427978515625, 0.0)), length(p - float3(1.12000000476837158203125, 3.5699999332427978515625, 0.0))) - 0.0949999988079071044921875);
    float3 param_57 = p;
    float3 param_58 = float3(0.86000001430511474609375, 3.5699999332427978515625, 0.0);
    float3 param_59 = float3(0.86000001430511474609375, 3.900000095367431640625, 0.0);
    float param_60 = 0.04500000178813934326171875;
    float3 param_61 = p;
    float3 param_62 = float3(1.12000000476837158203125, 3.5699999332427978515625, 0.0);
    float3 param_63 = float3(1.12000000476837158203125, 3.900000095367431640625, 0.0);
    float param_64 = 0.04500000178813934326171875;
    st = fast::min(st, fast::min(capsule(param_57, param_58, param_59, param_60), capsule(param_61, param_62, param_63, param_64)));
    st = fast::min(st, length(p - float3(2.2799999713897705078125, -0.119999997317790985107421875, 0.0)) - 0.085000000894069671630859375);
    float3 cl = float3(p.x, abs(p.y - 1.2999999523162841796875) - 1.0, p.z);
    cl.y = abs(cl.y) - 0.12999999523162841796875;
    float3 param_65 = cl;
    float3 param_66 = float3(2.2799999713897705078125, 0.0, 0.0);
    float3 param_67 = float3(2.78999996185302734375, 0.0, 0.0);
    float param_68 = 0.04500000178813934326171875;
    st = fast::min(st, fast::min(length(cl - float3(2.2799999713897705078125, 0.0, 0.0)) - 0.0949999988079071044921875, capsule(param_65, param_66, param_67, param_68)));
    float3 pp = p - float3(2.7860000133514404296875, 0.0, 0.0);
    float2 pq = float2(length(pp.xz), p.y);
    float pole = fast::max(pq.x - ((p.y < 2.5) ? 0.16500000655651092529296875 : 0.14000000059604644775390625), p.y - 3.599999904632568359375);
    float2 param_69 = pq;
    float param_70 = 2.5;
    float param_71 = 0.16500000655651092529296875;
    float param_72 = 0.100000001490116119384765625;
    float _3041 = ring(param_69, param_70, param_71, param_72);
    pole = fast::min(pole, _3041);
    float2 param_73 = pq;
    float param_74 = 0.4000000059604644775390625;
    float param_75 = 0.17000000178813934326171875;
    float param_76 = 0.300000011920928955078125;
    float _3049 = ring(param_73, param_74, param_75, param_76);
    pole = fast::min(pole, _3049);
    float2 param_77 = pq;
    float param_78 = 3.5799999237060546875;
    float param_79 = 0.20000000298023223876953125;
    float param_80 = 0.039999999105930328369140625;
    float _3058 = ring(param_77, param_78, param_79, param_80);
    pole = fast::min(pole, _3058);
    float3 param_81 = pp - float3(0.0, 3.980000019073486328125, 0.0);
    float3 param_82 = float3(0.189999997615814208984375, 0.3300000131130218505859375, 0.189999997615814208984375);
    pole = fast::min(pole, box3(param_81, param_82));
    float2 param_83 = pq;
    float param_84 = 4.400000095367431640625;
    float param_85 = 0.17000000178813934326171875;
    float param_86 = 0.0199999995529651641845703125;
    float _3078 = ring(param_83, param_84, param_85, param_86);
    pole = fast::min(pole, _3078);
    pole = fast::min(pole, length(pp - float3(0.0, 4.639999866485595703125, 0.0)) - 0.1500000059604644775390625);
    pole = fast::min(pole, fast::max(pq.x - mix(0.0949999988079071044921875, 0.0350000001490116119384765625, fast::clamp((p.y - 4.69999980926513671875) / 0.89999997615814208984375, 0.0, 1.0)), abs(p.y - 5.150000095367431640625) - 0.449999988079071044921875) * 0.949999988079071044921875);
    float3 param_87 = pp;
    float3 param_88 = float3(0.100000001490116119384765625, 3.900000095367431640625, 0.0);
    float3 param_89 = float3(0.3400000035762786865234375, 3.900000095367431640625, 0.0);
    float param_90 = 0.04500000178813934326171875;
    pole = fast::min(pole, fast::min(capsule(param_87, param_88, param_89, param_90), length(pp - float3(0.36000001430511474609375, 3.900000095367431640625, 0.0)) - 0.07500000298023223876953125));
    float2 param_91 = pq;
    float param_92 = -2.099999904632568359375;
    float param_93 = 0.310000002384185791015625;
    float param_94 = 0.0500000007450580596923828125;
    float _3133 = ring(param_91, param_92, param_93, param_94);
    pole = fast::min(pole, _3133);
    float3 f1 = pp - float3(-0.519999980926513671875, -2.5499999523162841796875, 0.25);
    float3 _3147 = f1;
    float2 _3149 = float2x2(float2(0.939999997615814208984375, 0.3400000035762786865234375), float2(-0.3400000035762786865234375, 0.939999997615814208984375)) * _3147.xy;
    f1.x = _3149.x;
    f1.y = _3149.y;
    float3 param_95 = f1;
    float3 param_96 = float3(0.119999997317790985107421875, 0.4199999868869781494140625, 0.300000011920928955078125);
    pole = fast::min(pole, box3(param_95, param_96) * 0.89999997615814208984375);
    float3 f2 = pp - float3(0.5, -3.0499999523162841796875, -0.100000001490116119384765625);
    float3 _3173 = f2;
    float2 _3175 = float2x2(float2(0.89999997615814208984375, -0.430000007152557373046875), float2(0.430000007152557373046875, 0.89999997615814208984375)) * _3173.xy;
    f2.x = _3175.x;
    f2.y = _3175.y;
    float3 param_97 = f2;
    float3 param_98 = float3(0.14000000059604644775390625, 0.36000001430511474609375, 0.300000011920928955078125);
    pole = fast::min(pole, box3(param_97, param_98) * 0.89999997615814208984375);
    st = fast::min(st, pole);
    if (st < d)
    {
        d = st;
        m = 1.0;
    }
    return float2(d, m);
}

static inline __attribute__((always_inline))
float3 plate(thread const int& stop, thread const float2& uv, thread const Cam& c, thread const float& t, thread const float3& spill, constant Params& v_194, thread spvUnsafeArray<float, 14>& MID, thread float& T_BACK, texture2d<float> uLight, sampler uLightSmplr, texture2d<float> uDepths, sampler uDepthsSmplr, texture2d<float> uPlates, sampler uPlatesSmplr)
{
    int i = v_194.uOrder[stop].x;
    int param = i;
    float param_1 = t - MID[stop];
    float hh = viewH(param, v_194) * push(param_1);
    float2 p = float2(mix(_748[i].x, _511[i].x, tall(v_194)), _511[i].y) + (float2(uv.x, -uv.y) * hh);
    float F = _748[i].z * _374[i].w;
    float2 raw = (float2(c.az - radians(_374[i].x), c.el - radians(_374[i].y)) * F) * 0.62000000476837158203125;
    float lim = (i == 6) ? 170.0 : 290.0;
    float2 sh = ((raw * lim) / (float2(lim) + abs(raw))) * float2(1.0, 0.699999988079071044921875);
    float2 tile = float2(float(i % 4), float(i / 4));
    float2 P = float2(2400.0, 1600.0);
    float2 q = p + sh;
    float3 dep = float3(0.0);
    for (int j = 0; j < 4; j++)
    {
        float2 a = fast::clamp(q / P, float2(0.006000000052154064178466796875), float2(0.994000017642974853515625));
        dep = uDepths.sample(uDepthsSmplr, ((tile + a) / float2(4.0)), level(0.0)).xyz;
        q = p + (sh * (1.0 - (0.85000002384185791015625 * dep.x)));
    }
    q /= P;
    q = float2(1.0) - abs(float2(1.0) - mod(q, float2(2.0)));
    float2 a_1 = fast::clamp(q, float2(0.0040000001899898052215576171875), float2(0.995999991893768310546875));
    dep = uDepths.sample(uDepthsSmplr, ((tile + a_1) / float2(4.0)), level(0.0)).xyz;
    float3 col = uPlates.sample(uPlatesSmplr, ((tile + a_1) / float2(4.0)), level(0.60000002384185791015625)).xyz;
    col = pow(col, float3(1.059999942779541015625)) * _3388[i];
    if (((12348 >> i) & 1) == 0)
    {
        float param_2 = 0.0199999995529651641845703125;
        float param_3 = 0.119999997317790985107421875;
        float param_4 = dep.x;
        col *= mix(0.62000000476837158203125, 1.0, ss(param_2, param_3, param_4));
    }
    float l = dot(col, float3(0.300000011920928955078125, 0.60000002384185791015625, 0.100000001490116119384765625));
    col = fast::max(mix(float3(l), col, float3(1.08000004291534423828125)), float3(0.0));
    if (i == 6)
    {
        Cam param_5 = c;
        float param_6 = t - (dep.z * 7.0);
        float param_7 = 0.5;
        float param_8 = dep.z * 20.0;
        col += ((((col * lampAt(param_5, param_6, param_7, param_8, v_194, MID, T_BACK, uLight, uLightSmplr)) * 2.0) - col) * dep.y);
    }
    return col * (float3(1.0) + spill);
}

static inline __attribute__((always_inline))
float black(thread const float2& ci, thread const float& t, thread const float& k, thread float& gWait, thread float& gP, constant Params& v_194)
{
    if (((v_194.uRain != 2) || (gP <= 0.0)) || (gP >= 1.0))
    {
        return 0.0;
    }
    float2 param = float2(ci.x, k + 21.0);
    float _2093 = hash(param);
    float len = 3.0 + floor(7.0 * _2093);
    float2 param_1 = float2(ci.x, k + 22.0);
    float _2107 = hash(param_1);
    float v = v_194.uGrid.y * mix(0.0500000007450580596923828125, 0.1599999964237213134765625, _2107);
    float2 param_2 = float2(ci.x + 0.37000000476837158203125, floor(((ci.y - (t * v)) / len) + 512.0));
    float _2127 = hash(param_2);
    float h = _2127;
    float param_3 = gWait - 0.100000001490116119384765625;
    float param_4 = gWait + 0.0199999995529651641845703125;
    float param_5 = gP;
    float param_6 = 0.7200000286102294921875;
    float param_7 = 1.0;
    float param_8 = gP;
    return step(h, (v_194.uBlack * ss(param_3, param_4, param_5)) * (1.0 - ss(param_6, param_7, param_8)));
}

static inline __attribute__((always_inline))
float3 scene(thread const float2& uv, thread float4& rn, thread const bool& first, thread const float& t, thread const float& open, thread float& gWait, thread float& gP, thread float& gBack, thread float& gRain, constant Params& v_194, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK, texture2d<float> uLight, sampler uLightSmplr, texture2d<float> uDepths, sampler uDepthsSmplr, texture2d<float> uPlates, sampler uPlatesSmplr, thread float4& gl_FragCoord)
{
    float _3465;
    if ((v_194.uRain > 0) && (!first))
    {
        _3465 = rn.x;
    }
    else
    {
        _3465 = -1.0;
    }
    float param = t;
    float param_1 = _3465;
    Cam c = camera(param, param_1, v_194, MID, TURN);
    if (first)
    {
        Cam param_2 = c;
        float param_3 = t;
        Cam _3483 = riding(param_2, param_3, v_194, MID, TURN, T_BACK);
        c = _3483;
    }
    float2 v = uv + c.off;
    float cr = cos(c.roll);
    float sr = sin(c.roll);
    float2 w = float2((v.x * cr) - (v.y * sr), (v.x * sr) + (v.y * cr)) / float2(c.s);
    float3 f = -float3(cos(c.az) * cos(c.el), sin(c.el), sin(c.az) * cos(c.el));
    float3 r = float3(sin(c.az), 0.0, -cos(c.az));
    float3 u = cross(r, f);
    float3 T = float3(0.0, 1.0, 0.0);
    float3 ro = T - (f * c.dist);
    float3 rd = fast::normalize(((f * c.dist) + (r * w.x)) + (u * w.y));
    float _3583;
    if (t < T_BACK)
    {
        bool _3591;
        if (true)
        {
            _3591 = v_194.uIntro == 0;
        }
        else
        {
            _3591 = true;
        }
        float _3592;
        if (_3591)
        {
            float param_4 = ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125) + 0.60000002384185791015625;
            float param_5 = ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125) + 2.2999999523162841796875;
            float param_6 = t;
            _3592 = ss(param_4, param_5, param_6);
        }
        else
        {
            float param_7 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) - 1.14999997615814208984375;
            float param_8 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) + 0.20000000298023223876953125;
            float param_9 = t;
            _3592 = ss(param_7, param_8, param_9);
        }
        _3583 = _3592;
    }
    else
    {
        float param_10 = T_BACK;
        float param_11 = T_BACK + 2.599999904632568359375;
        float param_12 = t;
        _3583 = 1.0 - ss(param_10, param_11, param_12);
    }
    float on = _3583;
    float _3643;
    if (t < T_BACK)
    {
        _3643 = on;
    }
    else
    {
        float param_13 = T_BACK + 1.0;
        float param_14 = T_BACK + 3.400000095367431640625;
        float param_15 = t;
        _3643 = 1.0 - ss(param_13, param_14, param_15);
    }
    float led = _3643;
    Cam param_16 = c;
    float param_17 = t;
    float param_18 = 0.449999988079071044921875;
    float param_19 = 0.0;
    float3 lamp = lampAt(param_16, param_17, param_18, param_19, v_194, MID, T_BACK, uLight, uLightSmplr) * on;
    float d = c.dist - 7.0;
    float m = 0.0;
    bool hit = false;
    float3 col = float3(0.0);
    float near = fast::min(abs(w.x), 9.0);
    for (int i = 0; i < 90; i++)
    {
        float3 param_20 = ro + (rd * d);
        float2 h = lantern(param_20);
        if (h.x < 0.006000000052154064178466796875)
        {
            hit = true;
            m = h.y;
            break;
        }
        d += (h.x * 0.920000016689300537109375);
        if (d > (c.dist + 9.0))
        {
            break;
        }
    }
    if (hit)
    {
        float3 p = ro + (rd * d);
        float2 e = float2(0.006000000052154064178466796875, 0.0);
        float3 param_21 = p + e.xyy;
        float3 param_22 = p - e.xyy;
        float3 param_23 = p + e.yxy;
        float3 param_24 = p - e.yxy;
        float3 param_25 = p + e.yyx;
        float3 param_26 = p - e.yyx;
        float3 n = fast::normalize(float3(lantern(param_21).x - lantern(param_22).x, lantern(param_23).x - lantern(param_24).x, lantern(param_25).x - lantern(param_26).x));
        if (m > 2.5)
        {
            float2 g = float2x2(float2(0.800000011920928955078125, 0.60000002384185791015625), float2(-0.60000002384185791015625, 0.800000011920928955078125)) * p.xz;
            float2 a = abs(g);
            float2 q = fract(g * float2(7.0, 6.0)) - float2(0.5);
            bool _3805 = a.x < 0.4000000059604644775390625;
            bool _3811;
            if (_3805)
            {
                _3811 = a.y < 0.300000011920928955078125;
            }
            else
            {
                _3811 = _3805;
            }
            float _3812;
            if (_3811)
            {
                float param_27 = 0.4199999868869781494140625;
                float param_28 = 0.119999997317790985107421875;
                float param_29 = length(q);
                _3812 = 0.37999999523162841796875 + (0.75 * ss(param_27, param_28, param_29));
            }
            else
            {
                _3812 = 0.1599999964237213134765625;
            }
            float dots = _3812;
            col = ((float3(1.0, 0.980000019073486328125, 0.920000016689300537109375) * dots) * led) * ((n.y < 0.0) ? 1.0 : 0.20000000298023223876953125);
        }
        else
        {
            if (m > 1.5)
            {
                float y = (p.y - 0.300000011920928955078125) / 1.440000057220458984375;
                float side = floor((precise::atan2(p.z, p.x) / 1.0471975803375244140625) + 0.5);
                float2 param_30 = p.xz;
                float2 h_1 = hexFold(param_30);
                Cam param_31 = c;
                float param_32 = t;
                float param_33 = fast::clamp(y, 0.0, 1.0);
                float param_34 = side;
                float3 l = lampAt(param_31, param_32, param_33, param_34, v_194, MID, T_BACK, uLight, uLightSmplr);
                float param_35 = p.y;
                float g_1 = 0.60000002384185791015625 + ((0.5 * exp(((-3.0) * (y - 0.449999988079071044921875)) * (y - 0.449999988079071044921875))) * (1.0 - (0.5 * pow(abs(h_1.y) / (glassR(param_35) * 0.5), 2.0))));
                g_1 *= (0.7799999713897705078125 + (0.2199999988079071044921875 * fast::max(dot(n, -rd), 0.0)));
                col = ((l * g_1) + float3((((0.1599999964237213134765625 * g_1) * g_1) * g_1) * dot(l, float3(0.4000000059604644775390625)))) * on;
            }
            else
            {
                float3 L = float3(0.0, 0.89999997615814208984375, 0.0) - p;
                float l2 = dot(L, L);
                float dif = fast::max(dot(n, fast::normalize(L)), 0.0) / (0.3499999940395355224609375 + (l2 * 0.300000011920928955078125));
                float rim = pow(1.0 - fast::max(dot(n, -rd), 0.0), 2.5);
                col = (float3(0.0500000007450580596923828125, 0.070000000298023223876953125, 0.0949999988079071044921875) * (0.5 + (0.60000002384185791015625 * fast::max(dot(n, float3(-0.464990556240081787109375, 0.81373345851898193359375, 0.348742902278900146484375)), 0.0)))) + (float3(0.070000000298023223876953125, 0.100000001490116119384765625, 0.14000000059604644775390625) * rim);
                col += ((lamp * dif) * 0.75);
                bool _3970 = p.y < 0.319999992847442626953125;
                bool _3977;
                if (_3970)
                {
                    _3977 = length(p.xz) < 0.800000011920928955078125;
                }
                else
                {
                    _3977 = _3970;
                }
                if (_3977)
                {
                    float param_36 = 0.300000011920928955078125;
                    float param_37 = -0.0500000007450580596923828125;
                    float param_38 = p.y;
                    col += (((float3(0.800000011920928955078125, 0.819999992847442626953125, 0.800000011920928955078125) * led) * 0.300000011920928955078125) * ss(param_36, param_37, param_38));
                }
                bool _3995 = first && true;
                bool _4001;
                if (_3995)
                {
                    _4001 = v_194.uIntro == 0;
                }
                else
                {
                    _4001 = _3995;
                }
                bool _4016;
                if (_4001)
                {
                    bool _4007 = length(p.xz) > 1.25;
                    bool _4015;
                    if (!_4007)
                    {
                        _4015 = p.y > 2.7000000476837158203125;
                    }
                    else
                    {
                        _4015 = _4007;
                    }
                    _4016 = _4015;
                }
                else
                {
                    _4016 = _4001;
                }
                col *= (_4016 ? gBack : open);
            }
        }
    }
    else
    {
        if (open > 0.0)
        {
            float3 spill = (lamp * 0.3499999940395355224609375) * exp((-dot(w, w)) * 0.070000000298023223876953125);
            int n_1 = min((c.i + 1), 13);
            float _4044;
            if (first)
            {
                _4044 = 0.0;
            }
            else
            {
                bool _4050 = v_194.uRain > 0;
                bool _4056;
                if (_4050)
                {
                    _4056 = c.i < 13;
                }
                else
                {
                    _4056 = _4050;
                }
                float _4057;
                if (_4056)
                {
                    _4057 = gBack;
                }
                else
                {
                    _4057 = c.b;
                }
                _4044 = _4057;
            }
            float mk = _4044;
            bool two = (v_194.uRain > 0) && (!first);
            if (mk < 1.0)
            {
                float _4079;
                if (first)
                {
                    _4079 = 0.0;
                }
                else
                {
                    _4079 = 2.0 * rn.y;
                }
                float param_39 = t;
                float param_40 = two ? 0.0 : (-1.0);
                int param_41 = c.i;
                float2 param_42 = uv + float2(0.0, _4079);
                Cam param_43 = camera(param_39, param_40, v_194, MID, TURN);
                float param_44 = t;
                float3 param_45 = spill;
                float _4109;
                if (first)
                {
                    _4109 = 1.0 - (0.800000011920928955078125 * rn.z);
                }
                else
                {
                    _4109 = 1.0;
                }
                col += ((plate(param_41, param_42, param_43, param_44, param_45, v_194, MID, T_BACK, uLight, uLightSmplr, uDepths, uDepthsSmplr, uPlates, uPlatesSmplr) * (1.0 - mk)) * _4109);
            }
            if (mk > 0.0)
            {
                float param_46 = t;
                float param_47 = two ? 1.0 : (-1.0);
                int param_48 = n_1;
                float2 param_49 = uv;
                Cam param_50 = camera(param_46, param_47, v_194, MID, TURN);
                float param_51 = t;
                float3 param_52 = spill;
                col += ((plate(param_48, param_49, param_50, param_51, param_52, v_194, MID, T_BACK, uLight, uLightSmplr, uDepths, uDepthsSmplr, uPlates, uPlatesSmplr) * mk) * (1.0 - (0.800000011920928955078125 * rn.z)));
            }
            col *= (first ? gBack : open);
        }
    }
    float g0 = length(w * float2(1.0, 0.85000002384185791015625));
    float g1 = length(w + float2(0.0, 0.949999988079071044921875 * cos(c.el)));
    col += (lamp * (0.17000000178813934326171875 * exp((-g0) * 0.949999988079071044921875)));
    col += (((float3(0.89999997615814208984375, 0.949999988079071044921875, 1.0) * led) * 0.17000000178813934326171875) * exp((-g1) * 2.2000000476837158203125));
    float _4193;
    if (hit)
    {
        _4193 = 0.0;
    }
    else
    {
        float _4212;
        if (first)
        {
            _4212 = 91.0;
        }
        else
        {
            _4212 = float(c.i) * 7.0;
        }
        float2 param_53 = floor(float2(gl_FragCoord.x / 2.0, v_194.uGrid.y - (gl_FragCoord.y / 4.0)));
        float param_54 = t;
        float param_55 = _4212;
        _4193 = black(param_53, param_54, param_55, gWait, gP, v_194);
    }
    float bl = _4193;
    col *= (1.0 - bl);
    rn.z *= (1.0 - bl);
    if ((rn.z + rn.w) > 0.0)
    {
        Cam param_56 = c;
        float param_57 = t;
        float param_58 = 0.5;
        float param_59 = 0.0;
        float3 l_1 = lampAt(param_56, param_57, param_58, param_59, v_194, MID, T_BACK, uLight, uLightSmplr) + float3(0.02999999932944774627685546875, 0.070000000298023223876953125, 0.0500000007450580596923828125);
        l_1 /= float3(fast::max(l_1.x, fast::max(l_1.y, l_1.z)));
        if (first)
        {
            float param_60 = t;
            float param_61 = 0.0;
            float param_62 = 0.25;
            float param_63 = firstRain(param_60, v_194);
            l_1 = mix(float3(1.0, 0.819999992847442626953125, 0.519999980926513671875), l_1, float3(ss(param_61, param_62, param_63)));
        }
        float _4284;
        if (hit)
        {
            _4284 = (m > 1.5) ? 0.25 : 0.60000002384185791015625;
        }
        else
        {
            _4284 = 1.0;
        }
        float a_1 = _4284;
        if (hit && (m > 1.5))
        {
            col *= (1.0 - (0.60000002384185791015625 * rn.z));
        }
        col += (((((l_1 * rn.z) * 0.62000000476837158203125) + ((mix(l_1, float3(1.0), float3(0.60000002384185791015625)) * rn.w) * 0.550000011920928955078125)) * a_1) * (first ? 1.0 : open));
        gRain = fast::max(gRain, fast::max(rn.z, rn.w));
    }
    return col;
}

fragment sceneMain_out sceneMain(constant Params& v_194 [[buffer(15)]], texture2d<float> uPlates [[texture(0)]], texture2d<float> uDepths [[texture(1)]], texture2d<float> uLight [[texture(2)]], sampler uPlatesSmplr [[sampler(0)]], sampler uDepthsSmplr [[sampler(1)]], sampler uLightSmplr [[sampler(2)]], float4 gl_FragCoord [[position]])
{
    sceneMain_out out = {};
    float gWait = 0.0;
    float gP = 0.0;
    float gBack = 0.0;
    float gRain = 0.0;
    float2 cell = float2(gl_FragCoord.x / 2.0, v_194.uGrid.y - (gl_FragCoord.y / 4.0));
    float2 ci = floor(cell);
    float T_LEN;
    spvUnsafeArray<float, 14> MID;
    spvUnsafeArray<float, 14> TURN;
    float T_BACK;
    setup(v_194, T_LEN, MID, TURN, T_BACK);
    float t = cycleT(v_194, T_LEN);
    float3 col = float3(0.0);
    float param = t;
    float2 sp = spotPos(param, v_194, T_LEN, MID, TURN, T_BACK);
    float l = length((cell - sp) * float2(1.0, 2.0)) / v_194.uGrid.x;
    float param_1 = t;
    float fp = firstRain(param_1, v_194);
    bool first = (fp > 0.0) && (fp < 1.0);
    bool _4380 = first && true;
    bool _4386;
    if (_4380)
    {
        _4386 = v_194.uIntro == 0;
    }
    else
    {
        _4386 = _4380;
    }
    bool early = _4386;
    bool _4394;
    if (first)
    {
        _4394 = v_194.uIntro == 1;
    }
    else
    {
        _4394 = first;
    }
    float4 _4395;
    if (_4394)
    {
        float param_2 = (v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0;
        float2 param_3 = ci;
        float param_4 = fp;
        float param_5 = 91.0;
        float param_6 = t;
        Cam param_7 = camera(param_2, v_194, MID, TURN);
        float4 _4412 = rainAt(param_3, param_4, param_5, param_6, param_7, gWait, gP, gBack, v_194);
        _4395 = _4412;
    }
    else
    {
        _4395 = float4(0.0);
    }
    float4 rn = _4395;
    float param_8 = ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125) - 0.300000011920928955078125;
    float param_9 = ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125) + 0.89999997615814208984375;
    float param_10 = t;
    float param_11 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) - 0.5;
    float param_12 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) + 0.89999997615814208984375;
    float param_13 = t;
    float fly = ss(param_8, param_9, param_10) * (1.0 - ss(param_11, param_12, param_13));
    float param_14 = T_BACK - 0.20000000298023223876953125;
    float param_15 = T_BACK + 2.400000095367431640625;
    float param_16 = t;
    float param_17 = T_LEN - 2.2000000476837158203125;
    float param_18 = T_LEN - 0.300000011920928955078125;
    float param_19 = t;
    float back = ss(param_14, param_15, param_16) * (1.0 - ss(param_17, param_18, param_19));
    if ((v_194.uIntro != 1) && (t < T_BACK))
    {
        float param_20 = 0.20000000298023223876953125;
        float param_21 = 1.60000002384185791015625;
        float param_22 = t;
        float param_23 = 1.60000002384185791015625;
        float param_24 = 4.0;
        float param_25 = t;
        float param_26 = ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125) - 3.0;
        float param_27 = ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125) + 0.300000011920928955078125;
        float param_28 = t;
        float param_29 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) - 0.5;
        float param_30 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) + 0.89999997615814208984375;
        float param_31 = t;
        fly = (ss(param_20, param_21, param_22) * mix(1.0, 0.4199999868869781494140625, ss(param_23, param_24, param_25) * (1.0 - ss(param_26, param_27, param_28)))) * (1.0 - ss(param_29, param_30, param_31));
    }
    if (((v_194.uIntro == 0) && true) && (t < T_BACK))
    {
        float param_32 = 0.20000000298023223876953125;
        float param_33 = 1.60000002384185791015625;
        float param_34 = t;
        float param_35 = 1.60000002384185791015625;
        float param_36 = 4.0;
        float param_37 = t;
        float param_38 = (v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125;
        float param_39 = ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125) + 1.5;
        float param_40 = t;
        float param_41 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) - 0.5;
        float param_42 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) + 0.89999997615814208984375;
        float param_43 = t;
        fly = (ss(param_32, param_33, param_34) * mix(mix(1.0, 0.800000011920928955078125, ss(param_35, param_36, param_37)), 1.14999997615814208984375, ss(param_38, param_39, param_40))) * (1.0 - ss(param_41, param_42, param_43));
    }
    if ((v_194.uIntro == 2) && (t < T_BACK))
    {
        float param_44 = t;
        float param_45 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) - 0.5;
        float param_46 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) + 0.89999997615814208984375;
        float param_47 = t;
        fly = logoLit(param_44, v_194, T_BACK) * (1.0 - ss(param_45, param_46, param_47));
    }
    float e = t - T_BACK;
    bool over = true && (e > 0.0);
    float _4618;
    if (true)
    {
        float param_48 = (T_LEN - 3.2000000476837158203125) - 2.0;
        float param_49 = (T_LEN - 2.0) - 2.0;
        float param_50 = t;
        _4618 = ss(param_48, param_49, param_50);
    }
    else
    {
        _4618 = 0.0;
    }
    float home = _4618;
    if (over)
    {
        float param_51 = 4.599999904632568359375;
        float param_52 = 6.599999904632568359375;
        float param_53 = e;
        back *= mix(mix(1.0, 0.5, ss(param_51, param_52, param_53)), 0.85000002384185791015625, home);
    }
    float _4656;
    if ((v_194.uIntro == 1) && (t < 5.599999904632568359375))
    {
        float param_54 = 0.25;
        float param_55 = 1.5;
        float param_56 = t;
        float param_57 = 2.400000095367431640625;
        float param_58 = 5.400000095367431640625;
        float param_59 = t;
        _4656 = ss(param_54, param_55, param_56) * (1.0 - ss(param_57, param_58, param_59));
    }
    else
    {
        _4656 = 0.0;
    }
    float birth = _4656;
    float param_60 = t;
    Cam param_61 = camera(param_60, v_194, MID, TURN);
    float param_62 = t;
    Cam _4680 = riding(param_61, param_62, v_194, MID, TURN, T_BACK);
    Cam cm = _4680;
    float2 uv = ((cell - (v_194.uGrid * 0.5)) * float2(1.0, -2.0)) / float2(v_194.uGrid.y);
    if (birth > 0.0)
    {
        float param_63 = 0.20000000298023223876953125;
        float param_64 = 3.2000000476837158203125;
        float param_65 = t;
        float q = l / mix(0.006000000052154064178466796875, 0.070000000298023223876953125, ss(param_63, param_64, param_65));
        col += ((float3(1.0, 0.819999992847442626953125, 0.519999980926513671875) * (exp(((-q) * q) * 1.2999999523162841796875) + (0.1599999964237213134765625 * exp((-q) * 0.89999997615814208984375)))) * birth);
    }
    if ((fly + back) > 0.0)
    {
        float param_66 = (v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125;
        float param_67 = ((v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0) - 0.4000000059604644775390625;
        float param_68 = t;
        float k = ss(param_66, param_67, param_68);
        float3 _4749;
        if (t < T_BACK)
        {
            Cam param_69 = cm;
            float param_70 = (v_194.uIntro == 0) ? 10.30000019073486328125 : 13.0;
            float param_71 = 0.5;
            float param_72 = 0.0;
            _4749 = mix(float3(1.0, 0.819999992847442626953125, 0.519999980926513671875), lampAt(param_69, param_70, param_71, param_72, v_194, MID, T_BACK, uLight, uLightSmplr), float3(k * k));
        }
        else
        {
            float param_73 = T_BACK + 1.0;
            float param_74 = T_LEN - 2.0;
            float param_75 = t;
            _4749 = mix(float3(1.0, 0.980000019073486328125, 0.920000016689300537109375), float3(1.0, 0.819999992847442626953125, 0.519999980926513671875), float3(ss(param_73, param_74, param_75)));
        }
        float3 tint = _4749;
        float lamp = ((cm.s * v_194.uGrid.y) / v_194.uGrid.x) * 0.5;
        float _4794;
        if (t < T_BACK)
        {
            float _4800;
            if (v_194.uIntro == 2)
            {
                float param_76 = ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125) - 1.89999997615814208984375;
                float param_77 = ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125) - 0.300000011920928955078125;
                float param_78 = t;
                _4800 = mix(0.006000000052154064178466796875, 0.0419999994337558746337890625, ss(param_76, param_77, param_78));
            }
            else
            {
                float _4824;
                if (v_194.uIntro == 0)
                {
                    float param_79 = 2.599999904632568359375;
                    float param_80 = 5.0;
                    float param_81 = t;
                    float param_82 = 0.100000001490116119384765625;
                    float param_83 = 2.7999999523162841796875;
                    float param_84 = t;
                    _4824 = mix(0.006000000052154064178466796875, mix(0.061999998986721038818359375, 0.034000001847743988037109375, 1.0 * ss(param_79, param_80, param_81)), ss(param_82, param_83, param_84));
                }
                else
                {
                    _4824 = 0.061999998986721038818359375;
                }
                _4800 = _4824;
            }
            _4794 = mix(_4800, lamp * 0.949999988079071044921875, k);
        }
        else
        {
            float param_85 = T_BACK;
            float param_86 = T_LEN - 1.0;
            float param_87 = t;
            _4794 = mix(lamp * 0.85000002384185791015625, 0.0199999995529651641845703125, ss(param_85, param_86, param_87));
        }
        float rad = _4794;
        if (over)
        {
            float param_88 = 0.0;
            float param_89 = 4.0;
            float param_90 = e;
            float param_91 = 4.0;
            float param_92 = 7.0;
            float param_93 = e;
            float param_94 = T_LEN - 2.400000095367431640625;
            float param_95 = T_LEN - 0.300000011920928955078125;
            float param_96 = t;
            rad = mix(mix(lamp * 0.85000002384185791015625, 0.02199999988079071044921875, ss(param_88, param_89, param_90)), mix(0.054999999701976776123046875, 0.034000001847743988037109375, home), ss(param_91, param_92, param_93)) * mix(1.0, 0.3499999940395355224609375, ss(param_94, param_95, param_96));
            float param_97 = 1.0;
            float param_98 = 4.0;
            float param_99 = e;
            tint = mix(float3(1.0, 0.980000019073486328125, 0.920000016689300537109375), float3(1.0, 0.819999992847442626953125, 0.519999980926513671875), float3(ss(param_97, param_98, param_99)));
        }
        float q_1 = l / rad;
        col += ((tint * ((exp(((-q_1) * q_1) * 1.2999999523162841796875) * 1.0) + (0.1599999964237213134765625 * exp((-q_1) * 0.89999997615814208984375)))) * (fly + back));
    }
    bool _4926 = fp > 0.0;
    bool _4934;
    if (_4926)
    {
        _4934 = t < (T_BACK + 4.5);
    }
    else
    {
        _4934 = _4926;
    }
    if (_4934)
    {
        float far = length(uv + cm.off);
        float open = 1.0;
        bool _4950;
        if (first)
        {
            _4950 = v_194.uIntro == 1;
        }
        else
        {
            _4950 = first;
        }
        if (_4950)
        {
            open = rn.x;
        }
        bool _4961;
        if (first)
        {
            _4961 = v_194.uIntro != 1;
        }
        else
        {
            _4961 = first;
        }
        if (_4961)
        {
            float param_100 = 0.0;
            float param_101 = 1.0;
            float param_102 = (((t - ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125)) - 0.300000011920928955078125) / 1.7000000476837158203125) - fast::max(far - cm.s, 0.0);
            open = ss(param_100, param_101, param_102);
            float param_103 = 0.0;
            float param_104 = 1.0;
            float param_105 = (((t - ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125)) - 1.10000002384185791015625) / 3.599999904632568359375) - (fast::max(far - 0.20000000298023223876953125, 0.0) * 0.5);
            gBack = ss(param_103, param_104, param_105);
            if (early)
            {
                float rest = (t - ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125)) - 2.2000000476837158203125;
                float param_106 = 1.25;
                float param_107 = 1.5;
                float param_108 = far / cm.s;
                float body = 1.0 - ss(param_106, param_107, param_108);
                float2 param_109 = (ci * float2(0.0350000001490116119384765625, 0.070000000298023223876953125)) + float2(3.0);
                float2 param_110 = ci + float2(5.0);
                float _5037 = hash(param_110);
                float param_111 = 0.0;
                float param_112 = 1.0;
                float param_113 = (((rest - (0.89999997615814208984375 * far)) - (0.5 * _noise(param_109))) - (1.10000002384185791015625 * _5037)) / 1.2000000476837158203125;
                gBack = ss(param_111, param_112, param_113);
                float param_114 = 0.300000011920928955078125;
                float param_115 = 1.89999997615814208984375;
                float param_116 = t - ((v_194.uIntro == 0) ? 7.599999904632568359375 : 10.30000019073486328125);
                open = fast::max(fast::max(body * ss(param_114, param_115, param_116), gBack), 9.9999997473787516355514526367188e-05);
            }
        }
        if (t > (T_BACK - 5.0))
        {
            float param_117 = 0.0;
            float param_118 = 1.0;
            float param_119 = (1.0 + (((T_BACK - 1.60000002384185791015625) - t) / 2.599999904632568359375)) + ((1.60000002384185791015625 - far) * 0.550000011920928955078125);
            open = ss(param_117, param_118, param_119);
        }
        bool _5082 = !first;
        bool _5088;
        if (_5082)
        {
            _5088 = v_194.uRain > 0;
        }
        else
        {
            _5088 = _5082;
        }
        bool _5094;
        if (_5088)
        {
            _5094 = cm.i < 13;
        }
        else
        {
            _5094 = _5088;
        }
        if (_5094)
        {
            float param_120 = mix(MID[cm.i], MID[cm.i + 1], 0.23999999463558197021484375);
            float param_121 = 0.0;
            float2 param_122 = ci;
            float param_123 = fast::clamp((cm.x - 0.17000000178813934326171875) / 0.7200000286102294921875, 0.0, 1.0);
            float param_124 = float(cm.i) * 7.0;
            float param_125 = t;
            Cam param_126 = camera(param_120, param_121, v_194, MID, TURN);
            float4 _5126 = rainAt(param_122, param_123, param_124, param_125, param_126, gWait, gP, gBack, v_194);
            rn = _5126;
        }
        float2 param_127 = uv;
        float4 param_128 = rn;
        bool param_129 = first;
        float param_130 = t;
        float param_131 = open;
        float3 _5137 = scene(param_127, param_128, param_129, param_130, param_131, gWait, gP, gBack, gRain, v_194, MID, TURN, T_BACK, uLight, uLightSmplr, uDepths, uDepthsSmplr, uPlates, uPlatesSmplr, gl_FragCoord);
        col += _5137;
    }
    out.frag = float4(fast::clamp(col, float3(0.0), float3(1.0)), gRain);
    return out;
}


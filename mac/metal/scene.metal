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

constant spvUnsafeArray<float4, 14> _358 = spvUnsafeArray<float4, 14>({ float4(229.8000030517578125, -20.700000762939453125, -0.0, 23.700000762939453125), float4(287.29998779296875, -20.1000003814697265625, 1.2999999523162841796875, 16.700000762939453125), float4(224.600006103515625, -14.8999996185302734375, 1.10000002384185791015625, 28.200000762939453125), float4(187.899993896484375, -25.799999237060546875, -0.699999988079071044921875, 16.799999237060546875), float4(177.600006103515625, -16.700000762939453125, 0.20000000298023223876953125, 17.299999237060546875), float4(126.5, -19.8999996185302734375, 0.800000011920928955078125, 26.6000003814697265625), float4(86.8000030517578125, -10.0, -1.2999999523162841796875, 14.8999996185302734375), float4(68.90000152587890625, -12.80000019073486328125, -0.89999997615814208984375, 16.3999996185302734375), float4(52.59999847412109375, -35.5, 2.2999999523162841796875, 16.8999996185302734375), float4(36.799999237060546875, -51.299999237060546875, 1.5, 15.1000003814697265625), float4(60.40000152587890625, -36.09999847412109375, -0.60000002384185791015625, 17.5), float4(77.8000030517578125, -13.19999980926513671875, 0.60000002384185791015625, 16.700000762939453125), float4(183.399993896484375, -16.5, -1.60000002384185791015625, 17.700000762939453125), float4(210.1999969482421875, -10.69999980926513671875, -0.89999997615814208984375, 15.69999980926513671875) });
constant spvUnsafeArray<float3, 14> _495 = spvUnsafeArray<float3, 14>({ float3(1120.0, 650.0, 470.0), float3(1270.0, 840.0, 600.0), float3(1250.0, 740.0, 540.0), float3(1200.0, 740.0, 560.0), float3(1240.0, 720.0, 470.0), float3(1180.0, 730.0, 520.0), float3(1225.0, 830.0, 620.0), float3(1090.0, 720.0, 570.0), float3(1120.0, 890.0, 560.0), float3(1190.0, 880.0, 500.0), float3(1180.0, 690.0, 625.0), float3(1230.0, 810.0, 520.0), float3(1250.0, 720.0, 570.0), float3(1200.0, 810.0, 560.0) });
constant spvUnsafeArray<float3, 14> _732 = spvUnsafeArray<float3, 14>({ float3(890.9000244140625, 658.20001220703125, 172.8000030517578125), float3(1060.5, 907.9000244140625, 160.1999969482421875), float3(1191.5, 767.70001220703125, 162.8000030517578125), float3(1170.5, 760.5999755859375, 202.600006103515625), float3(1189.5999755859375, 702.29998779296875, 181.8000030517578125), float3(1037.300048828125, 734.79998779296875, 152.399993896484375), float3(1540.699951171875, 605.0999755859375, 90.3000030517578125), float3(1339.5, 863.29998779296875, 152.0), float3(938.9000244140625, 948.9000244140625, 203.899993896484375), float3(1113.0999755859375, 924.9000244140625, 175.0), float3(1394.5, 709.4000244140625, 268.79998779296875), float3(1170.800048828125, 817.29998779296875, 170.899993896484375), float3(1197.0, 773.5, 206.1999969482421875), float3(1086.9000244140625, 871.70001220703125, 170.899993896484375) });
constant spvUnsafeArray<float2, 14> _1850 = spvUnsafeArray<float2, 14>({ float2(30.0, 43.40000152587890625), float2(83.0, 92.0), float2(101.40000152587890625, 102.1999969482421875), float2(0.5, 5.0), float2(16.0, 29.0), float2(6.599999904632568359375, 15.3999996185302734375), float2(88.59999847412109375, 100.40000152587890625), float2(61.0, 76.0), float2(80.0, 91.59999847412109375), float2(101.40000152587890625, 102.1999969482421875), float2(27.0, 43.0), float2(45.0, 60.0), float2(101.40000152587890625, 102.1999969482421875), float2(29.0, 42.0) });
constant spvUnsafeArray<float, 14> _3001 = spvUnsafeArray<float, 14>({ 1.0, 1.5, 0.949999988079071044921875, 1.60000002384185791015625, 1.35000002384185791015625, 1.35000002384185791015625, 1.85000002384185791015625, 1.10000002384185791015625, 1.14999997615814208984375, 0.949999988079071044921875, 1.89999997615814208984375, 1.89999997615814208984375, 1.10000002384185791015625, 1.25 });

struct sceneMain_out
{
    float4 frag [[color(0)]];
};

static inline __attribute__((always_inline))
void setup(constant Params& v_178, thread float& T_LEN, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    MID[0] = 23.5;
    float before = 0.0;
    float _400;
    float _412;
    for (int i = 0; i < 14; i++)
    {
        float v = before;
        if (i < 13)
        {
            float d = _358[v_178.uOrder[i + 1].x].x - _358[v_178.uOrder[i].x].x;
            float len = fast::max(17.0, 16.0 + (0.070000000298023223876953125 * abs(d)));
            MID[i + 1] = MID[i] + len;
            v = d / len;
        }
        if (i == 0)
        {
            _400 = sign(v);
        }
        else
        {
            _400 = sign(before);
        }
        float dir = _400;
        if (i == 0)
        {
            _412 = abs(v);
        }
        else
        {
            _412 = fast::min(abs(v), abs(before));
        }
        float m = _412;
        TURN[i] = dir * fast::clamp(m, 0.449999988079071044921875, 1.25);
        before = v;
    }
    T_BACK = MID[13] + 5.0;
    T_LEN = (T_BACK + 9.0) + 5.0;
}

static inline __attribute__((always_inline))
float cycleT(constant Params& v_178, thread float& T_LEN)
{
    return mod(v_178.uTime, T_LEN);
}

static inline __attribute__((always_inline))
float ss(thread const float& a, thread const float& b, thread const float& x)
{
    return smoothstep(a, b, x);
}

static inline __attribute__((always_inline))
float logoRide(thread const float& t)
{
    return fast::clamp((t - 0.800000011920928955078125) / 13.1000003814697265625, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float logoSize(thread const float& t, constant Params& v_178, thread float& T_BACK)
{
    if (true && (t > T_BACK))
    {
        return 0.89999997615814208984375 + (0.007000000216066837310791015625 * (t - T_BACK));
    }
    float param = t;
    float v = logoRide(param);
    if (v_178.uIntro == 0)
    {
        return 0.819999992847442626953125 * exp(0.4199999868869781494140625 * v);
    }
    return 0.579999983310699462890625 * exp(3.2999999523162841796875 * ((0.25 * v) + (((0.75 * v) * v) * v)));
}

static inline __attribute__((always_inline))
float viewH(thread const int& i, constant Params& v_178)
{
    float a = v_178.uRes.x / v_178.uRes.y;
    return _495[i].z * fast::min(1.0, 1.77779996395111083984375 / a);
}

static inline __attribute__((always_inline))
float push(thread const float& d)
{
    return 1.0 - (0.00650000013411045074462890625 * fast::clamp(d, -20.0, 20.0));
}

static inline __attribute__((always_inline))
float tall(constant Params& v_178)
{
    return fast::min(1.0, (v_178.uRes.x / v_178.uRes.y) / 1.2000000476837158203125);
}

static inline __attribute__((always_inline))
Cam camera(thread const float& t, thread const float& side, constant Params& v_178, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN)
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
    int a = v_178.uOrder[i].x;
    int b = v_178.uOrder[n].x;
    float _563;
    if (n > i)
    {
        _563 = fast::clamp((t - MID[i]) / (MID[n] - MID[i]), 0.0, 1.0);
    }
    else
    {
        _563 = 0.0;
    }
    float x = _563;
    float param = 0.2199999988079071044921875;
    float param_1 = 0.7799999713897705078125;
    float param_2 = x;
    float k = ss(param, param_1, param_2);
    k = mix(k, (k * k) * (3.0 - (2.0 * k)), 0.25);
    float da = t - MID[i];
    float db = t - MID[n];
    float4 A = _358[a] + float4(TURN[i] * da, (-1.0499999523162841796875) * sin(da * 0.20999999344348907470703125), 0.0, 0.0);
    float4 B = _358[b] + float4(TURN[n] * db, (-1.0499999523162841796875) * sin(db * 0.20999999344348907470703125), 0.0, 0.0);
    float4 p = mix(A, B, float4((side < 0.0) ? k : side));
    int param_3 = a;
    float param_4 = da;
    float ha = viewH(param_3, v_178) * push(param_4);
    int param_5 = b;
    float param_6 = db;
    float hb = viewH(param_5, v_178) * push(param_6);
    float2 oa = float2(_495[a].x - _732[a].x, _732[a].y - _495[a].y) / float2(ha);
    float2 ob = float2(_495[b].x - _732[b].x, _732[b].y - _495[b].y) / float2(hb);
    oa.x *= tall(v_178);
    ob.x *= tall(v_178);
    float u = fast::max(18.700000762939453125 - t, 0.0);
    p.x -= ((((v_178.uIntro == 0) ? 0.3499999940395355224609375 : 1.89999997615814208984375) * u) * u);
    Cam c;
    c.az = radians(p.x);
    c.el = radians(p.y);
    c.roll = radians(p.z);
    c.dist = p.w;
    c.off = mix(oa, ob, float2(k));
    c.s = exp(mix(log(_732[a].z / ha), log(_732[b].z / hb), k));
    c.i = i;
    c.k = k;
    c.x = x;
    float _858;
    if (side < 0.0)
    {
        float param_7 = 0.319999992847442626953125;
        float param_8 = 0.680000007152557373046875;
        float param_9 = x;
        _858 = ss(param_7, param_8, param_9);
    }
    else
    {
        _858 = side;
    }
    c.b = _858;
    return c;
}

static inline __attribute__((always_inline))
Cam camera(thread const float& t, constant Params& v_178, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN)
{
    float param = t;
    float param_1 = -1.0;
    return camera(param, param_1, v_178, MID, TURN);
}

static inline __attribute__((always_inline))
float2 lampCell(thread const Cam& c, constant Params& v_178)
{
    return (v_178.uGrid * 0.5) + ((float2(-c.off.x, c.off.y * 0.5) * v_178.uGrid.y) * float2(1.0));
}

static inline __attribute__((always_inline))
float2 lastPos(thread const float& t, constant Params& v_178, thread float& T_LEN, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    float e = t - T_BACK;
    float run = 6.47441864013671875;
    float param = (T_LEN - 2.0) - run;
    float param_1 = T_LEN - 2.0;
    float param_2 = t;
    float x = mix(-0.4149999916553497314453125, 0.4550000131130218505859375, ss(param, param_1, param_2));
    float param_3 = t;
    float w = fast::min(v_178.uGrid.x * 0.800000011920928955078125, (v_178.uGrid.y * 1.5) * 2.2727272510528564453125) * logoSize(param_3, v_178, T_BACK);
    float param_4 = -0.4149999916553497314453125;
    float param_5 = -0.2750000059604644775390625;
    float param_6 = x;
    float y = mix(0.14000000059604644775390625, 0.14000000059604644775390625, ss(param_4, param_5, param_6));
    float param_7 = t;
    Cam param_8 = camera(param_7, v_178, MID, TURN);
    float param_9 = 1.7999999523162841796875;
    float param_10 = 5.400000095367431640625;
    float param_11 = e;
    return mix(lampCell(param_8, v_178), (v_178.uGrid * 0.5) + (float2(x, ((y + (0.0199999995529651641845703125 * sin(t * 1.2999999523162841796875))) / 2.2727272510528564453125) * 0.5) * w), float2(ss(param_9, param_10, param_11)));
}

static inline __attribute__((always_inline))
float lampSide(constant Params& v_178, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN)
{
    float param = 14.1000003814697265625;
    Cam param_1 = camera(param, v_178, MID, TURN);
    return (lampCell(param_1, v_178).x > (v_178.uGrid.x * 0.5)) ? 1.0 : (-1.0);
}

static inline __attribute__((always_inline))
float2 lightPos(thread const float& t, constant Params& v_178, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    float param = t;
    float w = fast::min(v_178.uGrid.x * 0.800000011920928955078125, (v_178.uGrid.y * 1.5) * 2.2727272510528564453125) * logoSize(param, v_178, T_BACK);
    float param_1 = 0.20000000298023223876953125;
    float param_2 = 6.599999904632568359375;
    float param_3 = t;
    float x = lampSide(v_178, MID, TURN) * mix(0.36000001430511474609375, -0.5, ss(param_1, param_2, param_3));
    float param_4 = -0.2800000011920928955078125;
    float param_5 = 0.0199999995529651641845703125;
    float param_6 = x;
    float y = mix(0.100000001490116119384765625, 0.100000001490116119384765625, ss(param_4, param_5, param_6));
    float2 a = (v_178.uGrid * 0.5) + (float2(x, ((y + (0.0500000007450580596923828125 * sin((t * 1.0499999523162841796875) - 0.60000002384185791015625))) / 2.2727272510528564453125) * 0.5) * w);
    float param_7 = t;
    Cam param_8 = camera(param_7, v_178, MID, TURN);
    float2 b = lampCell(param_8, v_178);
    float param_9 = 6.0;
    float param_10 = 12.5;
    float param_11 = t;
    return mix(a, b, float2(ss(param_9, param_10, param_11)));
}

static inline __attribute__((always_inline))
float logoTurn(thread const float& t, constant Params& v_178)
{
    float _915;
    if ((v_178.uIntro == 0) || (t > 16.1000003814697265625))
    {
        _915 = 0.0;
    }
    else
    {
        float param = t;
        _915 = 1.08210408687591552734375 * pow(logoRide(param), 2.2999999523162841796875);
    }
    return _915;
}

static inline __attribute__((always_inline))
float2 spotPos(thread const float& t, constant Params& v_178, thread float& T_LEN, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    if (true && (t > T_BACK))
    {
        float param = t;
        return lastPos(param, v_178, T_LEN, MID, TURN, T_BACK);
    }
    if ((v_178.uIntro == 0) && (t < T_BACK))
    {
        float param_1 = t;
        return lightPos(param_1, v_178, MID, TURN, T_BACK);
    }
    float param_2 = t;
    float param_3 = t;
    float w = ((v_178.uGrid.x * 0.37000000476837158203125) * fast::min(logoSize(param_2, v_178, T_BACK), 1.0)) * cos(logoTurn(param_3, v_178));
    float2 a = (v_178.uGrid * 0.5) + float2((-cos((t - 5.0) * 0.800000011920928955078125)) * w, v_178.uGrid.y * (0.0599999986588954925537109375 + (0.070000000298023223876953125 * sin(t * 0.89999997615814208984375))));
    float2 m = v_178.uGrid * 0.5;
    float2 _1214;
    if (t > T_BACK)
    {
        _1214 = m;
    }
    else
    {
        float param_4 = 0.0;
        float param_5 = 3.400000095367431640625;
        float param_6 = t;
        float param_7 = 1.60000002384185791015625;
        float param_8 = 5.19999980926513671875;
        float param_9 = t;
        _1214 = mix((m + ((v_178.uGrid * float2(0.085000000894069671630859375, -0.0599999986588954925537109375)) * (1.0 - ss(param_4, param_5, param_6)))) + float2(0.0, (v_178.uGrid.y * 0.0199999995529651641845703125) * sin(t * 1.2999999523162841796875)), a, float2(ss(param_7, param_8, param_9)));
    }
    a = _1214;
    float param_10 = t;
    Cam c = camera(param_10, v_178, MID, TURN);
    Cam param_11 = c;
    float2 b = lampCell(param_11, v_178);
    float _1267;
    if (t > T_BACK)
    {
        float param_12 = T_BACK + 2.5;
        float param_13 = T_LEN - 1.5;
        float param_14 = t;
        _1267 = 1.0 - ss(param_12, param_13, param_14);
    }
    else
    {
        float param_15 = 11.3999996185302734375;
        float param_16 = 13.69999980926513671875;
        float param_17 = t;
        _1267 = ss(param_15, param_16, param_17);
    }
    float k = _1267;
    return mix(a, b, float2(k)) - float2(0.0, (sin(k * 3.141590118408203125) * v_178.uGrid.y) * 0.0500000007450580596923828125);
}

static inline __attribute__((always_inline))
float firstRain(thread const float& t)
{
    return fast::clamp((t - 11.3999996185302734375) / 8.0, 0.0, 1.0);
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
    float _237 = hash(param);
    float2 param_1 = i + float2(1.0, 0.0);
    float _243 = hash(param_1);
    float2 param_2 = i + float2(0.0, 1.0);
    float _251 = hash(param_2);
    float2 param_3 = i + float2(1.0);
    float _256 = hash(param_3);
    return mix(mix(_237, _243, f.x), mix(_251, _256, f.x), f.y);
}

static inline __attribute__((always_inline))
float4 rain(thread const float2& ci, thread const float& p, thread const float& k, thread const float& t, thread const float2& src, thread const float& rad, thread float& gWait, thread float& gP, thread float& gBack, constant Params& v_178)
{
    gP = p;
    gBack = p;
    if ((p <= 0.0) || (p >= 1.0))
    {
        return float4(p, 0.0, 0.0, 0.0);
    }
    gBack = 0.0;
    float y = (ci.y + 0.5) / v_178.uGrid.y;
    float px = 1.0 / v_178.uGrid.y;
    float2 param = float2(ci.x, k + 3.0);
    float _1336 = hash(param);
    float shift = _1336;
    float open = 0.0;
    float slide = 0.0;
    float glow = 0.0;
    float head = 0.0;
    float2 m = float2(0.5 * px, px);
    float far = length(fast::max(src, v_178.uGrid - src) * m);
    float r = length((ci - src) * m);
    float2 param_1 = ci + float2(k);
    float _1369 = hash(param_1);
    float edge = (_1369 - 0.5) * 0.0350000001490116119384765625;
    float gate = 0.0;
    float wait = 0.0;
    float2 param_2 = (ci + float2(k)) + float2(0.5);
    float _1392 = hash(param_2);
    float2 param_3 = (ci * float2(0.0599999986588954925537109375, 0.119999997317790985107421875)) + float2(k);
    wait = ((0.2700000107288360595703125 + ((0.25 * fast::max(r - rad, 0.0)) / far)) + (0.119999997317790985107421875 * _1392)) + (0.100000001490116119384765625 * _noise(param_3));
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
        float2 at = float2(ci.x, fast::max(top + 0.0500000007450580596923828125, 0.0) * v_178.uGrid.y);
        float2 param_7 = float2(ci.x + (float(j) * 257.0), k + 1.0);
        float _1459 = hash(param_7);
        float h = _1459;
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
        float _1619 = hash(param_15);
        if (_1619 > 0.4199999868869781494140625)
        {
            continue;
        }
        float2 param_16 = h_1 + float2(5.0);
        float _1629 = hash(param_16);
        float2 param_17 = h_1 + float2(8.0);
        float _1636 = hash(param_17);
        float d_1 = (fract(_1629 + (t * mix(0.1599999964237213134765625, 0.3400000035762786865234375, _1636))) * 1.5) - y;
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
float4 rainAt(thread const float2& ci, thread const float& p, thread const float& k, thread const float& t, thread const Cam& from, thread float& gWait, thread float& gP, thread float& gBack, constant Params& v_178)
{
    Cam param = from;
    float2 param_1 = ci;
    float param_2 = p;
    float param_3 = k;
    float param_4 = t;
    float2 param_5 = lampCell(param, v_178);
    float param_6 = from.s * 0.800000011920928955078125;
    float4 _1780 = rain(param_1, param_2, param_3, param_4, param_5, param_6, gWait, gP, gBack, v_178);
    return _1780;
}

static inline __attribute__((always_inline))
float3 rec(thread const int& i, thread const float& t, thread const float& h, constant Params& v_178, thread spvUnsafeArray<float, 14>& MID, thread float& T_BACK, texture2d<float> uLight, sampler uLightSmplr)
{
    float _1786;
    if (i == 0)
    {
        _1786 = 13.1000003814697265625;
    }
    else
    {
        _1786 = mix(MID[i - 1], MID[i], 0.3499999940395355224609375);
    }
    float a = _1786;
    float _1802;
    if (i == 13)
    {
        _1802 = T_BACK;
    }
    else
    {
        _1802 = mix(MID[i], MID[min((i + 1), 13)], 0.680000007152557373046875);
    }
    float b = _1802;
    float2 r = _1850[v_178.uOrder[i].x];
    float v = mix(r.x, r.y, fast::clamp((t - a) / (b - a), 0.0, 1.0));
    return uLight.sample(uLightSmplr, float2((v * 5.0) / 512.0, 0.125 + (0.75 * (1.0 - h))), level(0.0)).xyz;
}

static inline __attribute__((always_inline))
float3 lampAt(thread const Cam& c, thread const float& t, thread const float& h, thread const float& side, constant Params& v_178, thread spvUnsafeArray<float, 14>& MID, thread float& T_BACK, texture2d<float> uLight, sampler uLightSmplr)
{
    int param = c.i;
    float param_1 = t;
    float param_2 = h;
    int param_3 = min((c.i + 1), 13);
    float param_4 = t;
    float param_5 = h;
    float3 l = mix(rec(param, param_1, param_2, v_178, MID, T_BACK, uLight, uLightSmplr), rec(param_3, param_4, param_5, v_178, MID, T_BACK, uLight, uLightSmplr), float3(c.b));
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
    float _2369 = ring(param_11, param_12, param_13, param_14);
    st = fast::min(st, _2369);
    float2 param_15 = q;
    float param_16 = 2.9500000476837158203125;
    float param_17 = 0.10999999940395355224609375;
    float param_18 = 0.0500000007450580596923828125;
    float _2379 = ring(param_15, param_16, param_17, param_18);
    st = fast::min(st, _2379);
    float2 param_19 = q;
    float param_20 = 3.2999999523162841796875;
    float param_21 = 0.119999997317790985107421875;
    float param_22 = 0.02999999932944774627685546875;
    float _2387 = ring(param_19, param_20, param_21, param_22);
    st = fast::min(st, _2387);
    float2 param_23 = q;
    float param_24 = 3.480000019073486328125;
    float param_25 = 0.12999999523162841796875;
    float param_26 = 0.0199999995529651641845703125;
    float _2396 = ring(param_23, param_24, param_25, param_26);
    st = fast::min(st, _2396);
    float2 param_27 = q;
    float param_28 = 3.61999988555908203125;
    float param_29 = 0.119999997317790985107421875;
    float param_30 = 0.0199999995529651641845703125;
    float _2405 = ring(param_27, param_28, param_29, param_30);
    st = fast::min(st, _2405);
    float3 param_31 = p - float3(0.0, 3.900000095367431640625, 0.0);
    float3 param_32 = float3(0.12999999523162841796875, 0.180000007152557373046875, 0.12999999523162841796875);
    st = fast::min(st, box3(param_31, param_32));
    float2 param_33 = q;
    float param_34 = 4.139999866485595703125;
    float param_35 = 0.10999999940395355224609375;
    float param_36 = 0.0199999995529651641845703125;
    float _2425 = ring(param_33, param_34, param_35, param_36);
    st = fast::min(st, _2425);
    st = fast::min(st, length(p - float3(0.0, 4.3299999237060546875, 0.0)) - 0.07500000298023223876953125);
    st = fast::min(st, length(p - float3(-0.439999997615814208984375, 3.900000095367431640625, 0.0)) - 0.07500000298023223876953125);
    float2 a = float2(length(p.zy - float2(0.0, 3.900000095367431640625)), p.x);
    st = fast::min(st, fast::max(a.x - 0.070000000298023223876953125, abs(a.y - 1.2000000476837158203125) - 1.60000002384185791015625));
    float2 param_37 = a;
    float param_38 = 0.300000011920928955078125;
    float param_39 = 0.119999997317790985107421875;
    float param_40 = 0.039999999105930328369140625;
    float _2471 = ring(param_37, param_38, param_39, param_40);
    st = fast::min(st, _2471);
    float2 param_41 = a;
    float param_42 = 0.439999997615814208984375;
    float param_43 = 0.12999999523162841796875;
    float param_44 = 0.0199999995529651641845703125;
    float _2480 = ring(param_41, param_42, param_43, param_44);
    st = fast::min(st, _2480);
    float2 param_45 = a;
    float param_46 = 0.60000002384185791015625;
    float param_47 = 0.10999999940395355224609375;
    float param_48 = 0.0199999995529651641845703125;
    float _2488 = ring(param_45, param_46, param_47, param_48);
    st = fast::min(st, _2488);
    float3 b = p - float3(1.5499999523162841796875, 2.8399999141693115234375, 0.0);
    bool _2498 = b.x > 0.0;
    bool _2504;
    if (_2498)
    {
        _2504 = b.y > 0.0;
    }
    else
    {
        _2504 = _2498;
    }
    if (_2504)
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
    float _2651 = ring(param_69, param_70, param_71, param_72);
    pole = fast::min(pole, _2651);
    float2 param_73 = pq;
    float param_74 = 0.4000000059604644775390625;
    float param_75 = 0.17000000178813934326171875;
    float param_76 = 0.300000011920928955078125;
    float _2660 = ring(param_73, param_74, param_75, param_76);
    pole = fast::min(pole, _2660);
    float2 param_77 = pq;
    float param_78 = 3.5799999237060546875;
    float param_79 = 0.20000000298023223876953125;
    float param_80 = 0.039999999105930328369140625;
    float _2669 = ring(param_77, param_78, param_79, param_80);
    pole = fast::min(pole, _2669);
    float3 param_81 = pp - float3(0.0, 3.980000019073486328125, 0.0);
    float3 param_82 = float3(0.189999997615814208984375, 0.3300000131130218505859375, 0.189999997615814208984375);
    pole = fast::min(pole, box3(param_81, param_82));
    float2 param_83 = pq;
    float param_84 = 4.400000095367431640625;
    float param_85 = 0.17000000178813934326171875;
    float param_86 = 0.0199999995529651641845703125;
    float _2689 = ring(param_83, param_84, param_85, param_86);
    pole = fast::min(pole, _2689);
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
    float _2744 = ring(param_91, param_92, param_93, param_94);
    pole = fast::min(pole, _2744);
    float3 f1 = pp - float3(-0.519999980926513671875, -2.5499999523162841796875, 0.25);
    float3 _2758 = f1;
    float2 _2760 = float2x2(float2(0.939999997615814208984375, 0.3400000035762786865234375), float2(-0.3400000035762786865234375, 0.939999997615814208984375)) * _2758.xy;
    f1.x = _2760.x;
    f1.y = _2760.y;
    float3 param_95 = f1;
    float3 param_96 = float3(0.119999997317790985107421875, 0.4199999868869781494140625, 0.300000011920928955078125);
    pole = fast::min(pole, box3(param_95, param_96) * 0.89999997615814208984375);
    float3 f2 = pp - float3(0.5, -3.0499999523162841796875, -0.100000001490116119384765625);
    float3 _2784 = f2;
    float2 _2786 = float2x2(float2(0.89999997615814208984375, -0.430000007152557373046875), float2(0.430000007152557373046875, 0.89999997615814208984375)) * _2784.xy;
    f2.x = _2786.x;
    f2.y = _2786.y;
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
float3 plate(thread const int& stop, thread const float2& uv, thread const Cam& c, thread const float& t, thread const float3& spill, constant Params& v_178, thread spvUnsafeArray<float, 14>& MID, thread float& T_BACK, texture2d<float> uLight, sampler uLightSmplr, texture2d<float> uDepths, sampler uDepthsSmplr, texture2d<float> uPlates, sampler uPlatesSmplr)
{
    int i = v_178.uOrder[stop].x;
    int param = i;
    float param_1 = t - MID[stop];
    float hh = viewH(param, v_178) * push(param_1);
    float2 p = float2(mix(_732[i].x, _495[i].x, tall(v_178)), _495[i].y) + (float2(uv.x, -uv.y) * hh);
    float F = _732[i].z * _358[i].w;
    float2 raw = (float2(c.az - radians(_358[i].x), c.el - radians(_358[i].y)) * F) * 0.62000000476837158203125;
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
    col = pow(col, float3(1.059999942779541015625)) * _3001[i];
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
        col += ((((col * lampAt(param_5, param_6, param_7, param_8, v_178, MID, T_BACK, uLight, uLightSmplr)) * 2.0) - col) * dep.y);
    }
    return col * (float3(1.0) + spill);
}

static inline __attribute__((always_inline))
float black(thread const float2& ci, thread const float& t, thread const float& k, thread float& gWait, thread float& gP, constant Params& v_178)
{
    if (((v_178.uRain != 2) || (gP <= 0.0)) || (gP >= 1.0))
    {
        return 0.0;
    }
    float2 param = float2(ci.x, k + 21.0);
    float _1705 = hash(param);
    float len = 3.0 + floor(7.0 * _1705);
    float2 param_1 = float2(ci.x, k + 22.0);
    float _1719 = hash(param_1);
    float v = v_178.uGrid.y * mix(0.0500000007450580596923828125, 0.1599999964237213134765625, _1719);
    float2 param_2 = float2(ci.x + 0.37000000476837158203125, floor(((ci.y - (t * v)) / len) + 512.0));
    float _1739 = hash(param_2);
    float h = _1739;
    float param_3 = gWait - 0.100000001490116119384765625;
    float param_4 = gWait + 0.0199999995529651641845703125;
    float param_5 = gP;
    float param_6 = 0.7200000286102294921875;
    float param_7 = 1.0;
    float param_8 = gP;
    return step(h, (v_178.uBlack * ss(param_3, param_4, param_5)) * (1.0 - ss(param_6, param_7, param_8)));
}

static inline __attribute__((always_inline))
float3 scene(thread const float2& uv, thread float4& rn, thread const bool& first, thread const float& t, thread const float& open, thread float& gWait, thread float& gP, thread float& gBack, thread float& gRain, constant Params& v_178, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK, texture2d<float> uLight, sampler uLightSmplr, texture2d<float> uDepths, sampler uDepthsSmplr, texture2d<float> uPlates, sampler uPlatesSmplr, thread float4& gl_FragCoord)
{
    float _3078;
    if ((v_178.uRain > 0) && (!first))
    {
        _3078 = rn.x;
    }
    else
    {
        _3078 = -1.0;
    }
    float param = t;
    float param_1 = _3078;
    Cam c = camera(param, param_1, v_178, MID, TURN);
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
    float _3188;
    if (t < T_BACK)
    {
        float param_2 = 12.94999980926513671875;
        float param_3 = 14.30000019073486328125;
        float param_4 = t;
        _3188 = ss(param_2, param_3, param_4);
    }
    else
    {
        float param_5 = T_BACK;
        float param_6 = T_BACK + 2.599999904632568359375;
        float param_7 = t;
        _3188 = 1.0 - ss(param_5, param_6, param_7);
    }
    float on = _3188;
    float _3214;
    if (t < T_BACK)
    {
        _3214 = on;
    }
    else
    {
        float param_8 = T_BACK + 1.0;
        float param_9 = T_BACK + 3.400000095367431640625;
        float param_10 = t;
        _3214 = 1.0 - ss(param_8, param_9, param_10);
    }
    float led = _3214;
    Cam param_11 = c;
    float param_12 = t;
    float param_13 = 0.449999988079071044921875;
    float param_14 = 0.0;
    float3 lamp = lampAt(param_11, param_12, param_13, param_14, v_178, MID, T_BACK, uLight, uLightSmplr) * on;
    float d = c.dist - 7.0;
    float m = 0.0;
    bool hit = false;
    float3 col = float3(0.0);
    float near = fast::min(abs(w.x), 9.0);
    for (int i = 0; i < 90; i++)
    {
        float3 param_15 = ro + (rd * d);
        float2 h = lantern(param_15);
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
        float3 param_16 = p + e.xyy;
        float3 param_17 = p - e.xyy;
        float3 param_18 = p + e.yxy;
        float3 param_19 = p - e.yxy;
        float3 param_20 = p + e.yyx;
        float3 param_21 = p - e.yyx;
        float3 n = fast::normalize(float3(lantern(param_16).x - lantern(param_17).x, lantern(param_18).x - lantern(param_19).x, lantern(param_20).x - lantern(param_21).x));
        if (m > 2.5)
        {
            float2 g = float2x2(float2(0.800000011920928955078125, 0.60000002384185791015625), float2(-0.60000002384185791015625, 0.800000011920928955078125)) * p.xz;
            float2 a = abs(g);
            float2 q = fract(g * float2(7.0, 6.0)) - float2(0.5);
            bool _3377 = a.x < 0.4000000059604644775390625;
            bool _3383;
            if (_3377)
            {
                _3383 = a.y < 0.300000011920928955078125;
            }
            else
            {
                _3383 = _3377;
            }
            float _3384;
            if (_3383)
            {
                float param_22 = 0.4199999868869781494140625;
                float param_23 = 0.119999997317790985107421875;
                float param_24 = length(q);
                _3384 = 0.37999999523162841796875 + (0.75 * ss(param_22, param_23, param_24));
            }
            else
            {
                _3384 = 0.1599999964237213134765625;
            }
            float dots = _3384;
            col = ((float3(1.0, 0.980000019073486328125, 0.920000016689300537109375) * dots) * led) * ((n.y < 0.0) ? 1.0 : 0.20000000298023223876953125);
        }
        else
        {
            if (m > 1.5)
            {
                float y = (p.y - 0.300000011920928955078125) / 1.440000057220458984375;
                float side = floor((precise::atan2(p.z, p.x) / 1.0471975803375244140625) + 0.5);
                float2 param_25 = p.xz;
                float2 h_1 = hexFold(param_25);
                Cam param_26 = c;
                float param_27 = t;
                float param_28 = fast::clamp(y, 0.0, 1.0);
                float param_29 = side;
                float3 l = lampAt(param_26, param_27, param_28, param_29, v_178, MID, T_BACK, uLight, uLightSmplr);
                float param_30 = p.y;
                float g_1 = 0.60000002384185791015625 + ((0.5 * exp(((-3.0) * (y - 0.449999988079071044921875)) * (y - 0.449999988079071044921875))) * (1.0 - (0.5 * pow(abs(h_1.y) / (glassR(param_30) * 0.5), 2.0))));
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
                bool _3542 = p.y < 0.319999992847442626953125;
                bool _3549;
                if (_3542)
                {
                    _3549 = length(p.xz) < 0.800000011920928955078125;
                }
                else
                {
                    _3549 = _3542;
                }
                if (_3549)
                {
                    float param_31 = 0.300000011920928955078125;
                    float param_32 = -0.0500000007450580596923828125;
                    float param_33 = p.y;
                    col += (((float3(0.800000011920928955078125, 0.819999992847442626953125, 0.800000011920928955078125) * led) * 0.300000011920928955078125) * ss(param_31, param_32, param_33));
                }
                col *= open;
            }
        }
    }
    else
    {
        if (open > 0.0)
        {
            float3 spill = (lamp * 0.3499999940395355224609375) * exp((-dot(w, w)) * 0.070000000298023223876953125);
            int n_1 = min((c.i + 1), 13);
            float _3591;
            if (first)
            {
                _3591 = 0.0;
            }
            else
            {
                bool _3597 = v_178.uRain > 0;
                bool _3603;
                if (_3597)
                {
                    _3603 = c.i < 13;
                }
                else
                {
                    _3603 = _3597;
                }
                float _3604;
                if (_3603)
                {
                    _3604 = gBack;
                }
                else
                {
                    _3604 = c.b;
                }
                _3591 = _3604;
            }
            float mk = _3591;
            bool two = (v_178.uRain > 0) && (!first);
            if (mk < 1.0)
            {
                float _3626;
                if (first)
                {
                    _3626 = 0.0;
                }
                else
                {
                    _3626 = 2.0 * rn.y;
                }
                float param_34 = t;
                float param_35 = two ? 0.0 : (-1.0);
                int param_36 = c.i;
                float2 param_37 = uv + float2(0.0, _3626);
                Cam param_38 = camera(param_34, param_35, v_178, MID, TURN);
                float param_39 = t;
                float3 param_40 = spill;
                float _3656;
                if (first)
                {
                    _3656 = 1.0 - (0.800000011920928955078125 * rn.z);
                }
                else
                {
                    _3656 = 1.0;
                }
                col += ((plate(param_36, param_37, param_38, param_39, param_40, v_178, MID, T_BACK, uLight, uLightSmplr, uDepths, uDepthsSmplr, uPlates, uPlatesSmplr) * (1.0 - mk)) * _3656);
            }
            if (mk > 0.0)
            {
                float param_41 = t;
                float param_42 = two ? 1.0 : (-1.0);
                int param_43 = n_1;
                float2 param_44 = uv;
                Cam param_45 = camera(param_41, param_42, v_178, MID, TURN);
                float param_46 = t;
                float3 param_47 = spill;
                col += ((plate(param_43, param_44, param_45, param_46, param_47, v_178, MID, T_BACK, uLight, uLightSmplr, uDepths, uDepthsSmplr, uPlates, uPlatesSmplr) * mk) * (1.0 - (0.800000011920928955078125 * rn.z)));
            }
            col *= (first ? gBack : open);
        }
    }
    float g0 = length(w * float2(1.0, 0.85000002384185791015625));
    float g1 = length(w + float2(0.0, 0.949999988079071044921875 * cos(c.el)));
    col += (lamp * (0.17000000178813934326171875 * exp((-g0) * 0.949999988079071044921875)));
    col += (((float3(0.89999997615814208984375, 0.949999988079071044921875, 1.0) * led) * 0.17000000178813934326171875) * exp((-g1) * 2.2000000476837158203125));
    float _3740;
    if (hit)
    {
        _3740 = 0.0;
    }
    else
    {
        float _3759;
        if (first)
        {
            _3759 = 91.0;
        }
        else
        {
            _3759 = float(c.i) * 7.0;
        }
        float2 param_48 = floor(float2(gl_FragCoord.x / 2.0, v_178.uGrid.y - (gl_FragCoord.y / 4.0)));
        float param_49 = t;
        float param_50 = _3759;
        _3740 = black(param_48, param_49, param_50, gWait, gP, v_178);
    }
    float bl = _3740;
    col *= (1.0 - bl);
    rn.z *= (1.0 - bl);
    if ((rn.z + rn.w) > 0.0)
    {
        Cam param_51 = c;
        float param_52 = t;
        float param_53 = 0.5;
        float param_54 = 0.0;
        float3 l_1 = lampAt(param_51, param_52, param_53, param_54, v_178, MID, T_BACK, uLight, uLightSmplr) + float3(0.02999999932944774627685546875, 0.070000000298023223876953125, 0.0500000007450580596923828125);
        l_1 /= float3(fast::max(l_1.x, fast::max(l_1.y, l_1.z)));
        if (first)
        {
            float param_55 = t;
            float param_56 = 0.0;
            float param_57 = 0.25;
            float param_58 = firstRain(param_55);
            l_1 = mix(float3(1.0, 0.819999992847442626953125, 0.519999980926513671875), l_1, float3(ss(param_56, param_57, param_58)));
        }
        float _3831;
        if (hit)
        {
            _3831 = (m > 1.5) ? 0.25 : 0.60000002384185791015625;
        }
        else
        {
            _3831 = 1.0;
        }
        float a_1 = _3831;
        if (hit && (m > 1.5))
        {
            col *= (1.0 - (0.60000002384185791015625 * rn.z));
        }
        col += (((((l_1 * rn.z) * 0.62000000476837158203125) + ((mix(l_1, float3(1.0), float3(0.60000002384185791015625)) * rn.w) * 0.550000011920928955078125)) * a_1) * (first ? 1.0 : open));
        gRain = fast::max(gRain, fast::max(rn.z, rn.w));
    }
    return col;
}

fragment sceneMain_out sceneMain(constant Params& v_178 [[buffer(15)]], texture2d<float> uPlates [[texture(0)]], texture2d<float> uDepths [[texture(1)]], texture2d<float> uLight [[texture(2)]], sampler uPlatesSmplr [[sampler(0)]], sampler uDepthsSmplr [[sampler(1)]], sampler uLightSmplr [[sampler(2)]], float4 gl_FragCoord [[position]])
{
    sceneMain_out out = {};
    float gWait = 0.0;
    float gP = 0.0;
    float gBack = 0.0;
    float gRain = 0.0;
    float2 cell = float2(gl_FragCoord.x / 2.0, v_178.uGrid.y - (gl_FragCoord.y / 4.0));
    float2 ci = floor(cell);
    float T_LEN;
    spvUnsafeArray<float, 14> MID;
    spvUnsafeArray<float, 14> TURN;
    float T_BACK;
    setup(v_178, T_LEN, MID, TURN, T_BACK);
    float t = cycleT(v_178, T_LEN);
    float3 col = float3(0.0);
    float param = t;
    float2 sp = spotPos(param, v_178, T_LEN, MID, TURN, T_BACK);
    float l = length((cell - sp) * float2(1.0, 2.0)) / v_178.uGrid.x;
    float param_1 = t;
    float fp = firstRain(param_1);
    bool first = (fp > 0.0) && (fp < 1.0);
    bool _3932;
    if (first)
    {
        _3932 = v_178.uIntro == 1;
    }
    else
    {
        _3932 = first;
    }
    float4 _3933;
    if (_3932)
    {
        float param_2 = 14.1000003814697265625;
        float2 param_3 = ci;
        float param_4 = fp;
        float param_5 = 91.0;
        float param_6 = t;
        Cam param_7 = camera(param_2, v_178, MID, TURN);
        float4 _3946 = rainAt(param_3, param_4, param_5, param_6, param_7, gWait, gP, gBack, v_178);
        _3933 = _3946;
    }
    else
    {
        _3933 = float4(0.0);
    }
    float4 rn = _3933;
    float param_8 = 11.1000003814697265625;
    float param_9 = 12.30000019073486328125;
    float param_10 = t;
    float param_11 = 13.6000003814697265625;
    float param_12 = 15.0;
    float param_13 = t;
    float fly = ss(param_8, param_9, param_10) * (1.0 - ss(param_11, param_12, param_13));
    float param_14 = T_BACK - 0.20000000298023223876953125;
    float param_15 = T_BACK + 2.400000095367431640625;
    float param_16 = t;
    float param_17 = T_LEN - 2.2000000476837158203125;
    float param_18 = T_LEN - 0.300000011920928955078125;
    float param_19 = t;
    float back = ss(param_14, param_15, param_16) * (1.0 - ss(param_17, param_18, param_19));
    if ((v_178.uIntro == 0) && (t < T_BACK))
    {
        float param_20 = 0.20000000298023223876953125;
        float param_21 = 1.60000002384185791015625;
        float param_22 = t;
        float param_23 = 1.60000002384185791015625;
        float param_24 = 4.0;
        float param_25 = t;
        float param_26 = 8.3999996185302734375;
        float param_27 = 11.69999980926513671875;
        float param_28 = t;
        float param_29 = 13.6000003814697265625;
        float param_30 = 15.0;
        float param_31 = t;
        fly = (ss(param_20, param_21, param_22) * mix(1.0, 0.4199999868869781494140625, ss(param_23, param_24, param_25) * (1.0 - ss(param_26, param_27, param_28)))) * (1.0 - ss(param_29, param_30, param_31));
    }
    float e = t - T_BACK;
    bool over = true && (e > 0.0);
    if (over)
    {
        float param_32 = 4.599999904632568359375;
        float param_33 = 6.599999904632568359375;
        float param_34 = e;
        back *= mix(1.0, 0.5, ss(param_32, param_33, param_34));
    }
    float _4054;
    if ((v_178.uIntro == 1) && (t < 5.599999904632568359375))
    {
        float param_35 = 0.25;
        float param_36 = 1.5;
        float param_37 = t;
        float param_38 = 2.400000095367431640625;
        float param_39 = 5.400000095367431640625;
        float param_40 = t;
        _4054 = ss(param_35, param_36, param_37) * (1.0 - ss(param_38, param_39, param_40));
    }
    else
    {
        _4054 = 0.0;
    }
    float birth = _4054;
    float param_41 = t;
    Cam cm = camera(param_41, v_178, MID, TURN);
    float2 uv = ((cell - (v_178.uGrid * 0.5)) * float2(1.0, -2.0)) / float2(v_178.uGrid.y);
    if (birth > 0.0)
    {
        float param_42 = 0.20000000298023223876953125;
        float param_43 = 3.2000000476837158203125;
        float param_44 = t;
        float q = l / mix(0.006000000052154064178466796875, 0.070000000298023223876953125, ss(param_42, param_43, param_44));
        col += ((float3(1.0, 0.819999992847442626953125, 0.519999980926513671875) * (exp(((-q) * q) * 1.2999999523162841796875) + (0.1599999964237213134765625 * exp((-q) * 0.89999997615814208984375)))) * birth);
    }
    if ((fly + back) > 0.0)
    {
        float param_45 = 11.3999996185302734375;
        float param_46 = 13.69999980926513671875;
        float param_47 = t;
        float k = ss(param_45, param_46, param_47);
        float3 _4135;
        if (t < T_BACK)
        {
            Cam param_48 = cm;
            float param_49 = 14.1000003814697265625;
            float param_50 = 0.5;
            float param_51 = 0.0;
            _4135 = mix(float3(1.0, 0.819999992847442626953125, 0.519999980926513671875), lampAt(param_48, param_49, param_50, param_51, v_178, MID, T_BACK, uLight, uLightSmplr), float3(k * k));
        }
        else
        {
            float param_52 = T_BACK + 1.0;
            float param_53 = T_LEN - 2.0;
            float param_54 = t;
            _4135 = mix(float3(1.0, 0.980000019073486328125, 0.920000016689300537109375), float3(1.0, 0.819999992847442626953125, 0.519999980926513671875), float3(ss(param_52, param_53, param_54)));
        }
        float3 tint = _4135;
        float lamp = ((cm.s * v_178.uGrid.y) / v_178.uGrid.x) * 0.5;
        float _4176;
        if (t < T_BACK)
        {
            float _4182;
            if (v_178.uIntro == 0)
            {
                float param_55 = 0.100000001490116119384765625;
                float param_56 = 2.7999999523162841796875;
                float param_57 = t;
                _4182 = mix(0.006000000052154064178466796875, 0.061999998986721038818359375, ss(param_55, param_56, param_57));
            }
            else
            {
                _4182 = 0.061999998986721038818359375;
            }
            _4176 = mix(_4182, lamp * 0.949999988079071044921875, k);
        }
        else
        {
            float param_58 = T_BACK;
            float param_59 = T_LEN - 1.0;
            float param_60 = t;
            _4176 = mix(lamp * 0.85000002384185791015625, 0.0199999995529651641845703125, ss(param_58, param_59, param_60));
        }
        float rad = _4176;
        if (over)
        {
            float param_61 = 0.0;
            float param_62 = 4.0;
            float param_63 = e;
            float param_64 = 4.0;
            float param_65 = 7.0;
            float param_66 = e;
            float param_67 = T_LEN - 2.400000095367431640625;
            float param_68 = T_LEN - 0.300000011920928955078125;
            float param_69 = t;
            rad = mix(mix(lamp * 0.85000002384185791015625, 0.02199999988079071044921875, ss(param_61, param_62, param_63)), 0.054999999701976776123046875, ss(param_64, param_65, param_66)) * mix(1.0, 0.3499999940395355224609375, ss(param_67, param_68, param_69));
            float param_70 = 1.0;
            float param_71 = 4.0;
            float param_72 = e;
            tint = mix(float3(1.0, 0.980000019073486328125, 0.920000016689300537109375), float3(1.0, 0.819999992847442626953125, 0.519999980926513671875), float3(ss(param_70, param_71, param_72)));
        }
        float q_1 = l / rad;
        col += ((tint * ((exp(((-q_1) * q_1) * 1.2999999523162841796875) * 1.0) + (0.1599999964237213134765625 * exp((-q_1) * 0.89999997615814208984375)))) * (fly + back));
    }
    bool _4273 = fp > 0.0;
    bool _4281;
    if (_4273)
    {
        _4281 = t < (T_BACK + 4.5);
    }
    else
    {
        _4281 = _4273;
    }
    if (_4281)
    {
        float far = length(uv + cm.off);
        float open = 1.0;
        bool _4297;
        if (first)
        {
            _4297 = v_178.uIntro == 1;
        }
        else
        {
            _4297 = first;
        }
        if (_4297)
        {
            open = rn.x;
        }
        bool _4308;
        if (first)
        {
            _4308 = v_178.uIntro == 0;
        }
        else
        {
            _4308 = first;
        }
        if (_4308)
        {
            float param_73 = 0.0;
            float param_74 = 1.0;
            float param_75 = (((t - 11.3999996185302734375) - 0.300000011920928955078125) / 1.7000000476837158203125) - fast::max(far - cm.s, 0.0);
            open = ss(param_73, param_74, param_75);
            float param_76 = 0.0;
            float param_77 = 1.0;
            float param_78 = (((t - 11.3999996185302734375) - 1.10000002384185791015625) / 3.599999904632568359375) - (fast::max(far - 0.20000000298023223876953125, 0.0) * 0.5);
            gBack = ss(param_76, param_77, param_78);
        }
        if (t > (T_BACK - 5.0))
        {
            float param_79 = 0.0;
            float param_80 = 1.0;
            float param_81 = (1.0 + (((T_BACK - 1.60000002384185791015625) - t) / 2.599999904632568359375)) + ((1.60000002384185791015625 - far) * 0.550000011920928955078125);
            open = ss(param_79, param_80, param_81);
        }
        bool _4359 = !first;
        bool _4365;
        if (_4359)
        {
            _4365 = v_178.uRain > 0;
        }
        else
        {
            _4365 = _4359;
        }
        bool _4371;
        if (_4365)
        {
            _4371 = cm.i < 13;
        }
        else
        {
            _4371 = _4365;
        }
        if (_4371)
        {
            float param_82 = mix(MID[cm.i], MID[cm.i + 1], 0.23999999463558197021484375);
            float param_83 = 0.0;
            float2 param_84 = ci;
            float param_85 = fast::clamp((cm.x - 0.17000000178813934326171875) / 0.7200000286102294921875, 0.0, 1.0);
            float param_86 = float(cm.i) * 7.0;
            float param_87 = t;
            Cam param_88 = camera(param_82, param_83, v_178, MID, TURN);
            float4 _4403 = rainAt(param_84, param_85, param_86, param_87, param_88, gWait, gP, gBack, v_178);
            rn = _4403;
        }
        float2 param_89 = uv;
        float4 param_90 = rn;
        bool param_91 = first;
        float param_92 = t;
        float param_93 = open;
        float3 _4414 = scene(param_89, param_90, param_91, param_92, param_93, gWait, gP, gBack, gRain, v_178, MID, TURN, T_BACK, uLight, uLightSmplr, uDepths, uDepthsSmplr, uPlates, uPlatesSmplr, gl_FragCoord);
        col += _4414;
    }
    out.frag = float4(fast::clamp(col, float3(0.0), float3(1.0)), gRain);
    return out;
}


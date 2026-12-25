// Made by mac/shaders.sh from shaders/common.glsl and shaders/screen.glsl, do not edit.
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

constant spvUnsafeArray<float4, 14> _252 = spvUnsafeArray<float4, 14>({ float4(229.8000030517578125, -20.700000762939453125, -0.0, 23.700000762939453125), float4(287.29998779296875, -20.1000003814697265625, 1.2999999523162841796875, 16.700000762939453125), float4(224.600006103515625, -14.8999996185302734375, 1.10000002384185791015625, 28.200000762939453125), float4(187.899993896484375, -25.799999237060546875, -0.699999988079071044921875, 16.799999237060546875), float4(177.600006103515625, -16.700000762939453125, 0.20000000298023223876953125, 17.299999237060546875), float4(126.5, -19.8999996185302734375, 0.800000011920928955078125, 26.6000003814697265625), float4(86.8000030517578125, -10.0, -1.2999999523162841796875, 14.8999996185302734375), float4(68.90000152587890625, -12.80000019073486328125, -0.89999997615814208984375, 16.3999996185302734375), float4(52.59999847412109375, -35.5, 2.2999999523162841796875, 16.8999996185302734375), float4(36.799999237060546875, -51.299999237060546875, 1.5, 15.1000003814697265625), float4(60.40000152587890625, -36.09999847412109375, -0.60000002384185791015625, 17.5), float4(77.8000030517578125, -13.19999980926513671875, 0.60000002384185791015625, 16.700000762939453125), float4(183.399993896484375, -16.5, -1.60000002384185791015625, 17.700000762939453125), float4(210.1999969482421875, -10.69999980926513671875, -0.89999997615814208984375, 15.69999980926513671875) });
constant spvUnsafeArray<float3, 14> _389 = spvUnsafeArray<float3, 14>({ float3(1120.0, 650.0, 470.0), float3(1270.0, 840.0, 600.0), float3(1250.0, 740.0, 540.0), float3(1200.0, 740.0, 560.0), float3(1240.0, 720.0, 470.0), float3(1180.0, 730.0, 520.0), float3(1225.0, 830.0, 620.0), float3(1090.0, 720.0, 570.0), float3(1120.0, 890.0, 560.0), float3(1190.0, 880.0, 500.0), float3(1180.0, 690.0, 625.0), float3(1230.0, 810.0, 520.0), float3(1250.0, 720.0, 570.0), float3(1200.0, 810.0, 560.0) });
constant spvUnsafeArray<float3, 14> _630 = spvUnsafeArray<float3, 14>({ float3(890.9000244140625, 658.20001220703125, 172.8000030517578125), float3(1060.5, 907.9000244140625, 160.1999969482421875), float3(1191.5, 767.70001220703125, 162.8000030517578125), float3(1170.5, 760.5999755859375, 202.600006103515625), float3(1189.5999755859375, 702.29998779296875, 181.8000030517578125), float3(1037.300048828125, 734.79998779296875, 152.399993896484375), float3(1540.699951171875, 605.0999755859375, 90.3000030517578125), float3(1339.5, 863.29998779296875, 152.0), float3(938.9000244140625, 948.9000244140625, 203.899993896484375), float3(1113.0999755859375, 924.9000244140625, 175.0), float3(1394.5, 709.4000244140625, 268.79998779296875), float3(1170.800048828125, 817.29998779296875, 170.899993896484375), float3(1197.0, 773.5, 206.1999969482421875), float3(1086.9000244140625, 871.70001220703125, 170.899993896484375) });

struct screenMain_out
{
    float4 frag [[color(0)]];
};

static inline __attribute__((always_inline))
void setup(constant Params& v_117, thread float& T_LEN, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    MID[0] = 23.5;
    float before = 0.0;
    float _294;
    float _306;
    for (int i = 0; i < 14; i++)
    {
        float v = before;
        if (i < 13)
        {
            float d = _252[v_117.uOrder[i + 1].x].x - _252[v_117.uOrder[i].x].x;
            float len = fast::max(17.0, 16.0 + (0.070000000298023223876953125 * abs(d)));
            MID[i + 1] = MID[i] + len;
            v = d / len;
        }
        if (i == 0)
        {
            _294 = sign(v);
        }
        else
        {
            _294 = sign(before);
        }
        float dir = _294;
        if (i == 0)
        {
            _306 = abs(v);
        }
        else
        {
            _306 = fast::min(abs(v), abs(before));
        }
        float m = _306;
        TURN[i] = dir * fast::clamp(m, 0.449999988079071044921875, 1.25);
        before = v;
    }
    T_BACK = MID[13] + 5.0;
    T_LEN = (T_BACK + 9.0) + 5.0;
}

static inline __attribute__((always_inline))
float cycleT(constant Params& v_117, thread float& T_LEN)
{
    return mod(v_117.uTime, T_LEN);
}

static inline __attribute__((always_inline))
float letter(thread const float& id, thread const float2& f, thread const float& cellPx, texture2d<float> uAtlas, sampler uAtlasSmplr)
{
    float2 inset = float2(0.012500000186264514923095703125, 0.0062500000931322574615478515625);
    float g = uAtlas.sample(uAtlasSmplr, ((float2(mod(id, 16.0), floor(id / 16.0)) + fast::clamp(f, inset, float2(1.0) - inset)) / (float2(int2(uAtlas.get_width(), uAtlas.get_height())) / float2(40.0, 80.0))), level(fast::max(fast::clamp(log2(80.0 / cellPx), 0.0, 3.0) - 0.3499999940395355224609375, 0.0))).x;
    float _1304;
    if (cellPx > 80.0)
    {
        _1304 = fast::clamp((((g - 0.449999988079071044921875) * cellPx) / 80.0) + 0.449999988079071044921875, 0.0, 1.0);
    }
    else
    {
        _1304 = g;
    }
    return _1304;
}

static inline __attribute__((always_inline))
float3 soft(thread const float2& uv, thread const float& lod, texture2d<float> uScene, sampler uSceneSmplr)
{
    float2 s = float2(int2(uScene.get_width(int(lod)), uScene.get_height(int(lod))));
    float2 o = float2(0.5) / s;
    return (((uScene.sample(uSceneSmplr, (uv + o), level(lod)).xyz + uScene.sample(uSceneSmplr, (uv - o), level(lod)).xyz) + uScene.sample(uSceneSmplr, (uv + float2(o.x, -o.y)), level(lod)).xyz) + uScene.sample(uSceneSmplr, (uv + float2(-o.x, o.y)), level(lod)).xyz) * 0.25;
}

static inline __attribute__((always_inline))
float logoWay(thread const float& t)
{
    return fast::clamp((t - 5.400000095367431640625) / 8.5, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float logoRide(thread const float& t)
{
    return fast::clamp((t - 0.800000011920928955078125) / 13.1000003814697265625, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float logoTurn(thread const float& t, constant Params& v_117)
{
    float _822;
    if ((v_117.uIntro == 0) || (t > 16.1000003814697265625))
    {
        _822 = 0.0;
    }
    else
    {
        float param = t;
        _822 = 1.08210408687591552734375 * pow(logoRide(param), 2.2999999523162841796875);
    }
    return _822;
}

static inline __attribute__((always_inline))
float ss(thread const float& a, thread const float& b, thread const float& x)
{
    return smoothstep(a, b, x);
}

static inline __attribute__((always_inline))
float logoSize(thread const float& t, constant Params& v_117, thread float& T_BACK)
{
    if (true && (t > T_BACK))
    {
        return 0.89999997615814208984375 + (0.007000000216066837310791015625 * (t - T_BACK));
    }
    float param = t;
    float v = logoRide(param);
    if (v_117.uIntro == 0)
    {
        return 0.819999992847442626953125 * exp(0.4199999868869781494140625 * v);
    }
    return 0.579999983310699462890625 * exp(3.2999999523162841796875 * ((0.25 * v) + (((0.75 * v) * v) * v)));
}

static inline __attribute__((always_inline))
float viewH(thread const int& i, constant Params& v_117)
{
    float a = v_117.uRes.x / v_117.uRes.y;
    return _389[i].z * fast::min(1.0, 1.77779996395111083984375 / a);
}

static inline __attribute__((always_inline))
float push(thread const float& d)
{
    return 1.0 - (0.00650000013411045074462890625 * fast::clamp(d, -20.0, 20.0));
}

static inline __attribute__((always_inline))
float tall(constant Params& v_117)
{
    return fast::min(1.0, (v_117.uRes.x / v_117.uRes.y) / 1.2000000476837158203125);
}

static inline __attribute__((always_inline))
Cam camera(thread const float& t, thread const float& side, constant Params& v_117, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN)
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
    int a = v_117.uOrder[i].x;
    int b = v_117.uOrder[n].x;
    float _458;
    if (n > i)
    {
        _458 = fast::clamp((t - MID[i]) / (MID[n] - MID[i]), 0.0, 1.0);
    }
    else
    {
        _458 = 0.0;
    }
    float x = _458;
    float param = 0.2199999988079071044921875;
    float param_1 = 0.7799999713897705078125;
    float param_2 = x;
    float k = ss(param, param_1, param_2);
    k = mix(k, (k * k) * (3.0 - (2.0 * k)), 0.25);
    float da = t - MID[i];
    float db = t - MID[n];
    float4 A = _252[a] + float4(TURN[i] * da, (-1.0499999523162841796875) * sin(da * 0.20999999344348907470703125), 0.0, 0.0);
    float4 B = _252[b] + float4(TURN[n] * db, (-1.0499999523162841796875) * sin(db * 0.20999999344348907470703125), 0.0, 0.0);
    float4 p = mix(A, B, float4((side < 0.0) ? k : side));
    int param_3 = a;
    float param_4 = da;
    float ha = viewH(param_3, v_117) * push(param_4);
    int param_5 = b;
    float param_6 = db;
    float hb = viewH(param_5, v_117) * push(param_6);
    float2 oa = float2(_389[a].x - _630[a].x, _630[a].y - _389[a].y) / float2(ha);
    float2 ob = float2(_389[b].x - _630[b].x, _630[b].y - _389[b].y) / float2(hb);
    oa.x *= tall(v_117);
    ob.x *= tall(v_117);
    float u = fast::max(18.700000762939453125 - t, 0.0);
    p.x -= ((((v_117.uIntro == 0) ? 0.3499999940395355224609375 : 1.89999997615814208984375) * u) * u);
    Cam c;
    c.az = radians(p.x);
    c.el = radians(p.y);
    c.roll = radians(p.z);
    c.dist = p.w;
    c.off = mix(oa, ob, float2(k));
    c.s = exp(mix(log(_630[a].z / ha), log(_630[b].z / hb), k));
    c.i = i;
    c.k = k;
    c.x = x;
    float _756;
    if (side < 0.0)
    {
        float param_7 = 0.319999992847442626953125;
        float param_8 = 0.680000007152557373046875;
        float param_9 = x;
        _756 = ss(param_7, param_8, param_9);
    }
    else
    {
        _756 = side;
    }
    c.b = _756;
    return c;
}

static inline __attribute__((always_inline))
Cam camera(thread const float& t, constant Params& v_117, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN)
{
    float param = t;
    float param_1 = -1.0;
    return camera(param, param_1, v_117, MID, TURN);
}

static inline __attribute__((always_inline))
float2 lampCell(thread const Cam& c, constant Params& v_117)
{
    return (v_117.uGrid * 0.5) + ((float2(-c.off.x, c.off.y * 0.5) * v_117.uGrid.y) * float2(1.0));
}

static inline __attribute__((always_inline))
float2 lastPos(thread const float& t, constant Params& v_117, thread float& T_LEN, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    float e = t - T_BACK;
    float run = 6.47441864013671875;
    float param = (T_LEN - 2.0) - run;
    float param_1 = T_LEN - 2.0;
    float param_2 = t;
    float x = mix(-0.4149999916553497314453125, 0.4550000131130218505859375, ss(param, param_1, param_2));
    float param_3 = t;
    float w = fast::min(v_117.uGrid.x * 0.800000011920928955078125, (v_117.uGrid.y * 1.5) * 2.2727272510528564453125) * logoSize(param_3, v_117, T_BACK);
    float param_4 = -0.4149999916553497314453125;
    float param_5 = -0.2750000059604644775390625;
    float param_6 = x;
    float y = mix(0.14000000059604644775390625, 0.14000000059604644775390625, ss(param_4, param_5, param_6));
    float param_7 = t;
    Cam param_8 = camera(param_7, v_117, MID, TURN);
    float param_9 = 1.7999999523162841796875;
    float param_10 = 5.400000095367431640625;
    float param_11 = e;
    return mix(lampCell(param_8, v_117), (v_117.uGrid * 0.5) + (float2(x, ((y + (0.0199999995529651641845703125 * sin(t * 1.2999999523162841796875))) / 2.2727272510528564453125) * 0.5) * w), float2(ss(param_9, param_10, param_11)));
}

static inline __attribute__((always_inline))
float lampSide(constant Params& v_117, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN)
{
    float param = 14.1000003814697265625;
    Cam param_1 = camera(param, v_117, MID, TURN);
    return (lampCell(param_1, v_117).x > (v_117.uGrid.x * 0.5)) ? 1.0 : (-1.0);
}

static inline __attribute__((always_inline))
float2 lightPos(thread const float& t, constant Params& v_117, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    float param = t;
    float w = fast::min(v_117.uGrid.x * 0.800000011920928955078125, (v_117.uGrid.y * 1.5) * 2.2727272510528564453125) * logoSize(param, v_117, T_BACK);
    float param_1 = 0.20000000298023223876953125;
    float param_2 = 6.599999904632568359375;
    float param_3 = t;
    float x = lampSide(v_117, MID, TURN) * mix(0.36000001430511474609375, -0.5, ss(param_1, param_2, param_3));
    float param_4 = -0.2800000011920928955078125;
    float param_5 = 0.0199999995529651641845703125;
    float param_6 = x;
    float y = mix(0.100000001490116119384765625, 0.100000001490116119384765625, ss(param_4, param_5, param_6));
    float2 a = (v_117.uGrid * 0.5) + (float2(x, ((y + (0.0500000007450580596923828125 * sin((t * 1.0499999523162841796875) - 0.60000002384185791015625))) / 2.2727272510528564453125) * 0.5) * w);
    float param_7 = t;
    Cam param_8 = camera(param_7, v_117, MID, TURN);
    float2 b = lampCell(param_8, v_117);
    float param_9 = 6.0;
    float param_10 = 12.5;
    float param_11 = t;
    return mix(a, b, float2(ss(param_9, param_10, param_11)));
}

static inline __attribute__((always_inline))
float2 spotPos(thread const float& t, constant Params& v_117, thread float& T_LEN, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK)
{
    if (true && (t > T_BACK))
    {
        float param = t;
        return lastPos(param, v_117, T_LEN, MID, TURN, T_BACK);
    }
    if ((v_117.uIntro == 0) && (t < T_BACK))
    {
        float param_1 = t;
        return lightPos(param_1, v_117, MID, TURN, T_BACK);
    }
    float param_2 = t;
    float param_3 = t;
    float w = ((v_117.uGrid.x * 0.37000000476837158203125) * fast::min(logoSize(param_2, v_117, T_BACK), 1.0)) * cos(logoTurn(param_3, v_117));
    float2 a = (v_117.uGrid * 0.5) + float2((-cos((t - 5.0) * 0.800000011920928955078125)) * w, v_117.uGrid.y * (0.0599999986588954925537109375 + (0.070000000298023223876953125 * sin(t * 0.89999997615814208984375))));
    float2 m = v_117.uGrid * 0.5;
    float2 _1112;
    if (t > T_BACK)
    {
        _1112 = m;
    }
    else
    {
        float param_4 = 0.0;
        float param_5 = 3.400000095367431640625;
        float param_6 = t;
        float param_7 = 1.60000002384185791015625;
        float param_8 = 5.19999980926513671875;
        float param_9 = t;
        _1112 = mix((m + ((v_117.uGrid * float2(0.085000000894069671630859375, -0.0599999986588954925537109375)) * (1.0 - ss(param_4, param_5, param_6)))) + float2(0.0, (v_117.uGrid.y * 0.0199999995529651641845703125) * sin(t * 1.2999999523162841796875)), a, float2(ss(param_7, param_8, param_9)));
    }
    a = _1112;
    float param_10 = t;
    Cam c = camera(param_10, v_117, MID, TURN);
    Cam param_11 = c;
    float2 b = lampCell(param_11, v_117);
    float _1165;
    if (t > T_BACK)
    {
        float param_12 = T_BACK + 2.5;
        float param_13 = T_LEN - 1.5;
        float param_14 = t;
        _1165 = 1.0 - ss(param_12, param_13, param_14);
    }
    else
    {
        float param_15 = 11.3999996185302734375;
        float param_16 = 13.69999980926513671875;
        float param_17 = t;
        _1165 = ss(param_15, param_16, param_17);
    }
    float k = _1165;
    return mix(a, b, float2(k)) - float2(0.0, (sin(k * 3.141590118408203125) * v_117.uGrid.y) * 0.0500000007450580596923828125);
}

static inline __attribute__((always_inline))
float hash(thread float2& p)
{
    p = fract(p * float2(123.339996337890625, 456.209991455078125));
    p += float2(dot(p, p + float2(45.31999969482421875)));
    return fract(p.x * p.y);
}

static inline __attribute__((always_inline))
float onlyLit(thread const float2& d, thread const float& t, thread const float& h, thread float& T_LEN, thread float& T_BACK)
{
    float e = t - T_BACK;
    float param = 3.400000095367431640625;
    float param_1 = 5.400000095367431640625;
    float param_2 = e;
    float param_3 = T_LEN - 3.0;
    float param_4 = T_LEN - 0.800000011920928955078125;
    float param_5 = t;
    float m = (exp((-dot(d, d)) / 0.0205000005662441253662109375) * ss(param, param_1, param_2)) * (1.0 - ss(param_3, param_4, param_5));
    float param_6 = 0.0;
    float param_7 = 0.3400000035762786865234375;
    float param_8 = (m - 0.07999999821186065673828125) - (0.3400000035762786865234375 * h);
    return ss(param_6, param_7, param_8);
}

static inline __attribute__((always_inline))
float shown(thread const float2& at, thread const float2& light, thread const float& t, thread const float& h, constant Params& v_117, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN)
{
    float d = length(at - light);
    float behind = (at.x - light.x) * lampSide(v_117, MID, TURN);
    float param = 0.5;
    float param_1 = 3.0;
    float param_2 = t;
    float r = mix(0.02999999932944774627685546875, 0.1500000059604644775390625, ss(param, param_1, param_2));
    float grow = fast::max(t - 0.89999997615814208984375, 0.0) * 0.20000000298023223876953125;
    float param_3 = -0.0199999995529651641845703125;
    float param_4 = 0.20000000298023223876953125;
    float param_5 = behind;
    float param_6 = grow - 0.119999997317790985107421875;
    float param_7 = grow;
    float param_8 = d;
    float m = fast::max(exp(((-d) * d) / (r * r)), ss(param_3, param_4, param_5) * (1.0 - ss(param_6, param_7, param_8)));
    float param_9 = 6.400000095367431640625;
    float param_10 = 13.19999980926513671875;
    float param_11 = t;
    float edge = mix(1.10000002384185791015625, 0.0, ss(param_9, param_10, param_11));
    float param_12 = -0.100000001490116119384765625;
    float param_13 = 0.100000001490116119384765625;
    float param_14 = (m - 0.119999997317790985107421875) - (0.7400000095367431640625 * h);
    float param_15 = edge;
    float param_16 = (edge * 1.25) + 0.02999999932944774627685546875;
    float param_17 = d + ((0.180000007152557373046875 * edge) * (h - 0.5));
    return ss(param_12, param_13, param_14) * (1.0 - ss(param_15, param_16, param_17));
}

static inline __attribute__((always_inline))
float4 logo(thread const float2& px, thread const float& t, constant Params& v_117, thread float& T_LEN, thread spvUnsafeArray<float, 14>& MID, thread spvUnsafeArray<float, 14>& TURN, thread float& T_BACK, texture2d<float> uScene, sampler uSceneSmplr, texture2d<float> uAtlas, sampler uAtlasSmplr, texture2d<float> uGlyphs, sampler uGlyphsSmplr, texture2d<float> uLogo, sampler uLogoSmplr)
{
    bool last = true && (t > T_BACK);
    bool light = (v_117.uIntro == 0) || last;
    float _1470;
    if (light)
    {
        _1470 = 0.0;
    }
    else
    {
        float param = t;
        _1470 = logoWay(param);
    }
    float u = _1470;
    float param_1 = t;
    float a = logoTurn(param_1, v_117);
    float C = cos(a);
    float S = sin(a);
    float param_2 = 0.0;
    float param_3 = 0.75;
    float param_4 = u;
    float F = exp(mix(0.875468730926513671875, -0.47803580760955810546875, ss(param_2, param_3, param_4)));
    float param_5 = t;
    float D = F / logoSize(param_5, v_117, T_BACK);
    float w = fast::min(v_117.uRes.x * 0.800000011920928955078125, (((v_117.uRes.y * 1.5) * 2.2727272510528564453125) * v_117.uCell.x) / v_117.uCell.y);
    float param_6 = t;
    Cam param_7 = camera(param_6, v_117, MID, TURN);
    float2 lamp = lampCell(param_7, v_117);
    float param_8 = 0.0;
    float param_9 = 0.800000011920928955078125;
    float param_10 = u;
    float2 p = (px - mix(v_117.uRes * 0.5, lamp * v_117.uCell, float2(ss(param_8, param_9, param_10)))) / float2(w);
    float param_11 = 0.0500000007450580596923828125;
    float param_12 = 0.699999988079071044921875;
    float param_13 = u;
    float2 aim = mix(float2(0.5), float2(0.552999973297119140625, 0.699999988079071044921875), float2(ss(param_11, param_12, param_13)));
    float spread = 0.0500000007450580596923828125 * pow(u, 2.5);
    float param_14 = t;
    float l = length(((px / v_117.uCell) - spotPos(param_14, v_117, T_LEN, MID, TURN, T_BACK)) * float2(1.0, 2.0)) / v_117.uGrid.x;
    float spot = exp(((-l) * l) / 0.0054999999701976776123046875);
    float2 cell = px / v_117.uCell;
    float2 ci = floor(cell);
    float r = length((cell - lamp) * float2(0.5, 1.0)) / v_117.uGrid.y;
    float2 param_15 = ci + float2(7.69999980926513671875);
    float _1608 = hash(param_15);
    float h = _1608;
    float melt = ((t - 11.3999996185302734375) - 0.20000000298023223876953125) - (2.599999904632568359375 * r);
    float param_16 = 0.0;
    float param_17 = 1.10000002384185791015625;
    float param_18 = melt;
    float small = ss(param_16, param_17, param_18);
    float param_19 = h * 1.5;
    float param_20 = (h * 1.5) + 0.699999988079071044921875;
    float param_21 = melt - 0.60000002384185791015625;
    float keep = 1.0 - ss(param_19, param_20, param_21);
    if (last)
    {
        small = 0.0;
        keep = 1.0;
    }
    if (small > 0.0)
    {
        float2 param_22 = ci + float2(floor((t * 5.0) + (h * 9.0)) * 1.7000000476837158203125);
        float _1655 = hash(param_22);
        float param_23 = 1.0 + floor(_1655 * 93.0);
        float2 param_24 = cell - ci;
        float param_25 = v_117.uCell.y;
        keep *= mix(1.0, letter(param_23, param_24, param_25, uAtlas, uAtlasSmplr), small);
    }
    float3 near = float3(0.0);
    float lit = 0.0;
    if ((t > 11.1000003814697265625) && (!last))
    {
        float2 param_26 = float2(px.x, v_117.uRes.y - px.y) / v_117.uRes;
        float param_27 = 4.0;
        near = soft(param_26, param_27, uScene, uSceneSmplr);
        lit = fast::max(near.x, fast::max(near.y, near.z));
        near /= float3(fast::max(lit, 0.001000000047497451305389404296875));
        float param_28 = 0.0199999995529651641845703125;
        float param_29 = 0.300000011920928955078125;
        float param_30 = lit;
        float param_31 = 11.1000003814697265625;
        float param_32 = 12.3999996185302734375;
        float param_33 = t;
        lit = ss(param_28, param_29, param_30) * ss(param_31, param_32, param_33);
    }
    float param_34 = t;
    float2 seed = ((spotPos(param_34, v_117, T_LEN, MID, TURN, T_BACK) * v_117.uCell) - (v_117.uRes * 0.5)) / float2(w);
    float2 whole = p;
    float2 sun = (seed * D) / float2(F);
    float3 col = float3(0.0);
    float hide = 0.0;
    float _1771;
    float _1951;
    float _2086;
    float _2113;
    float _2235;
    for (int j = 8; j >= 0; j--)
    {
        float e = spread * (((float(j) / 8.0) * 2.0) - 1.0);
        if (light)
        {
            _1771 = -9.0;
        }
        else
        {
            _1771 = 1.2000000476837158203125 + (0.20000000298023223876953125 * float(j));
        }
        float start = _1771;
        float way = fast::clamp((t - start) / 3.599999904632568359375, 0.0, 1.0);
        float out1 = fast::max(1.0 - pow(1.0 - way, 2.400000095367431640625), 0.0040000001899898052215576171875);
        if (t < start)
        {
            continue;
        }
        float2 p_1 = (whole - (seed * (1.0 - out1))) / float2(out1);
        float den = (F * C) - (p_1.x * S);
        if (den < 0.0005000000237487256526947021484375)
        {
            continue;
        }
        float x = ((p_1.x * (D - (e * C))) - ((F * e) * S)) / den;
        float depth = (D + (x * S)) - (e * C);
        if (depth < 0.00200000009499490261077880859375)
        {
            continue;
        }
        float2 g = (aim + float2(x, ((p_1.y * depth) / F) * 2.2727272510528564453125)) * float2(190.0, 42.0);
        float param_35 = 2.0;
        float param_36 = 5.0;
        float param_37 = t;
        g += ((float2(sin(((g.y * 0.20999999344348907470703125) + (t * 0.89999997615814208984375)) + float(j)), sin(((g.x * 0.070000000298023223876953125) - (t * 1.10000002384185791015625)) + (float(j) * 0.699999988079071044921875))) * 0.2199999988079071044921875) * ss(param_35, param_36, param_37));
        float cx = floor(g.x);
        if ((cx < 0.0) || (cx >= 190.0))
        {
            continue;
        }
        float2 param_38 = float2(cx, float(j) + 3.0);
        float _1928 = hash(param_38);
        float s = 5.900000095367431640625 + (7.599999904632568359375 * pow(_1928, 0.4199999868869781494140625));
        float q = ((cx / 190.0) - aim.x) / 0.12999999523162841796875;
        s = mix(s, 14.1000003814697265625, 0.85000002384185791015625 * exp((-q) * q));
        if (light)
        {
            _1951 = 0.0;
        }
        else
        {
            _1951 = fast::max(t - s, 0.0);
        }
        float fall = _1951;
        g.y -= (((15.27272701263427734375 * exp((-0.3300000131130218505859375) * (s - 5.400000095367431640625))) * fall) * fall);
        float2 c = float2(cx, floor(g.y));
        bool _1983 = c.y < 0.0;
        bool _1990;
        if (!_1983)
        {
            _1990 = c.y >= 42.0;
        }
        else
        {
            _1990 = _1983;
        }
        if (_1990)
        {
            continue;
        }
        float2 param_39 = c + float2(4.30000019073486328125);
        float _1999 = hash(param_39);
        if (int(_1999 * 9.0) != j)
        {
            continue;
        }
        float4 k = uGlyphs.read(uint2(int2(c)), 0);
        if (k.x <= 0.0)
        {
            continue;
        }
        float2 param_40 = c + float2(1.7000000476837158203125);
        float _2029 = hash(param_40);
        float age = ((t - start) - 1.89999997615814208984375) - (1.10000002384185791015625 * _2029);
        float id = floor((k.x * 255.0) + 0.5);
        float cellPx = ((F * w) / (95.4545440673828125 * depth)) * out1;
        float2 param_41 = c + float2(9.1000003814697265625);
        float _2055 = hash(param_41);
        float hc = _2055;
        float2 param_42 = c + float2(2.599999904632568359375);
        float _2066 = hash(param_42);
        float turn1 = fract((t / (3.0 + (4.0 * hc))) + _2066);
        float param_43 = 0.0;
        float param_44 = 0.039999999105930328369140625;
        float param_45 = turn1;
        float param_46 = 0.12999999523162841796875;
        float param_47 = 0.189999997615814208984375;
        float param_48 = turn1;
        float live = fast::max(1.0 - ss(param_43, param_44, param_45), ss(param_46, param_47, param_48));
        if (last)
        {
            float2 param_49 = c + float2(5.5);
            float _2105 = hash(param_49);
            float2 param_50 = ((((c + float2(0.5)) / float2(190.0, 42.0)) - float2(0.5)) * float2(1.0, 0.439999997615814208984375)) - sun;
            float param_51 = t;
            float param_52 = _2105;
            _2086 = onlyLit(param_50, param_51, param_52, T_LEN, T_BACK);
        }
        else
        {
            if (light)
            {
                float2 param_53 = c + float2(5.5);
                float _2127 = hash(param_53);
                float2 param_54 = (((c + float2(0.5)) / float2(190.0, 42.0)) - float2(0.5)) * float2(1.0, 0.439999997615814208984375);
                float2 param_55 = sun;
                float param_56 = t;
                float param_57 = _2127;
                _2113 = shown(param_54, param_55, param_56, param_57, v_117, MID, TURN);
            }
            else
            {
                _2113 = 1.0;
            }
            _2086 = _2113;
        }
        float see = _2086;
        if (see <= 0.0)
        {
            continue;
        }
        float2 shake = float2(sin((t * (1.10000002384185791015625 + (1.7000000476837158203125 * hc))) + (hc * 40.0)), sin((t * (0.89999997615814208984375 + (1.89999997615814208984375 * hc))) + (hc * 70.0))) * 0.0900000035762786865234375;
        if (((((turn1 > 0.119999997317790985107421875) && (turn1 < 0.23000000417232513427734375)) || (age < 0.60000002384185791015625)) || (fall > 0.1500000059604644775390625)) || (see < 0.699999988079071044921875))
        {
            float2 param_58 = c + float2(floor(t * ((age < 0.60000002384185791015625) ? 9.0 : 5.0)));
            float _2193 = hash(param_58);
            id = 1.0 + floor(_2193 * 93.0);
        }
        float param_59 = id;
        float2 param_60 = fast::clamp(fract(g) + shake, float2(0.0), float2(1.0));
        float param_61 = cellPx;
        float param_62 = 1.5;
        float param_63 = 5.0;
        float param_64 = cellPx;
        float param_65 = 1.2999999523162841796875;
        float param_66 = 2.400000095367431640625;
        float param_67 = fall;
        float param_68 = 0.0040000001899898052215576171875;
        float param_69 = 0.02999999932944774627685546875;
        float param_70 = depth;
        if (last)
        {
            _2235 = 1.0;
        }
        else
        {
            float param_71 = 13.69999980926513671875;
            float param_72 = 14.80000019073486328125;
            float param_73 = t;
            _2235 = 1.0 - ss(param_71, param_72, param_73);
        }
        float ink = ((((((letter(param_59, param_60, param_61, uAtlas, uAtlasSmplr) * live) * see) * ss(param_62, param_63, param_64)) * (1.0 - ss(param_65, param_66, param_67))) * ss(param_68, param_69, param_70)) * _2235) * keep;
        float param_74 = -0.60000002384185791015625;
        float param_75 = 0.0;
        float param_76 = age;
        float param_77 = 0.0;
        float param_78 = 0.300000011920928955078125;
        float param_79 = fall;
        float3 ch = ((((float3(0.62000000476837158203125, 0.699999988079071044921875, 0.85000002384185791015625) * mix(0.75, 1.0, k.y)) * (0.819999992847442626953125 + (0.300000011920928955078125 * sin((t * (0.60000002384185791015625 + hc)) + (hc * 60.0))))) + ((float3(1.0, 0.819999992847442626953125, 0.519999980926513671875) * spot) * 0.89999997615814208984375)) + ((float3(0.449999988079071044921875, 0.5, 0.579999983310699462890625) * exp((-fast::max(age, 0.0)) * 2.2000000476837158203125)) * ss(param_74, param_75, param_76))) + (float3(0.300000011920928955078125, 0.2800000011920928955078125, 0.23999999463558197021484375) * ss(param_77, param_78, param_79));
        if (light)
        {
            ch *= (0.680000007152557373046875 + (0.5 * exp(((-l) * l) / 0.02999999932944774627685546875)));
        }
        float param_80 = -1.2999999523162841796875;
        float param_81 = 0.5;
        float param_82 = age;
        ch = mix(float3(1.0, 0.80032002925872802734375, 0.4799599945545196533203125), ch, float3(ss(param_80, param_81, param_82)));
        ch = mix(ch, near * 1.10000002384185791015625, float3(lit * 0.85000002384185791015625));
        col += (fast::min(ch, float3(1.0)) * ((1.0 - hide) * ink));
        hide += ((1.0 - hide) * ink);
    }
    float den_1 = (F * C) - (p.x * S);
    if (den_1 < 0.0005000000237487256526947021484375)
    {
        return float4(col, hide);
    }
    float x_1 = (p.x * D) / den_1;
    float2 v = aim + float2(x_1, ((p.y * (D + (x_1 * S))) / F) * 2.2727272510528564453125);
    bool _2398;
    if (false)
    {
        _2398 = v.x > 0.0;
    }
    else
    {
        _2398 = false;
    }
    bool _2404;
    if (_2398)
    {
        _2404 = v.x < 1.0;
    }
    else
    {
        _2404 = _2398;
    }
    bool _2410;
    if (_2404)
    {
        _2410 = v.y > 0.0;
    }
    else
    {
        _2410 = _2404;
    }
    bool _2416;
    if (_2410)
    {
        _2416 = v.y < 1.0;
    }
    else
    {
        _2416 = _2410;
    }
    if (_2416)
    {
        float _2426;
        if (last)
        {
            float2 param_83 = ((v - float2(0.5)) * float2(1.0, 0.439999997615814208984375)) - sun;
            float param_84 = t;
            float param_85 = 0.5;
            _2426 = onlyLit(param_83, param_84, param_85, T_LEN, T_BACK);
        }
        else
        {
            float _2442;
            if (light)
            {
                float2 param_86 = (v - float2(0.5)) * float2(1.0, 0.439999997615814208984375);
                float2 param_87 = sun;
                float param_88 = t;
                float param_89 = 0.5;
                _2442 = shown(param_86, param_87, param_88, param_89, v_117, MID, TURN);
            }
            else
            {
                _2442 = 1.0;
            }
            _2426 = _2442;
        }
        float param_90 = 3.400000095367431640625;
        float param_91 = 6.0;
        float param_92 = t;
        float param_93 = 0.3499999940395355224609375;
        float param_94 = 0.75;
        float param_95 = u;
        col += ((float3(0.0500000007450580596923828125, 0.0599999986588954925537109375, 0.07999999821186065673828125) + ((float3(1.0, 0.750299990177154541015625, 0.420159995555877685546875) * spot) * 0.2199999988079071044921875)) * ((((0.0 * uLogo.sample(uLogoSmplr, v, level(5.0)).x) * _2426) * ss(param_90, param_91, param_92)) * (1.0 - ss(param_93, param_94, param_95))));
    }
    return float4(col, hide);
}

fragment screenMain_out screenMain(constant Params& v_117 [[buffer(15)]], texture2d<float> uScene [[texture(0)]], texture2d<float> uCells [[texture(1)]], texture2d<float> uLogo [[texture(2)]], texture2d<float> uAtlas [[texture(3)]], texture2d<float> uGlyphs [[texture(4)]], sampler uSceneSmplr [[sampler(0)]], sampler uCellsSmplr [[sampler(1)]], sampler uLogoSmplr [[sampler(2)]], sampler uAtlasSmplr [[sampler(3)]], sampler uGlyphsSmplr [[sampler(4)]], float4 gl_FragCoord [[position]])
{
    screenMain_out out = {};
    float gWait = 0.0;
    float gP = 0.0;
    float gBack = 0.0;
    float2 px = float2(gl_FragCoord.x, v_117.uRes.y - gl_FragCoord.y);
    float T_LEN;
    spvUnsafeArray<float, 14> MID;
    spvUnsafeArray<float, 14> TURN;
    float T_BACK;
    setup(v_117, T_LEN, MID, TURN, T_BACK);
    float t = cycleT(v_117, T_LEN);
    float2 cell = px / v_117.uCell;
    float3 col = float3(0.0);
    float2 ci = floor(cell);
    bool _2519 = ci.x >= 0.0;
    bool _2525;
    if (_2519)
    {
        _2525 = ci.y >= 0.0;
    }
    else
    {
        _2525 = _2519;
    }
    bool _2533;
    if (_2525)
    {
        _2533 = ci.x < v_117.uGrid.x;
    }
    else
    {
        _2533 = _2525;
    }
    bool _2541;
    if (_2533)
    {
        _2541 = ci.y < v_117.uGrid.y;
    }
    else
    {
        _2541 = _2533;
    }
    bool inside = _2541;
    float cellPx = v_117.uCell.y;
    if (inside)
    {
        float4 c = uCells.read(uint2(int2(int(ci.x), int((v_117.uGrid.y - 1.0) - ci.y))), 0);
        float id = floor((c.w * 255.0) + 0.5);
        float param = id;
        float2 param_1 = cell - ci;
        float param_2 = cellPx;
        float g = letter(param, param_1, param_2, uAtlas, uAtlasSmplr);
        col = ((c.xyz * g) * 1.12000000476837158203125) + ((c.xyz * c.xyz) * 0.100000001490116119384765625);
        float2 uv = float2(cell.x / v_117.uGrid.x, 1.0 - (cell.y / v_117.uGrid.y));
        float2 param_3 = uv;
        float param_4 = 3.0;
        float2 param_5 = uv;
        float param_6 = 4.0;
        float2 param_7 = uv;
        float param_8 = 5.0;
        col += (((soft(param_3, param_4, uScene, uSceneSmplr) * 0.100000001490116119384765625) + (soft(param_5, param_6, uScene, uSceneSmplr) * 0.119999997317790985107421875)) + (soft(param_7, param_8, uScene, uSceneSmplr) * 0.14000000059604644775390625));
    }
    bool _2626 = t < 14.80000019073486328125;
    bool _2637;
    if (!_2626)
    {
        bool _2636;
        if (true)
        {
            _2636 = t > (T_BACK + 3.599999904632568359375);
        }
        else
        {
            _2636 = true;
        }
        _2637 = _2636;
    }
    else
    {
        _2637 = _2626;
    }
    if (_2637)
    {
        float2 param_9 = px;
        float param_10 = t;
        float4 o = logo(param_9, param_10, v_117, T_LEN, MID, TURN, T_BACK, uScene, uSceneSmplr, uAtlas, uAtlasSmplr, uGlyphs, uGlyphsSmplr, uLogo, uLogoSmplr);
        col = (col * (1.0 - o.w)) + o.xyz;
    }
    out.frag = float4(col, 1.0);
    return out;
}


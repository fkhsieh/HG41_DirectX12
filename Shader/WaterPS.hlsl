#include "Common.hlsl"
#include "Noise.hlsl"

PS_OUTPUT_GEOMETRY main(PS_INPUT input)
{
    PS_OUTPUT_GEOMETRY output = (PS_OUTPUT_GEOMETRY)0;

    float2 waveOffset = float2(Time * WaterSpeedX, Time * WaterSpeedZ);
    const float delta = 0.2f;
    float2 p = input.LocalPosition.xz;

    // 法線算出: 頂点と同じノイズ/時間を使用
    float dx =
        GetWaterHeight(p + float2(delta, 0.0f), WaterOctaves,
            waveOffset, WaterFrequency, WaterAmplitude, WaterLevel) -
        GetWaterHeight(p - float2(delta, 0.0f), WaterOctaves,
            waveOffset, WaterFrequency, WaterAmplitude, WaterLevel);
    float dz =
        GetWaterHeight(p + float2(0.0f, delta), WaterOctaves,
            waveOffset, WaterFrequency, WaterAmplitude, WaterLevel) -
        GetWaterHeight(p - float2(0.0f, delta), WaterOctaves,
            waveOffset, WaterFrequency, WaterAmplitude, WaterLevel);

    float3 worldNormal = normalize(float3(-dx, 2.0f * delta, -dz));
    output.Normal = float4(worldNormal, 1.0f);
    output.Position = input.WorldPosition;
    output.Position.a = 1.0f;
    output.Color = WaterColor;

    output.Material.r = 1.0f;  // AO
    output.Material.g = 0.2f;  // Roughness
    output.Material.b = 0.0f;  // Metallic
    output.Material.a = 1.0f;  // Lit
    return output;
}

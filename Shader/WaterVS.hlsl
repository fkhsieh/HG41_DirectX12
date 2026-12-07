#include "Common.hlsl"
#include "Noise.hlsl"

PS_INPUT main(VS_INPUT input)
{
    PS_INPUT output = (PS_INPUT)0;
    float4x4 wvp = mul(mul(World, View), Projection);

    // ノイズ空間で水面を移動させる
    float2 waveOffset = float2(Time * WaterSpeedX, Time * WaterSpeedZ);
    input.Position.y = GetWaterHeight(input.Position.xz, WaterOctaves,
        waveOffset, WaterFrequency, WaterAmplitude, WaterLevel);

    float4 position = float4(input.Position, 1.0f);
    output.Position = mul(position, wvp);
    output.WorldPosition = mul(position, World);
    output.LocalPosition = position;

    float4 normal = float4(input.Normal, 0.0f);
    output.Normal = mul(normal, World);
    output.TexCoord = input.TexCoord;
    output.Color = input.Color;
    return output;
}

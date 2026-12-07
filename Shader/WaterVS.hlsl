
#include "Common.hlsl"
#include "Noise.hlsl"

PS_INPUT main(VS_INPUT input)
{
    PS_INPUT output;

    float4x4 wvp;
    wvp = mul(World, View);
    wvp = mul(wvp, Projection);

    //input.Position.y = random2(input.Position.xz)*20;
    //input.Position.y = perlinNoise2(input.Position.xz) * 20;
    //input.Position.y = fbm2(input.Position.xz*0.01,3) * 100.0;
    //input.Position.y = GetWaterHeight(input.Position.xz,5,Time);

    //float2 waveOffset = float2(Time, Time);

    //input.Position.y = GetWaterHeight(
    //input.Position.xz, 5, waveOffset);
    
    
    float2 waveOffset = float2(
    Time * WaveSpeed,
    Time * WaveSpeed);

    input.Position.y = GetWaterHeight(
    input.Position.xz,
    WaterOctaves,
    waveOffset,
    WaterFrequency,
    WaveHeight,
    WaterLevel);

    
    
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

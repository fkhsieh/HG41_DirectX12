#include "Common.hlsl"
#include "Noise.hlsl"

PS_INPUT main(VS_INPUT input)
{
    PS_INPUT output = (PS_INPUT)0;

    float4x4 wvp = mul(mul(World, View), Projection);

    // FBM地形の高さ (ImGuiから調整)
    input.Position.y = GetHeight(input.Position.xz, TerrainOctaves,
        TerrainFrequency, TerrainAmplitude, TerrainBaseHeight);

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

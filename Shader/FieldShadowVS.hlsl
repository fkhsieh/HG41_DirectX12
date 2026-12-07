#include "Common.hlsl"
#include "Noise.hlsl"

PS_INPUT main(VS_INPUT input)
{
    PS_INPUT output = (PS_INPUT)0;
    float4x4 wvp = mul(mul(World, View), Projection);

    // Shadow and geometry must use the same terrain shape.
    input.Position.y = GetHeight(input.Position.xz, TerrainOctaves,
        TerrainFrequency, TerrainAmplitude, TerrainBaseHeight);

    float4 position = float4(input.Position, 1.0f);
    output.Position = mul(position, wvp);
    // ShadowPS currently interprets WorldPosition as the light clip position.
    output.WorldPosition = output.Position;
    output.LocalPosition = position;
    float4 normal = float4(input.Normal, 0.0f);
    output.Normal = mul(normal, World);
    output.TexCoord = input.TexCoord;
    output.Color = input.Color;
    return output;
}

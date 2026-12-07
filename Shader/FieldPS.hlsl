#include "Common.hlsl"
#include "Noise.hlsl"

PS_OUTPUT_GEOMETRY main(PS_INPUT input)
{
    PS_OUTPUT_GEOMETRY output = (PS_OUTPUT_GEOMETRY)0;

    output.Color = input.Color * TerrainColor;

    // 法線算出: 高さ生成と同じFBMパラメータを使用
    const float delta = 0.2f;
    float2 p = input.LocalPosition.xz;
    float dx =
        GetHeight(p + float2(delta, 0.0f), TerrainOctaves,
            TerrainFrequency, TerrainAmplitude, TerrainBaseHeight) -
        GetHeight(p - float2(delta, 0.0f), TerrainOctaves,
            TerrainFrequency, TerrainAmplitude, TerrainBaseHeight);
    float dz =
        GetHeight(p + float2(0.0f, delta), TerrainOctaves,
            TerrainFrequency, TerrainAmplitude, TerrainBaseHeight) -
        GetHeight(p - float2(0.0f, delta), TerrainOctaves,
            TerrainFrequency, TerrainAmplitude, TerrainBaseHeight);

    float3 worldNormal = normalize(float3(-dx, 2.0f * delta, -dz));
    output.Normal = float4(worldNormal, 1.0f);

    output.Position = input.WorldPosition;
    output.Position.a = 1.0f;
    output.Material = TextureMaterial.Sample(Sampler, input.TexCoord);
    output.Material.a = Material.Lit ? 1.0f : 0.0f;
    return output;
}

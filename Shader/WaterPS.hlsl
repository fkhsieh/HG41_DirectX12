#include "Common.hlsl"
#include "Noise.hlsl"


PS_OUTPUT_GEOMETRY main(PS_INPUT input)
{
    PS_OUTPUT_GEOMETRY output;
 
    //ñ@ê¸éZèo
    float dx = GetWaterHeight(input.WorldPosition.xz + float2(0.2, 0.0), 8,Time)
             - GetWaterHeight(input.WorldPosition.xz - float2(0.2, 0.0), 8, Time);

    float dz = GetWaterHeight(input.WorldPosition.xz + float2(0.0, 0.2), 8, Time)
             - GetWaterHeight(input.WorldPosition.xz - float2(0.0, 0.2), 8, Time);

    float3 worldNormal = float3(-dx, 0.2f, -dz);
    worldNormal = normalize(worldNormal);

    output.Normal = float4(worldNormal, 1.0f);

    //output.Normal = input.Normal;
    //output.Normal.a = 1.0f;

    output.Position = input.WorldPosition;
    output.Position.a = 1.0f;

    output.Material = TextureMaterial.Sample(Sampler, input.TexCoord);

    //output.Material.r = Material.Metallic;
    //output.Material.g = Material.Roughness;
    //output.Material.b = Material.Specular;
    output.Material.a = Material.Lit;
    output.Color = float4(0.05f, 0.2f, 0.2f, 1.0f);
    return output;
}

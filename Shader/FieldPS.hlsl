#include "Common.hlsl"
#include "Noise.hlsl"


PS_OUTPUT_GEOMETRY main(PS_INPUT input)
{
    PS_OUTPUT_GEOMETRY output;

    //output.Color = TextureBaseColor.Sample(Sampler, input.TexCoord);
    output.Color = input.Color;
 
    //ñ@ê¸éZèo
    float dx = GetHeight(input.WorldPosition.xz + float2(0.2, 0.0), 10)
             - GetHeight(input.WorldPosition.xz - float2(0.2, 0.0), 10);

    float dz = GetHeight(input.WorldPosition.xz + float2(0.0, 0.2), 10)
             - GetHeight(input.WorldPosition.xz - float2(0.0, 0.2), 10);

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

    return output;
}

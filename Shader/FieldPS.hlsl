#include "Common.hlsl"
#include "Noise.hlsl"


PS_OUTPUT_GEOMETRY main(PS_INPUT input)
{
    PS_OUTPUT_GEOMETRY output;   
    output.Color = input.Color;
//{ 
//        //output.Color = TextureBaseColor.Sample(Sampler, input.TexCoord);
//   
 
//    //ñ@ê¸éZèo
//    float dx = GetHeight(input.WorldPosition.xz + float2(0.2, 0.0), 10)
//             - GetHeight(input.WorldPosition.xz - float2(0.2, 0.0), 10);

//    float dz = GetHeight(input.WorldPosition.xz + float2(0.0, 0.2), 10)
//             - GetHeight(input.WorldPosition.xz - float2(0.0, 0.2), 10);

//    float3 worldNormal = float3(-dx, 0.2f, -dz);
//    worldNormal = normalize(worldNormal);

//    output.Normal = float4(worldNormal, 1.0f);

//    //output.Normal = input.Normal;
//    //output.Normal.a = 1.0f;
//}
   
    const float d = 2.0f;
    float2 p = input.LocalPosition.xz;

    float dx =
    GetHeight(
        p + float2(d, 0.0f),
        TerrainOctaves,
        TerrainFrequency,
        TerrainHeight)
    -
    GetHeight(
        p - float2(d, 0.0f),
        TerrainOctaves,
        TerrainFrequency,
        TerrainHeight);

    float dz =
    GetHeight(
        p + float2(0.0f, d),
        TerrainOctaves,
        TerrainFrequency,
        TerrainHeight)
    -
    GetHeight(
        p - float2(0.0f, d),
        TerrainOctaves,
        TerrainFrequency,
        TerrainHeight);

    float3 worldNormal =
    normalize(float3(-dx, 2.0f * d, -dz));

    output.Normal = float4(worldNormal, 1.0f);


    output.Position = input.WorldPosition;
    output.Position.a = 1.0f;

    output.Material = TextureMaterial.Sample(Sampler, input.TexCoord);

    //output.Material.r = Material.Metallic;
    //output.Material.g = Material.Roughness;
    //output.Material.b = Material.Specular;
    output.Material.a = Material.Lit;

    return output;
}

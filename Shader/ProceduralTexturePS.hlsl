
#include "Common.hlsl"
#include "Noise.hlsl"

PS_OUTPUT_GEOMETRY main(PS_INPUT input)
{
    PS_OUTPUT_GEOMETRY output;

    //output.Color = TextureBaseColor.Sample(Sampler, input.TexCoord);
    
    //output.Color.rgb = fmod(floor(input.TexCoord.x * 5.0 + input.TexCoord.y*5.0), 2.0);
    
    //float len = distance(input.TexCoord, float2(1.0, 1.0));
    //output.Color.rgb = fmod(floor(len * 5.0), 2.0);
    
    //output.Color.rgb = random2(input.TexCoord * 1.0);
    
    //output.Color.rgb = valueNoise2(input.TexCoord * 10.0);

    //float noise = perlinNoise2(input.TexCoord * 10.0) * 0.5 + 0.5;
    //output.Color.rgb = noise;

   // float noise = fbm2(input.TexCoord * 10.0, 5) * 0.5 + 0.5;

    //ñÿñ⁄    
    //float wood = sin(noise * 1000.0) * 0.5 + 0.5;
    //output.Color.rgb = lerp(float3(0.2, 0.1, 0.0)
    //, float3(0.8, 0.6, 0.5), wood);
    
    //âä
    
    //â_
    
    //float noise = fbm2(input.TexCoord * 1.0, 8) * 5.0 + 0.5;
    //float cloud = saturate(noise);
    //output.Color.rgb = lerp(float3(0.2, 0.2, 1.0), float3(1.0, 1.0, 1.0), cloud);
    
    
    
    //â_3D
    float noise = fbm3(input.LocalPosition.xyz * 1.0, 8) * 5.0 + 0.5;
    float cloud = saturate(noise);
    output.Color.rgb = lerp(float3(0.2, 0.2, 1.0),
                            float3(1.0, 1.0, 1.0), cloud);
    
    //ëÂóùêŒ
//    float3 p = input.LocalPosition.xyz;

//    float noise = fbm3(p * 1.5f, 6);

//    float detail = perlinNoise3(p * 5.0f);

//    float marble = sin(p.x * 6.0f +
//    noise * 14.0f +detail * 2.0f) * 0.5f + 0.5f;

//    marble = smoothstep(0.25f,0.85f, marble);

//    output.Color.rgb = lerp(
//    float3(0.15f, 0.17f, 0.2f),
//    float3(0.9f, 0.9f, 0.85f),
//    marble);
    
    //float voronoi = voronoi2(input.TexCoord * 5.0);
    //output.Color.rgb = voronoi;
    //
    
    
    
    
    output.Color.a = 1.0f;
    
    float3 N = normalize(input.Normal);
    
    float3 dp1 = ddx(input.WorldPosition.xyz);
    float3 dp2 = ddy(input.WorldPosition.xyz);
    
    float2 duv1 = ddx(input.TexCoord);
    float2 duv2 = ddy(input.TexCoord);
    
    float3 T = normalize(dp1 * duv2.y - dp2 * duv1.y);
    float3 B = normalize(-dp1 * duv2.x + dp2 * duv1.x);
    
    T = normalize(T - N * dot(N, T));
    B = normalize(cross(N,T));
    
    float3 normalMap = TextureNormal.Sample(Sampler, input.TexCoord).rgb;
    float3 tangentNormal = normalize(normalMap * 2.0 - 1.0);
    
    float3 worldNormal = tangentNormal.x * T + tangentNormal.y * B + tangentNormal.z * N;
    
    worldNormal = normalize(worldNormal);
    
    //output.Normal = float4(worldNormal, 1.0f);
    output.Normal = input.Normal;
    
    output.Position = input.WorldPosition;
    output.Position.a = 1.0f;
    
    //output.Material = TextureMaterial.Sample(Sampler, input.TexCoord);
    output.Material.r = Material.Metallic;
    output.Material.g = Material.Roughness;
    output.Material.b = Material.Specular;
    output.Material.a = Material.Lit;
    
    return output;
}
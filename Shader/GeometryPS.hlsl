
#include "Common.hlsl"



PS_OUTPUT_GEOMETRY main(PS_INPUT input)
{
    PS_OUTPUT_GEOMETRY output;

	output.Color = TextureBaseColor.Sample(Sampler, input.TexCoord);
    
    
    // ワールド空間法線
    float3 N = normalize(input.Normal);

    // ワールド座標の微分
    float3 dp1 = ddx(input.WorldPosition.xyz);
    float3 dp2 = ddy(input.WorldPosition.xyz);

    // UVの微分
    float2 duv1 = ddx(input.TexCoord);
    float2 duv2 = ddy(input.TexCoord);

    // Tangent / Binormalを計算
    float3 T = normalize(dp1 * duv2.y - dp2 * duv1.y);
    float3 B = normalize(-dp1 * duv2.x + dp2 * duv1.x);

    // 直交化
    T = normalize(T - N * dot(N, T));
    B = normalize(cross(N, T));

    // 法線マップ
    float3 normalMap = TextureNormal.Sample(Sampler, input.TexCoord).rgb;
    float3 tangentNormal = normalize(normalMap * 2.0f - 1.0f);

    // 接線空間 → ワールド空間
    float3 worldNormal =
        tangentNormal.x * T +
        tangentNormal.y * B +
        tangentNormal.z * N;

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

#include "Common.hlsl"

PS_OUTPUT main(PS_INPUT input)
{
    PS_OUTPUT output;

    float4 baseColor = TextureBaseColor.Sample(Sampler, input.TexCoord);
   
    //ブルームバッファ合成
    float4 bloom = TextureEnvironment.Sample(Sampler, input.TexCoord);
    baseColor.rgb += pow(bloom.rgb, 1.0) * 1.0;
    
    // 露出補正
    baseColor.rgb *= Exposure;
    
    //トーンマッピング（Reinhard）
    baseColor.rgb = baseColor.rgb / (1.0 + baseColor.rgb);
    
    // 彩度変更
    float gray = dot(baseColor.rgb, float3(0.299, 0.587, 0.114));
    baseColor.rgb = lerp(float3(gray, gray, gray), baseColor.rgb, 1.0);
    
    //ガンマ補正
    baseColor.rgb = pow(baseColor.rgb, 1.0 / 0.3);
    
    output.Color.rgb = baseColor.rgb;
    output.Color.a = 1.0f;

    return output;
}
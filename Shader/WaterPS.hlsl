//#include "Common.hlsl"
//#include "Noise.hlsl"


//PS_OUTPUT_GEOMETRY main(PS_INPUT input)
//{
//    PS_OUTPUT_GEOMETRY output;
 
//    //法線算出
//    float dx = GetWaterHeight(input.WorldPosition.xz + float2(0.2, 0.0), 8,Time)
//             - GetWaterHeight(input.WorldPosition.xz - float2(0.2, 0.0), 8, Time);

//    float dz = GetWaterHeight(input.WorldPosition.xz + float2(0.0, 0.2), 8, Time)
//             - GetWaterHeight(input.WorldPosition.xz - float2(0.0, 0.2), 8, Time);

//    float3 worldNormal = float3(-dx, 0.2f, -dz);
//    worldNormal = normalize(worldNormal);

//    output.Normal = float4(worldNormal, 1.0f);

//    //output.Normal = input.Normal;
//    //output.Normal.a = 1.0f;

//    output.Position = input.WorldPosition;
//    output.Position.a = 1.0f;

//    output.Material = TextureMaterial.Sample(Sampler, input.TexCoord);

//    //output.Material.r = Material.Metallic;
//    //output.Material.g = Material.Roughness;
//    //output.Material.b = Material.Specular;
//    output.Material.a = Material.Lit;
//    output.Color = float4(0.05f, 0.2f, 0.2f, 1.0f);
//    return output;
//}

#include "Common.hlsl"
#include "Noise.hlsl"

PS_OUTPUT_GEOMETRY main(PS_INPUT input)
{
    PS_OUTPUT_GEOMETRY output =
        (PS_OUTPUT_GEOMETRY) 0;

    //====================================
    // 水面アニメーション
    //====================================
    //float2 waveOffset = float2(Time, Time);

    //float2 waveOffset =
    //float2(Time * WaveSpeed, Time * WaveSpeed);
    
    //const float delta = 2.0f;
    //float2 p = input.LocalPosition.xz;

    //float dx =
    //    GetWaterHeight(
    //        p + float2(delta, 0.0f), 5, waveOffset)
    //    - GetWaterHeight(
    //        p - float2(delta, 0.0f), 5, waveOffset);

    //float dz =
    //    GetWaterHeight(
    //        p + float2(0.0f, delta), 5, waveOffset)
    //    - GetWaterHeight(
    //        p - float2(0.0f, delta), 5, waveOffset);

    //float3 N = normalize(
    //    float3(-dx, 2.0f * delta, -dz)
    //);

    float2 waveOffset = float2(
    Time * WaveSpeed,
    Time * WaveSpeed
);
    
    const float delta = 2.0f;
    float2 p = input.LocalPosition.xz;

    float dx =
    GetWaterHeight(
        p + float2(delta, 0.0f),
        WaterOctaves, waveOffset,
        WaterFrequency, WaveHeight, WaterLevel)
    -
    GetWaterHeight(
        p - float2(delta, 0.0f),
        WaterOctaves, waveOffset,
        WaterFrequency, WaveHeight, WaterLevel);

    float dz =
    GetWaterHeight(
        p + float2(0.0f, delta),
        WaterOctaves, waveOffset,
        WaterFrequency, WaveHeight, WaterLevel)
    -
    GetWaterHeight(
        p - float2(0.0f, delta),
        WaterOctaves, waveOffset,
        WaterFrequency, WaveHeight, WaterLevel);

    float3 N = normalize(
    float3(-dx, 2.0f * delta, -dz));

    
    //====================================
    // テクスチャ座標
    //====================================
    float2 uv = input.TexCoord * 0.05f;

    // 細かい波紋を時間で移動させる
    //float2 normalUV = uv +
    //    float2(Time * 0.01f, Time * 0.005f);
    float2 normalUV = uv +
    float2(
        Time * 0.01f * WaveSpeed,
        Time * 0.005f * WaveSpeed);
    //====================================
    // ノーマルマップ
    //====================================
    float3 mapNormal =
        TextureNormal.Sample(Sampler, normalUV).rgb;

    // [0,1] から [-1,1] に変換
    mapNormal = mapNormal * 2.0f - 1.0f;

    // OpenGL Y+ -> DirectX Y- (必要な場合)
    mapNormal.y = -mapNormal.y;

    // ノーマル強度
    float normalStrength = NormalStrength;
    mapNormal.xy *= normalStrength;

    mapNormal.z = sqrt(saturate(
        1.0f - dot(mapNormal.xy, mapNormal.xy)
    ));

    //====================================
    // 接線空間からワールド空間へ変換
    //====================================
    float3 dpdx = ddx(input.WorldPosition.xyz);
    float3 dpdy = ddy(input.WorldPosition.xyz);

    float2 duvdx = ddx(uv);
    float2 duvdy = ddy(uv);

    float3 T = dpdx * duvdy.y - dpdy * duvdx.y;
    T = normalize(T - N * dot(N, T));

    float3 B = normalize(cross(N, T));

    float3 worldNormal = normalize(
        T * mapNormal.x +
        B * mapNormal.y +
        N * mapNormal.z
    );

    output.Normal = float4(worldNormal, 1.0f);

    //====================================
    // ワールド座標
    //====================================
    output.Position = input.WorldPosition;
    output.Position.a = 1.0f;

    //====================================
    // 水面カラーテクスチャ
    //====================================
    float4 waterTexture =
        TextureBaseColor.Sample(Sampler, uv);

    float4 baseWaterColor =
        float4(0.05f, 0.2f, 0.2f, 1.0f);

    output.Color = lerp(
        baseWaterColor,
        waterTexture,
        0.4f
    );

    output.Color.a = 1.0f;

    //====================================
    // 水面マテリアル
    //====================================
    output.Material.r = 1.0f; // AO
    output.Material.g = WaterRoughness; // Roughness
    output.Material.b = 0.0f; // Metallic
    output.Material.a = 1.0f; // Lit

    return output;
}

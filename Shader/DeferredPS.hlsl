
#include "Common.hlsl"


// 3x3 Percentage Closer Filtering
float CalculateShadowPCF(float4 worldPosition, float3 worldNormal)
{
    float4x4 lightVP = mul(LightView, LightProjection);
    float4 shadowPos = mul(worldPosition, lightVP);

    if (shadowPos.w <= 0.0f)
        return 1.0f;

    shadowPos.xy /= shadowPos.w;

    // シャドウマップ生成時の深度変換に合わせる
    shadowPos.z /= 10.0f;

    float2 shadowTexCoord;
    shadowTexCoord.x = shadowPos.x * 0.5f + 0.5f;
    shadowTexCoord.y = -shadowPos.y * 0.5f + 0.5f;

    if (shadowTexCoord.x < 0.0f || shadowTexCoord.x > 1.0f ||
        shadowTexCoord.y < 0.0f || shadowTexCoord.y > 1.0f ||
        shadowPos.z < 0.0f || shadowPos.z > 1.0f)
    {
        return 1.0f;
    }

    uint shadowWidth;
    uint shadowHeight;
    TextureShadow.GetDimensions(shadowWidth, shadowHeight);

    float2 texelSize = 1.0f / float2(shadowWidth, shadowHeight);

    float3 lightDirection = normalize(LightDirection.xyz);
    float ndl = saturate(dot(normalize(worldNormal), lightDirection));

    float minBias = 0.0005f;
    float slopeBias = 0.0020f;
    float bias = max(minBias, slopeBias * (1.0f - ndl));

    float shadow = 0.0f;

    [unroll]
    for (int y = -1; y <= 1; ++y)
    {
        [unroll]
        for (int x = -1; x <= 1; ++x)
        {
            float2 offset = float2(x, y) * texelSize;

            float sampledDepth =
                TextureShadow.SampleLevel(
                    Sampler,
                    shadowTexCoord + offset,
                    0.0f
                ).r;

            shadow +=
                (shadowPos.z - bias <= sampledDepth) ? 1.0f : 0.0f;
        }
    }

    return shadow / 9.0f;
}


PS_OUTPUT main(PS_INPUT input)
{
    PS_OUTPUT output;

    // Gバッファから情報を取り出す
    float4 baseColor = TextureBaseColor.Sample(Sampler, input.TexCoord);
    float4 normal = TextureNormal.Sample(Sampler, input.TexCoord);
    float4 position = TexturePosition.Sample(Sampler, input.TexCoord);
    float4 material = TextureMaterial.Sample(Sampler, input.TexCoord);

    // 法線正規化
    normal.xyz = normalize(normal.xyz);

    // PCFソフトシャドウ
    float shadow = CalculateShadowPCF(position, normal.xyz);

    // ライティング計算なし
    bool lit = material.a;

    if (!lit)
    {
        output.Color = baseColor;
        return output;
    }

    // PBRパラメータ
    float ao = material.r;
    float roughness = material.g;
    float metallic = material.b;
    float3 f0 = lerp(0.04f, baseColor.rgb, metallic);

    // 視線ベクトル
    float3 eye = normalize(CameraPosition.xyz - position.xyz);

    // 視線反射ベクトル
    float3 refVector = -reflect(eye, normal.xyz);

    // ライト方向
    float3 lightDirection = normalize(LightDirection.xyz);

    // 拡散反射
    float3 diffuse = 0.0f;
    {
        // 正規化ランバート
        float3 light =
            LightColor.rgb *
            saturate(dot(lightDirection, normal.xyz));

        light *= shadow;

        // 環境光（IBL）
        float2 iblTexCoord;
        iblTexCoord.x =
            -atan2(normal.x, normal.z) / (PI * 2.0f);

        iblTexCoord.y =
            acos(clamp(normal.y, -1.0f, 1.0f)) / PI;

        light +=
            TextureEnvironment.SampleLevel(
                Sampler,
                iblTexCoord,
                9.0f
            ).rgb * ao;

        diffuse = light * baseColor.rgb / PI;
    }

    // 鏡面反射
    float3 specular = 0.0f;
    {
        // Cook-Torrance GGX
        float alpha = roughness * roughness;
        float alpha2 = alpha * alpha;

        float3 h = normalize(lightDirection + eye);

        float ndh = saturate(dot(normal.xyz, h));
        float ndv = saturate(dot(normal.xyz, eye));
        float ndl = saturate(dot(normal.xyz, lightDirection));
        float vdh = saturate(dot(eye, h));

        float k =
            (roughness + 1.0f) *
            (roughness + 1.0f) / 8.0f;

        float g1v =
            ndv / (ndv * (1.0f - k) + k);

        float g1l =
            ndl / (ndl * (1.0f - k) + k);

        float denominator =
            ndh * ndh * (alpha2 - 1.0f) + 1.0f;

        float d =
            alpha2 /
            max(PI * denominator * denominator, 0.0001f);

        float g = g1v * g1l;

        float3 f =
            f0 +
            (1.0f - f0) *
            pow(
                2.0f,
                (-5.55473f * vdh - 6.98316f) * vdh
            );

        specular =
            d * g * f /
            (4.0f * ndv * ndl + 0.001f) *
            LightColor.rgb;

        specular *= shadow;

        // 環境マッピング
        float2 iblTexCoord;
        iblTexCoord.x =
            -atan2(refVector.x, refVector.z) / (PI * 2.0f);

        iblTexCoord.y =
            acos(clamp(refVector.y, -1.0f, 1.0f)) / PI;

        specular +=
            f *
            TextureEnvironment.SampleLevel(
                Sampler,
                iblTexCoord,
                roughness * 16.0f
            ).rgb *
            0.5f *
            ao;
    }

    output.Color.rgb =
        diffuse * (1.0f - metallic) + specular;

    output.Color.a = 1.0f;

    return output;
}



/*
#include "Common.hlsl"


PS_OUTPUT main(PS_INPUT input)
{
    PS_OUTPUT output;

    //Gバッファから情報を取り出す
    float4 baseColor = TextureBaseColor.Sample(Sampler, input.TexCoord);
    float4 normal = TextureNormal.Sample(Sampler, input.TexCoord);
    float4 position = TexturePosition.Sample(Sampler, input.TexCoord);
    float4 material = TextureMaterial.Sample(Sampler, input.TexCoord);
    
    //シャドウマッピング
    float4x4 lightVP = mul(LightView, LightProjection);
    float4 shadowPos = mul(position, lightVP);
    shadowPos.xy /= shadowPos.w;
    shadowPos.z /= 10.0;
    
    float2 shadowTexCoord;
    shadowTexCoord.x = shadowPos.x * 0.5f + 0.5f;
    shadowTexCoord.y = -shadowPos.y * 0.5f + 0.5f;

    float z = TextureShadow.Sample(Sampler, shadowTexCoord);
        
    float shadow = 1.0;
    if (z + 0.001 < shadowPos.z)
        shadow = 0.0;
    
    if (shadowTexCoord.x < 0.01 || 0.99 < shadowTexCoord.x ||
        shadowTexCoord.y < 0.01 || 0.99 < shadowTexCoord.y)
        shadow = 1.0;
    
    
    //ライティング計算無し
        bool lit = material.a;
    if (!lit)
    {
        output.Color = baseColor * 1.0;
        return output;
    }
    
    //PBRパラメータ
    float ao = material.r; //アンビエントオクルージョン
    float roughness = material.g; //表面の粗さ
    float metallic = material.b; //金属
    float3 f0 = lerp(0.04, baseColor.rgb, metallic);

    //視線ベクトル
    float3 eye = CameraPosition.xyz - position.xyz;
    eye = normalize(eye);

    //視線反射ベクトル
    float3 refVector = -reflect(eye, normal.xyz);

    //ライト方向正規化
    float3 lightDirection = normalize(LightDirection.xyz);
    
    //法線正規化
    normal.xyz = normalize(normal.xyz);
      
    //拡散反射
    float3 diffuse = 0.0;
    {
        //正規化ランバート
        float3 light = LightColor.rgb * saturate(dot(lightDirection, normal.xyz));
        light *= shadow;
        
        //環境光（IBL）
        float2 iblTexCoord;
        iblTexCoord.x = -atan2(normal.x, normal.z) / (PI * 2);
        iblTexCoord.y = acos(normal.y) / PI;
        light += TextureEnvironment.SampleLevel(Sampler, iblTexCoord, 9) * 1.0 * ao;

        diffuse = light * baseColor.rgb / PI;
    }
    
    //鏡面反射
    float3 specular = 0.0;
    {
        //クックトランス・マイクロファセット（GGX）
        float alpha = roughness * roughness;
        float alpha2 = alpha * alpha;
        float3 h = normalize(lightDirection + eye); //ハーフベクトル
        float ndh = saturate(dot(normal.xyz, h));
        float ndv = saturate(dot(normal.xyz, eye));
        float ndl = saturate(dot(normal.xyz, lightDirection));
        float vdh = saturate(dot(eye, h));
        float k = (roughness + 1) * (roughness + 1) / 8.0;
        float g1v = ndv / (ndv * (1.0 - k) + k);
        float g1l = ndl / (ndl * (1.0 - k) + k);

        float d = alpha2 /
            (PI * pow(ndh * ndh * (alpha2 - 1.0) + 1.0, 2.0));
        
        float g = g1v * g1l;
        
        float3 f = f0 + (1.0 - f0) *
             pow(2.0, (-5.55473 * vdh - 6.98316) * vdh);
        
        specular = d * g * f / (4.0 * ndv * ndl + 0.001) * LightColor.rgb;
        specular *= shadow;
        
        //環境光（IBL）→環境マッピング
        float2 iblTexCoord;
        iblTexCoord.x = -atan2(refVector.x, refVector.z) / (PI * 2);
        iblTexCoord.y = acos(refVector.y) / PI;
        specular += f * TextureEnvironment.SampleLevel(Sampler, iblTexCoord, roughness * 16).rgb * 0.5 * ao;

    }
    
    output.Color.rgb = diffuse * (1.0 - metallic) + specular;
    output.Color.a = 1.0;
    
    return output;
}
*/



/*    
    //ライティング（ランバート拡散照明）
    //output.Color = baseColor * saturate(dot(lightDirection, normal.xyz));
    
    //正規化ランバート
    output.Color.rgb = baseColor.rgb * LightColor.rgb *
                    saturate(dot(lightDirection, normal.xyz));
    output.Color.rgb /= PI;
    
    //ハーフランバート
    //output.Color = baseColor * (dot(lightDirection, normal.xyz) * 0.5 + 0.5);

    //リムライト
    //float lim = saturate(1.0 - dot(eye, normal.xyz));
    //output.Color += pow(lim, 1.5) * 0.5;
    
    //アニメ塗
    //if (dot(lightDirection, normal.xyz) < 0.0)
    //    output.Color = baseColor * float4(0.6, 0.4, 0.4, 1.0);
    //else
    //    output.Color = baseColor;
    
    //輪郭線
    //if (dot(eye, normal.xyz) < 0.2)
    //    output.Color = float4(0.3f, 0.2f, 0.2f, 1.0f);
    
    
    
    //スペキュラー（フォン反射）
    
    
    //視線の反射ベクトル
    float3 refEye = reflect(-eye, normal.xyz);
    
    //スペキュラー
    float specular = dot(refEye, lightDirection);
    specular = saturate(specular);
    specular = pow(specular, 10.0f) * 0.3;
    
    //output.Color.rgb += specular;
        
    //できたら
    
    //ハーフランバート
    //トゥーン（アニメ塗、輪郭描画）
    //リムライティング
    
    //環境マッピング
    //フレネル
    
    //ImGUIで各種コントロール
    //3Dモデル変更
    
    //法線マッピング
    
    //マテリアルバッファ
    //Gバッファ圧縮 
    
*/
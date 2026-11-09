#include "Common.hlsl"

PS_OUTPUT main(PS_INPUT input)
{
    PS_OUTPUT output;

    uint width, height;
    TextureBaseColor.GetDimensions(width, height);

    float2 texelSize = 2.0f / float2(width, height);
    float2 uv = input.TexCoord;

    static const float kernel[9] =
    {
        1, 8, 28, 56, 70,
        56, 28, 8, 1
    };

    float4 color = 0.0f;
    float weightSum = 0.0f;

    [unroll]
    for (int y = -4; y <= 4; y++)
    {
        [unroll]
        for (int x = -4; x <= 4; x++)
        {
            float weight =
                kernel[x + 4] *
                kernel[y + 4];

            color += TextureBaseColor.Sample(
                Sampler,
                uv + float2(x, y) * texelSize
            ) * weight;

            weightSum += weight;
        }
    }

    output.Color = color / weightSum;

    return output;
}
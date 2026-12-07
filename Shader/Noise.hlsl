
float random2(in float2 vec)
{
    return frac(sin(dot(vec, float2(12.9898, 78.233))) * 43758.5453);
}

float2 random22(in float2 vec)
{
    vec = float2(dot(vec, float2(127.1, 311.7)), dot(vec, float2(269.5, 183.3)));
    
    return frac(sin(vec) * 43758.5453);
}

float3 random33(in float3 vec)
{
    vec = float3(dot(vec, float3(127.1, 311.7, 326.4)),
                 dot(vec, float3(269.5, 183.3, 138.2)),
                 dot(vec, float3(75.1, 432.7, 612.2)));
    
    return frac(sin(vec) * 43758.5453123);
}



float valueNoise2(in float2 vec)
{
    float2 ivec = floor(vec);
    float2 fvec = frac(vec);
    float a = random2(ivec + float2(0.0, 0.0));
    float b = random2(ivec + float2(1.0, 0.0));
    float c = random2(ivec + float2(0.0, 1.0));
    float d = random2(ivec + float2(1.0, 1.0));
    float2 u = smoothstep(0.0, 1.0, fvec);
    return lerp(lerp(a, b, fvec.x), lerp(c, d, fvec.x), fvec.y);
}

float perlinNoise2(in float2 vec)
{
    float2 ivec = floor(vec);
    float2 fvec = frac(vec);
    
    float a = dot(random22(ivec + float2(0.0, 0.0)) * 2.0 - 1.0, fvec - float2(0.0, 0.0));
    float b = dot(random22(ivec + float2(1.0, 0.0)) * 2.0 - 1.0, fvec - float2(1.0, 0.0));
    float c = dot(random22(ivec + float2(0.0, 1.0)) * 2.0 - 1.0, fvec - float2(0.0, 1.0));
    float d = dot(random22(ivec + float2(1.0, 1.0)) * 2.0 - 1.0, fvec - float2(1.0, 1.0));
    
    fvec = smoothstep(0.0, 1.0, fvec);
    
    return lerp(lerp(a, b, fvec.x), lerp(c, d, fvec.x), fvec.y);
}

float perlinNoise3(in float3 vec)
{
    float3 ivec = floor(vec);
    float3 fvec = frac(vec);
    
    float a = dot(random33(ivec + float3(0.0, 0.0, 0.0)) * 2.0 - 1.0, fvec - float3(0.0, 0.0, 0.0));
    float b = dot(random33(ivec + float3(1.0, 0.0, 0.0)) * 2.0 - 1.0, fvec - float3(1.0, 0.0, 0.0));
    float c = dot(random33(ivec + float3(0.0, 1.0, 0.0)) * 2.0 - 1.0, fvec - float3(0.0, 1.0, 0.0));
    float d = dot(random33(ivec + float3(1.0, 1.0, 0.0)) * 2.0 - 1.0, fvec - float3(1.0, 1.0, 0.0));
    
    float e = dot(random33(ivec + float3(0.0, 0.0, 1.0)) * 2.0 - 1.0, fvec - float3(0.0, 0.0, 1.0));
    float f = dot(random33(ivec + float3(1.0, 0.0, 1.0)) * 2.0 - 1.0, fvec - float3(1.0, 0.0, 1.0));
    float g = dot(random33(ivec + float3(0.0, 1.0, 1.0)) * 2.0 - 1.0, fvec - float3(0.0, 1.0, 1.0));
    float h = dot(random33(ivec + float3(1.0, 1.0, 1.0)) * 2.0 - 1.0, fvec - float3(1.0, 1.0, 1.0));
    
    fvec = smoothstep(0.0, 1.0, fvec);
    
    float v1 = lerp(lerp(a, b, fvec.x), lerp(c, d, fvec.x), fvec.y);
    float v2 = lerp(lerp(e, f, fvec.x), lerp(g, h, fvec.x), fvec.y);
    
    return lerp(v1, v2, fvec.z);

}


//フラクタルパーリンノイズ
float fbm2(in float2 vec, in int octave, in float2 offset)
{
    float value = 0.0;
    float amplitude = 0.5;

    for (int i = 0; i < octave; i++)
    {
        value += amplitude * perlinNoise2(vec + offset);
        vec *= 2.0;
        amplitude *= 0.5;
    }

    return value;
}


// Version without a moving noise offset.
float fbm2(in float2 vec, in int octave)
{
    return fbm2(vec, octave, float2(0.0f, 0.0f));
}

float fbm3(in float3 vec, int octaves)
{
    float value = 0.0;
    float amplitude = 0.5;
    
    for (int i = 0; i < octaves; i++)
    {
        value += amplitude * perlinNoise3(vec);
        vec *= 2.0;
        amplitude *= 0.5;
    }
    
    return value;
}



float voronoi2(in float2 vec)
{
    float2 ivec = floor(vec);
    float2 fvec = frac(vec);
    
    float value = 1.0;
    
    for (int y = -1; y <= 1; y++)
    {
        for (int x = -1; x <= 1; x++)
        {
            float2 offset = float2(x, y);
            
            float2 position;
            position = random22(ivec + offset);
            
            float dist = distance(position + offset, fvec);
            
            value = min(value, dist);
        }
    }
    
    return value;
}



float GetHeight(in float2 vec, in int octave)
{
    return fbm2(vec * 0.001, octave) * 1000.0;
}


float GetWaterHeight(in float2 vec, in int octave, in float2 offset)
{
    return fbm2(vec * 0.01, octave, offset) * 100.0;
}

// Adjustable FBM terrain height. The original 2-parameter GetHeight remains available.
float GetHeight(in float2 vec, in int octave,
                in float frequency, in float amplitude, in float baseHeight)
{
    return baseHeight + fbm2(vec * frequency, octave) * amplitude;
}

// Adjustable FBM water height. Offset is expressed in noise-space units.
float GetWaterHeight(in float2 vec, in int octave, in float2 offset,
                     in float frequency, in float amplitude, in float waterLevel)
{
    return waterLevel + fbm2(vec * frequency, octave, offset) * amplitude;
}

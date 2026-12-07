#include "Common.hlsl"
#include "Noise.hlsl"


PS_OUTPUT main(PS_INPUT input)
{
    PS_OUTPUT output;

    output.Color = input.WorldPosition.z/1.0;
    return output;
}


#include "Common.hlsl"



PS_OUTPUT main(PS_INPUT input)
{
	PS_OUTPUT output;

	output.Color.r = input.WorldPosition.z / 10.0;

	return output;
}

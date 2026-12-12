#version 330 compatibility

#include "/lib/lighting.glsl"

uniform sampler2D colortex0;
uniform sampler2D colortex1;
uniform sampler2D colortex2;
uniform sampler2D depthtex0;
uniform sampler2D depthtex2;

/*
const int colortex0Format = RGB16;
*/

uniform mat4 gbufferProjectionInverse;

in vec2 texcoord;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 color;

vec3 projectAndDivide(mat4 projectionMatrix, vec3 position) {
    vec4 homPos = projectionMatrix * vec4(position, 1.0);
    return homPos.xyz / homPos.w;
}

void main() {
    // Light level L arrives as (L + 0.5) / 16. Remap so level 0 is 0, or
    // unlit caves keep a floor of light.
    vec4 lightData = texture(colortex1, texcoord);
    vec2 lightmap = clamp((lightData.xy * 16.0 - 0.5) / 15.0, 0.0, 1.0);
    // Blue is 0 for lit geometry, 0.5 for glowing eyes and particles, and 1 where nothing wrote it.
    bool emissive = abs(lightData.z - 0.5) < 0.25;
    vec3 encodedNormal = texture(colortex2, texcoord).rgb;
    vec3 normal = normalize((encodedNormal - 0.5) * 2.0);

    color = texture(colortex0, texcoord);
    float depth = texture(depthtex0, texcoord).r;
    if (depth == 1.0) {
        return;
    }
    color.rgb = pow(color.rgb, vec3(2.2));

    // Bleed before lighting so dark areas stay dark.
    color.rgb += texture(colortex0, texcoord + vec2(0.001, 0.0)).rgb * 0.05;

    float depth2 = texture(depthtex2, texcoord).r;
    if (depth >= depth2 && !emissive) {
        vec3 ndcPos = vec3(texcoord.xy, depth) * 2.0 - 1.0;
        vec3 viewPos = projectAndDivide(gbufferProjectionInverse, ndcPos);
        vec3 feetPlayerPos = (gbufferModelViewInverse * vec4(viewPos, 1.0)).xyz;
        color.rgb *= getLighting(lightmap, normal, feetPlayerPos);
    }

    // Encoded to match the translucent passes drawn over this; composite decodes it all at once.
    color.rgb = pow(color.rgb, vec3(1.0 / 2.2));
}

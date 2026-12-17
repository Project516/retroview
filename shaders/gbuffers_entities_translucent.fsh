#version 330 compatibility

#include "/lib/lighting.glsl"

uniform sampler2D gtexture;
uniform vec4 entityColor;

uniform float alphaTestRef = 0.1;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;
in vec3 normal;
in vec3 feetPlayerPos;

#define color gl_FragData[0]
#if MC_VERSION < 11700
// Iris on 1.16.5 has no separateEntityDraws, so this pass runs before deferred, which lights it.
/* RENDERTARGETS: 0,1,2 */
#define lightLevelData gl_FragData[1]
#define encodedNormal gl_FragData[2]
#else
// This pass runs after deferred, so it lights itself and writes the encoded color deferred leaves.
/* RENDERTARGETS: 0 */
#endif

void main() {
    color = texture(gtexture, texcoord) * glcolor;
    if (color.a < alphaTestRef) {
        discard;
    }
    // Early versions tinted a hurt mob strongly red; vanilla's overlay alpha is faint.
    color.rgb = mix(color.rgb, entityColor.rgb, min(entityColor.a * 2.0, 1.0));
    // A hurt or fusing mob flashes as brightly in the dark as in daylight, as in early versions.
    float flash = clamp(entityColor.a * 4.0, 0.0, 1.0);

#if MC_VERSION < 11700
    lightLevelData = vec4(max(lmcoord.x, flash), lmcoord.y, 0.0, 1.0);
    // Scaled mobs have non-unit normals that would clip when stored.
    vec3 n = length(normal) > 0.001 ? normalize(normal) : normal;
    encodedNormal = vec4(n * 0.5 + 0.5, 1.0);
#else
    vec2 lightmap = clamp((lmcoord * 16.0 - 0.5) / 15.0, 0.0, 1.0);
    lightmap.x = max(lightmap.x, flash);
    color.rgb = pow(color.rgb, vec3(2.2));
    color.rgb *= getLighting(lightmap, normal, feetPlayerPos);
    color.rgb = pow(color.rgb, vec3(1.0 / 2.2));
#endif
}

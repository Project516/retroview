#version 330 compatibility

uniform sampler2D gtexture;
uniform vec4 entityColor;

uniform float alphaTestRef = 0.1;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;
in vec3 normal;

/* RENDERTARGETS: 0,1,2 */
#define color gl_FragData[0]
#define lightLevelData gl_FragData[1]
#define encodedNormal gl_FragData[2]

// Deferred lights these from lightLevelData, so the vanilla lightmap is not applied here.
void main() {
    color = texture(gtexture, texcoord) * glcolor;
    // Early versions tinted a hurt mob strongly red; vanilla's overlay alpha is faint.
    color.rgb = mix(color.rgb, entityColor.rgb, min(entityColor.a * 2.0, 1.0));
    // A hurt or fusing mob flashes as brightly in the dark as in daylight, as in early versions.
    float flash = clamp(entityColor.a * 4.0, 0.0, 1.0);
    lightLevelData = vec4(max(lmcoord.x, flash), lmcoord.y, 0.0, 1.0);
    // Scaled mobs (babies, big slimes) have non-unit normals that would clip when stored.
    vec3 n = length(normal) > 0.001 ? normalize(normal) : normal;
    encodedNormal = vec4(n * 0.5 + 0.5, 1.0);
    if (color.a < alphaTestRef) {
        discard;
    }
}
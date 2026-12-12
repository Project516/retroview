#version 330 compatibility

uniform sampler2D gtexture;
uniform vec4 entityColor;

uniform float alphaTestRef = 0.1;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;
in vec3 normal;

/* RENDERTARGETS: 0,1,2 */
layout(location = 0) out vec4 color;
layout(location = 1) out vec4 lightLevelData;
layout(location = 2) out vec4 encodedNormal;

// Deferred lights these from lightLevelData, so the vanilla lightmap is not applied here.
void main() {
    color = texture(gtexture, texcoord) * glcolor;
    // Early versions tinted a hurt mob strongly red; vanilla's overlay alpha is faint.
    color.rgb = mix(color.rgb, entityColor.rgb, min(entityColor.a * 2.0, 1.0));
    // A hurt or fusing mob flashes as brightly in the dark as in daylight, as in early versions.
    float flash = clamp(entityColor.a * 4.0, 0.0, 1.0);
    lightLevelData = vec4(max(lmcoord.x, flash), lmcoord.y, 0.0, 1.0);
    encodedNormal = vec4(normal * 0.5 + 0.5, 1.0);
    if (color.a < alphaTestRef) {
        discard;
    }
}
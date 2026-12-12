#version 330 compatibility

#include "/lib/hasSkylight.glsl"

uniform sampler2D gtexture;
uniform vec3 skyColor;

uniform float alphaTestRef = 0.1;

in vec2 texcoord;
in vec4 glcolor;

/* RENDERTARGETS: 0 */
#define color gl_FragData[0]

void main() {
    color = texture(gtexture, texcoord) * glcolor;
    if (color.a < alphaTestRef) {
        discard;
    }
    if (hasSkylight == 0) {
        color.a *= smoothstep(0.02, 0.12, length(skyColor));
    }
    if (color.a <= 0.0) {
        discard;
    }
}
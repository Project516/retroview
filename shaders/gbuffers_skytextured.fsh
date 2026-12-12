#version 330 compatibility

uniform sampler2D gtexture;
uniform vec3 skyColor;
uniform bool hasSkylight;

uniform float alphaTestRef = 0.1;

in vec2 texcoord;
in vec4 glcolor;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 color;

void main() {
    color = texture(gtexture, texcoord) * glcolor;
    if (color.a < alphaTestRef) {
        discard;
    }
    if (!hasSkylight) {
        color.a *= smoothstep(0.02, 0.12, length(skyColor));
    }
    if (color.a <= 0.0) {
        discard;
    }
}
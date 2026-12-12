#version 330 compatibility

uniform sampler2D lightmap;

uniform float alphaTestRef = 0.1;

in vec2 lmcoord;
in vec4 glcolor;

/* RENDERTARGETS: 0 */
#define color gl_FragData[0]

void main() {
    color = glcolor * texture(lightmap, lmcoord);
    if (color.a < alphaTestRef) {
        discard;
    }
}
#version 330 compatibility

uniform sampler2D gtexture;

uniform float alphaTestRef = 0.1;

in vec2 texcoord;
in vec4 glcolor;

/* RENDERTARGETS: 0,1 */
#define color gl_FragData[0]
#define lightLevelData gl_FragData[1]

void main() {
    color = texture(gtexture, texcoord) * glcolor;
    if (color.a < alphaTestRef) {
        discard;
    }
    // The solid core draws before deferred and is full bright, so mark it emissive.
    // The faint outer shell blends with alpha 0 here, keeping the light data of what is behind it.
    lightLevelData = vec4(0.0, 0.0, 0.5, step(0.5, color.a));
}
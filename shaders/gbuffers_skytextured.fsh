#version 330 compatibility

#include "/lib/hasSkylight.glsl"

uniform sampler2D gtexture;
uniform vec3 fogColor;
uniform vec3 skyColor;
uniform ivec2 atlasSize;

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
    // End flashes are drawn here too, from the celestial atlas; the End sky box is not an atlas.
    if (hasSkylight == 0 && atlasSize.x == 0) {
        // Older versions clear to fog color behind a dark sky and newer ones clear to black, so draw it.
        color = mix(vec4(fogColor, 1.0), color, smoothstep(0.02, 0.12, length(skyColor)));
    }
}
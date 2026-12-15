#version 330 compatibility

#include "/lib/hasSkylight.glsl"

uniform sampler2D gtexture;
uniform vec3 fogColor;
uniform vec3 skyColor;

uniform float alphaTestRef = 0.1;

in vec2 texcoord;
in vec4 glcolor;
in float vertexDistance;

/* RENDERTARGETS: 0 */
#define color gl_FragData[0]

void main() {
    color = texture(gtexture, texcoord) * glcolor;
    if (color.a < alphaTestRef) {
        discard;
    }
    // The End sky box corners are about 173 blocks away; End flashes are drawn here too, closer in.
    bool endSkyBox = vertexDistance > 150.0;
    if (hasSkylight == 0 && endSkyBox) {
        // Older versions clear to fog color behind a dark sky and newer ones clear to black, so draw it.
        color = mix(vec4(fogColor, 1.0), color, smoothstep(0.02, 0.12, length(skyColor)));
    }
}
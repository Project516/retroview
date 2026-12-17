#version 330 compatibility

uniform sampler2D gtexture;

uniform float alphaTestRef = 0.1;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;
in vec3 normal;

/* RENDERTARGETS: 0,1,2 */
#define color gl_FragData[0]
#define lightLevelData gl_FragData[1]
#define encodedNormal gl_FragData[2]

void main() {
    color = texture(gtexture, texcoord) * glcolor;
#if defined NETHER && MC_VERSION < 12100
    // Before 1.21, Nether blocks arrive unshaded. Newer versions shade them to 0.9, as vanilla does.
    color.rgb *= 0.9;
#endif

    lightLevelData = vec4(lmcoord, 0.0, 1.0);
    encodedNormal = vec4(normal * 0.5 + 0.5, 1.0);
    if (color.a < alphaTestRef) {
        discard;
    }
}
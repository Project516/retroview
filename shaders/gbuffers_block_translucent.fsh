#version 330 compatibility

#include "/lib/lighting.glsl"

uniform sampler2D gtexture;

uniform float alphaTestRef = 0.1;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;
in vec3 normal;
in vec3 feetPlayerPos;

/* RENDERTARGETS: 0,1 */
#define color gl_FragData[0]
#define lightLevelData gl_FragData[1]

// Sign text and translucent block entities usually draw after deferred, so this pass lights itself.
void main() {
    color = texture(gtexture, texcoord) * glcolor;
    if (color.a < alphaTestRef) {
        discard;
    }

    vec2 lightmap = clamp((lmcoord * 16.0 - 0.5) / 15.0, 0.0, 1.0);
    color.rgb = pow(color.rgb, vec3(2.2));
    color.rgb *= getLighting(lightmap, normal, feetPlayerPos);
    color.rgb = pow(color.rgb, vec3(1.0 / 2.2));
    // 26.4 draws banner patterns here before deferred; mark them emissive so deferred does not light them again.
    lightLevelData = vec4(0.0, 0.0, 0.5, 1.0);
}

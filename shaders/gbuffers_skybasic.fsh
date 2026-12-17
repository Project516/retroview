#version 330 compatibility

#include "/lib/hasSkylight.glsl"

uniform int renderStage;
uniform float viewHeight;
uniform float viewWidth;
uniform mat4 gbufferModelView;
uniform mat4 gbufferProjectionInverse;
uniform vec3 fogColor;
uniform vec3 skyColor;

in vec4 glcolor;

float fogify(float x, float w) {
    return w / (x * x + w);
}

vec3 calcSkyColor(vec3 pos) {
    float upDot = dot(pos, gbufferModelView[1].xyz);
    vec3 graded = mix(skyColor, fogColor, fogify(max(upDot, 0.0), 0.03));
    if (hasSkylight != 0) {
        return graded;
    }
    // Ramp in so a near-black sky stays flat without a pop.
    return mix(skyColor, graded, smoothstep(0.02, 0.12, length(skyColor)));
}

vec3 screenToView(vec3 screenPos) {
    vec4 ndcPos = vec4(screenPos, 1.0) * 2.0 - 1.0;
    vec4 tmp = gbufferProjectionInverse * ndcPos;
    return tmp.xyz / tmp.w;
}

/* RENDERTARGETS: 0 */
#define color gl_FragData[0]

void main() {
    if (renderStage == MC_RENDER_STAGE_STARS || renderStage == MC_RENDER_STAGE_SUNSET) {
        color = glcolor;
    } else {
        vec3 pos = screenToView(vec3(gl_FragCoord.xy / vec2(viewWidth, viewHeight), 1.0));
        color = vec4(calcSkyColor(normalize(pos)), 1.0);
    }
}

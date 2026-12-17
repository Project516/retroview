#include "/lib/hasSkylight.glsl"
#include "/lib/shadowDistort.glsl"

uniform sampler2D shadowtex0;
uniform sampler2D shadowtex1;
uniform sampler2D shadowcolor0;

uniform vec3 shadowLightPosition;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform mat4 gbufferModelViewInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;

const vec3 blocklightColor = vec3(1.0, 0.88, 0.76);
const vec3 skylightColor = vec3(0.05, 0.15, 0.3);
const vec3 sunlightColor = vec3(1.0);
const vec3 moonlightColor = vec3(0.35, 0.45, 0.75);
const float moonlightStrength = 0.05;
const float nightBrightness = 0.15;
const float caveBrightness = 0.05;
const vec3 ambientColor = vec3(0.1);

#if MC_VERSION >= 12109
uniform float endFlashIntensity;
uniform bool heavyFog;
// The End's sky light color (#ac60cd), linearized.
const vec3 endFlashColor = vec3(0.42, 0.12, 0.62);
#endif

vec3 getShadow(vec3 shadowScreenPos) {
    float transparentShadow = step(shadowScreenPos.z, texture(shadowtex0, shadowScreenPos.xy).r);

    if (transparentShadow == 1.0) {
        return vec3(1.0);
    }

    float opaqueShadow = step(shadowScreenPos.z, texture(shadowtex1, shadowScreenPos.xy).r);

    if (opaqueShadow == 0.0) {
        return vec3(0.0);
    }

    vec4 shadowColor = texture(shadowcolor0, shadowScreenPos.xy);
    // Tint light through water and glass instead of mostly blocking it.
    return mix(vec3(1.0), shadowColor.rgb, shadowColor.a);
}

// Multiplier for linear albedo. lightmap is remapped so level 0 is 0, normal is in world space.
vec3 getLighting(vec2 lightmap, vec3 normal, vec3 feetPlayerPos) {
    // Text and nameplates have no vertex normal.
    normal = length(normal) > 0.001 ? normalize(normal) : vec3(0.0, 1.0, 0.0);
    vec3 lightVector = normalize(shadowLightPosition);
    vec3 worldLightVector = mat3(gbufferModelViewInverse) * lightVector;

    // Iris aims the shadow light at the moon once the sun is down, and the sky
    // lightmap stays lit overnight, so both have to be dimmed by hand to keep
    // night as dark as vanilla.
    //
    // sunPosition and moonPosition arrive in view space, so their .y tracks the
    // camera rather than the horizon. Undo the view rotation to get the real
    // elevation, otherwise the whole world brightens and darkens as you turn.
    vec3 sunDirection = normalize(mat3(gbufferModelViewInverse) * sunPosition);
    vec3 moonDirection = normalize(mat3(gbufferModelViewInverse) * moonPosition);
    float sunUp = smoothstep(-0.15, 0.15, sunDirection.y);
    float moonUp = smoothstep(-0.15, 0.15, moonDirection.y);
    // The Nether and End have no day, but some versions still move their sun.
    float skyBrightness = hasSkylight != 0 ? mix(nightBrightness, 1.0, sunUp) : 1.0;
    vec3 directLight = mix(moonlightColor * moonlightStrength * moonUp, sunlightColor, sunUp);

    vec3 blocklight = lightmap.x * blocklightColor;
    // Newer versions give the End a full sky lightmap that vanilla does not light with.
    vec3 skylight = hasSkylight != 0 ? lightmap.y * skylightColor * skyBrightness : vec3(0.0);
    // The sky lightmap is 0 underground. Scaling by it keeps caves dark,
    // even where the shadow map misses the terrain overhead. The Nether and
    // End have no sky light, so they skip it.
    float skyAccess = hasSkylight != 0 ? lightmap.y : 1.0;
    vec3 ambient = ambientColor * mix(caveBrightness, skyBrightness, skyAccess);
    // The Nether and End have no sun. Older Iris does not shadow them, so direct light would leak in.
    float sunAccess = hasSkylight != 0 ? lightmap.y : 0.0;
    float facing = clamp(dot(worldLightVector, normal), 0.0, 1.0);
    vec3 direct = vec3(0.0);
    // Only sample the shadow map where direct light can reach.
    if (sunAccess > 0.0 && facing > 0.0) {
        vec3 shadowViewPos = (shadowModelView * vec4(feetPlayerPos, 1.0)).xyz;
        vec4 shadowClipPos = shadowProjection * vec4(shadowViewPos, 1.0);
        shadowClipPos.z -= 0.001;
        shadowClipPos.xyz = distortShadowClipPos(shadowClipPos.xyz);
        vec3 shadowScreenPos = (shadowClipPos.xyz / shadowClipPos.w) * 0.5 + 0.5;
        // Past the shadow map there is no shadow data, and sampling would clamp to its edge.
        bool inShadowMap = all(lessThan(abs(shadowScreenPos - 0.5), vec3(0.5)));
        vec3 shadow = inShadowMap ? getShadow(shadowScreenPos) : vec3(1.0);
        direct = directLight * facing * shadow * sunAccess;
    }

    vec3 light = blocklight + skylight + ambient + direct;
#if MC_VERSION >= 12109
    // End flashes light open ground purple, as vanilla's lightmap does.
    // Vanilla dims the flash to a third in the dragon fight's fog.
    light += endFlashColor * endFlashIntensity * (heavyFog ? 1.0 / 3.0 : 1.0) * lightmap.y;
#endif
    return light;
}

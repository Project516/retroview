// Iris for 1.20.1 and 1.21.2 through 1.21.11 clamps terrain light to at least 8/256,
// so level 0 arrives half a level high. Stretch 8..16 back onto 0..16.
vec2 terrainLmcoord() {
    vec2 lm = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
#if MC_VERSION == 12001 || (MC_VERSION >= 12102 && MC_VERSION <= 12111)
    lm = min(lm, lm * 2.0 - 1.5 / 16.0);
#endif
    return lm;
}

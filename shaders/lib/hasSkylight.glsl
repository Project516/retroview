#if MC_VERSION >= 11700 && MC_VERSION < 11800
// Iris on 1.17.1 has no hasSkylight uniform, so the world-1 and world1 wrappers define NO_SKYLIGHT.
#ifdef NO_SKYLIGHT
const int hasSkylight = 0;
#else
const int hasSkylight = 1;
#endif
#else
// Declared as int because Iris on 1.16.5 rejects bool.
uniform int hasSkylight;
#endif

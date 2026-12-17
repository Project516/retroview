#ifdef NO_SKYLIGHT
// Set by the world-1 and world1 wrappers. Iris on 1.17.1 has no hasSkylight uniform, and
// newer versions report sky light in the End even though vanilla gives it no brightness.
const int hasSkylight = 0;
#elif MC_VERSION >= 11700 && MC_VERSION < 11800
const int hasSkylight = 1;
#else
// Declared as int because Iris on 1.16.5 rejects bool.
uniform int hasSkylight;
#endif

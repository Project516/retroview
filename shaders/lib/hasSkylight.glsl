#if MC_VERSION >= 11700 && MC_VERSION < 11800
// Iris on 1.17.1 has no hasSkylight uniform.
const int hasSkylight = 1;
#else
// Declared as int because Iris on 1.16.5 rejects bool.
uniform int hasSkylight;
#endif

#!/bin/sh
# Compile every shader program with glslangValidator for each supported Minecraft version,
# and check that world-1/ and world1/ wrap every root program.
set -eu
cd "$(dirname "$0")"
command -v glslangValidator >/dev/null || { echo "glslangValidator not found" >&2; exit 1; }

exec python3 -I - "$@" <<'EOF'
import pathlib, re, subprocess, sys, tempfile

root = pathlib.Path("shaders")
versions = [11605, 11701, 11802, 12001, 12101, 12104, 12109, 12111, 260100, 260400]
# Iris defines these; only the sky shaders use them.
stages = "#define MC_RENDER_STAGE_SUNSET 2\n#define MC_RENDER_STAGE_STARS 4\n"
failures = []

def expand(path, seen=()):
    if path in seen:
        raise ValueError(f"circular include of {path}")
    out = []
    for line in path.read_text().splitlines():
        m = re.match(r'\s*#include\s+"/(.+)"', line)
        out.append(expand(root / m.group(1), seen + (path,)) if m else line)
    return "\n".join(out)

programs = sorted(p for p in root.iterdir() if p.suffix in (".fsh", ".vsh"))
for world in ("world-1", "world1"):
    for p in programs:
        wrapper = root / world / p.name
        if not wrapper.exists() or f'#include "/{p.name}"' not in wrapper.read_text():
            failures.append(f"{wrapper}: missing or does not include /{p.name}")

with tempfile.TemporaryDirectory() as tmp:
    for p in programs:
        try:
            first, _, rest = expand(p).partition("\n")
        except (OSError, ValueError) as e:
            failures.append(f"{p.name}: {e}")
            continue
        out = pathlib.Path(tmp) / ("check." + ("vert" if p.suffix == ".vsh" else "frag"))
        for v in versions:
            for extra in ("", "#define NO_SKYLIGHT\n"):
                out.write_text(f"{first}\n#define MC_VERSION {v}\n{extra}{stages}{rest}")
                r = subprocess.run(["glslangValidator", str(out)], capture_output=True, text=True)
                if r.returncode:
                    errors = [l for l in (r.stdout + r.stderr).splitlines() if "ERROR" in l][:3]
                    failures.append(f"{p.name} MC_VERSION={v} {extra.strip()}: " + " | ".join(errors))

print(f"{len(programs)} programs x {len(versions)} versions x 2 dimension sets checked")
if failures:
    print("\n".join(failures), file=sys.stderr)
    sys.exit(1)
EOF

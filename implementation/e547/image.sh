#!/bin/bash
# E-547: write a system image under the test bed from the tree's sysbase.so, by the last image stage's
# command (sysimage.mk), and link it. Usage: image.sh <tree> <name> [cbf]
#   name: the image is <tree>/usr/lib/julia/<name>.so; cbf: the compiler compiled by facts too
#   (JULIA_COMPILER_BY_FACTS=2, the build mode). Log: logs/image-<name>.log
set -u
H=$(cd "$(dirname "$0")" && pwd); T=$(cd "$1" && pwd); N=$2; D=$T/usr/lib/julia; L=$H/logs/image-$N.log
source "$H/../../../env.sh"
CBF=""; [ "${3:-}" = cbf ] && CBF=2
echo "image $N from $(git -C "$T" rev-parse --short=10 HEAD), compiler by facts: ${CBF:-no}, load $(cut -d' ' -f1 /proc/loadavg)" > "$L"
(cd "$T/base" && JULIA_BINDIR=$T/usr/bin JULIA_LOAD_PATH='@stdlib' JULIA_PROJECT= JULIA_DEPOT_PATH=':' JULIA_NUM_THREADS=1 \
  JULIA_COMPILE_BY_FACTS=1 JULIA_COMPILE_BY_FACTS_OUTPUT=1 JULIA_COMPILER_BY_FACTS=$CBF \
  E547_GENERATE_PRECOMPILE=$T/contrib/generate_precompile.jl \
  /usr/bin/time -f "wall %e s, maxrss %M KB" nice -n 10 "$T/usr/bin/julia" -C native --output-o "$D/$N-o.a.tmp" \
  --startup-file=no --warn-overwrite=yes --depwarn=error --sysimage "$D/sysbase.so" "$H/gen.jl" 1) >> "$L" 2>&1
rc=$?; echo "EXIT $rc" >> "$L"; [ $rc = 0 ] || exit $rc
mv "$D/$N-o.a.tmp" "$D/$N-o.a"
nice -n 10 g++ -march=native -mtune=native -m64 -shared -fPIC -L"$D" -L"$T/usr/lib" -o "$D/$N.so" \
  -Wl,--whole-archive "$D/$N-o.a" -Wl,--no-whole-archive -ljulia-internal -ljulia >> "$L" 2>&1
echo "LINK $? $(stat -c %s "$D/$N.so") bytes" >> "$L"; tail -3 "$L"

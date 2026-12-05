#!/bin/bash
# E-551: write the product system image from the tree's sysbase.so by the last image stage's command
# (sysimage.mk), with the switch JULIA_IMAGE_COMPILE_INLINEABLE=1, and link it as <name>.so.
# Usage: image.sh <tree> <name>      Log: logs/image-<name>.log
set -u
H=$(cd "$(dirname "$0")" && pwd); T=$(cd "$1" && pwd); N=$2; D=$T/usr/lib/julia; L=$H/logs/image-$N.log
source "$H/../../../env.sh"
echo "image $N from $(git -C "$T" rev-parse --short=10 HEAD), JULIA_IMAGE_COMPILE_INLINEABLE=1, load $(cut -d' ' -f1 /proc/loadavg)" > "$L"
(cd "$T/base" && JULIA_BINDIR=$T/usr/bin JULIA_LOAD_PATH='@stdlib' JULIA_PROJECT= JULIA_DEPOT_PATH=':' JULIA_NUM_THREADS=1 \
  JULIA_IMAGE_COMPILE_INLINEABLE=1 \
  /usr/bin/time -f "wall %e s, maxrss %M KB" nice -n 10 "$T/usr/bin/julia" -C native --output-o "$D/$N-o.a.tmp" \
  --startup-file=no --warn-overwrite=yes --depwarn=error --sysimage "$D/sysbase.so" "$T/contrib/generate_precompile.jl" 1) >> "$L" 2>&1
rc=$?; echo "EXIT $rc" >> "$L"; [ $rc = 0 ] || exit $rc
mv "$D/$N-o.a.tmp" "$D/$N-o.a"
nice -n 10 g++ -march=native -mtune=native -m64 -shared -fPIC -L"$D" -L"$T/usr/lib" -o "$D/$N.so" \
  -Wl,--whole-archive "$D/$N-o.a" -Wl,--no-whole-archive -ljulia-internal -ljulia >> "$L" 2>&1
echo "LINK $? $(stat -c %s "$D/$N.so") bytes" >> "$L"; tail -3 "$L"

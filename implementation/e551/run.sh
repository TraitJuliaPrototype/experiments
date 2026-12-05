#!/bin/bash
# E-551: one arm. off = the build as it is; on = JULIA_IMAGE_COMPILE_INLINEABLE=1 while the package images are
# written (and IMAGE=<sys.so> for a system image written with the switch). Each arm has a depot of its own for
# the compiled caches, stacked on the workspace's depot for the packages.
#   experiments/implementation/e551/run.sh <arm> [runs]     (source env.sh first)
set -u
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)
E=$ROOT/experiments/implementation/e551; L=$E/logs
J=$ROOT/wt/w171-julia/usr/bin/julia
ARM=$1; RUNS=${2:-3}
D=$ROOT/.julia-depot-e551-$ARM
export JULIA_LOCK=${JULIA_LOCK:-/tmp/claude-3147/e551.lock} JULIA_GATE=${JULIA_GATE:-/tmp/claude-3147/none/gate.lock}
export JULIA_DEPOT_PATH="$D:$ROOT/.julia-depot" JULIA_PKG_OFFLINE=true JULIA_SITE_MEMO=0
case $ARM in on*) export JULIA_IMAGE_COMPILE_INLINEABLE=1 ;; esac
JF=${IMAGE:+-J $IMAGE}
cd "$ROOT/forks"
{
echo "# E-551 arm $ARM: $(cd $ROOT/wt/w171-julia && git log --oneline -1 | cut -c1-12) image ${IMAGE:-sys.so}; forks $(git log --oneline -1 | cut -c1-7); $(date -Iseconds); load $(cut -d' ' -f1-3 /proc/loadavg)"
if [ ! -d "$D/compiled" ]; then
  /usr/bin/time -f "precompile: %e s wall, %U s user, %M KB peak" nice -n 10 $J $JF --project=env_forks -e 'using Pkg; Pkg.precompile()' 2>&1 | grep -v '^ *[✓◒]' | tail -3
fi
echo "compiled caches: $(du -sb $D/compiled | cut -f1) bytes; native code: $(find $D/compiled -name '*.so' -printf '%s\n' | awk '{s+=$1} END {print s}') bytes"
PATCHED=$J JFLAGS="$JF --trace-compile=$L/session-$ARM.trace --trace-compile-timing" scripts/measure_session.sh 1 fk-patched | sed 's/^/traced: /'
echo "traced session compiles: $(grep -c precompile $L/session-$ARM.trace), $(awk '{s+=$2} END {print s}' $L/session-$ARM.trace) ms"
PATCHED=$J JFLAGS="$JF" scripts/measure_session.sh $RUNS fk-patched
} 2>&1 | tee -a $L/run-$ARM.log

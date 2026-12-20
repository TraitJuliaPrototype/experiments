#!/bin/bash
# W-195a review: 308 (a) at run time and (b) spot-checked (next, vanilla); the record oracle's reach into a package's
# image (p308pkg, three ways of loading); the record oracle on the m305 review's probes (julia m305); lim.sh's limits.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:40:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
O=$H/../../tools/oracles; L=$H/logs; NX=$R/julia-next/julia; VA=$R/julia-vanilla/julia; M=$R/wt/m305-julia/julia
export JULIA_PKG_OFFLINE=true
hdr() { echo "# $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)"; }
# --- 308 (a), (b) on next and vanilla
for t in next vanilla; do
  JJ=$NX; [ $t = vanilla ] && JJ=$VA
  { hdr "p308x $t"; JULIA_DEPOT_PATH=$R/wt/w195a-review-depot/$t:$R/.julia-depot: bash $O/lim.sh 300 8 -- nice -n 10 $JJ --startup-file=no $H/p308x.jl; echo "exit $?"; } > $L/p308x-$t.log 2>&1
  { hdr "p308b $t"; JULIA_DEPOT_PATH=$R/wt/w195a-review-depot/$t:$R/.julia-depot: bash $O/lim.sh 300 8 -- nice -n 10 $JJ --startup-file=no $H/p308b.jl; echo "exit $?"; } > $L/p308b-$t.log 2>&1
done
# --- the record oracle's reach: p308's callee from a package's image, from a package without native code, from source
for how in image pkgimagesno source; do
  fl=""; [ $how = pkgimagesno ] && fl="--pkgimages=no"; [ $how = source ] && fl="--compiled-modules=no"
  rm -f $L/p308pkg-$how.rec $L/p308pkg-$how.shadow
  { hdr "p308pkg $how $fl"; cd $L && JULIA_DEPOT_PATH=$R/wt/w195a-review-depot/next-$how:$R/.julia-depot: JULIA_LOAD_PATH="$H/pkgs:@stdlib" \
      JULIA_RECORD_SESSION=1 JULIA_RECORD_SHADOW=$L/p308pkg-$how.shadow ORACLE_RECORD_LOG=$L/p308pkg-$how.rec \
      bash $O/lim.sh 600 16 -- nice -n 10 $NX -t1 --startup-file=no $fl $O/session.jl p308pkg-$how script $H/p308pkg.jl; echo "exit $?"
    echo "I1 lines at ft2 or h: $(awk -F'\t' '$1=="record-a" && $3=="I1" && ($5 ~ /ft2|P308h/)' $L/p308pkg-$how.rec | wc -l)"
    awk -F'\t' '$1=="record-a" && $3=="I1" && ($5 ~ /ft2|P308h/)' $L/p308pkg-$how.rec | cut -c1-400
    grep -E '^record-a-counts' $L/p308pkg-$how.rec | cut -c1-400; } > $L/p308pkg-$how.log 2>&1
done
# --- the record oracle on the m305 review's probes, julia m305 (a call left past the member bound is a dynamic call)
EM=$R/wt/m305-review-exp/implementation/m305-review
for c in inl_a inl_fault2 constleft foldplain alt; do
  rm -f $L/m305rec-$c.rec $L/m305rec-$c.shadow
  { hdr "m305rec $c (julia m305 $(git -C $R/wt/m305-julia log -1 --format=%h))"
    cd $L && JULIA_DEPOT_PATH=$R/wt/m305-review-depot/m305-julia:$R/.julia-depot: JULIA_RECORD_SESSION=1 \
      JULIA_RECORD_SHADOW=$L/m305rec-$c.shadow ORACLE_RECORD_LOG=$L/m305rec-$c.rec \
      bash $O/lim.sh 300 8 -- nice -n 10 $M -t1 --startup-file=no --project=$R/TraitWorld $O/session.jl m305-$c script $EM/run_case.jl $c; echo "exit $?"
    echo "I1 lines: $(awk -F'\t' '$1=="record-a" && $3=="I1"' $L/m305rec-$c.rec | wc -l); at Main: $(awk -F'\t' '$1=="record-a" && $3=="I1" && $5 ~ /Main\./' $L/m305rec-$c.rec | wc -l)"
    awk -F'\t' '$1=="record-a" && $3=="I1" && $5 ~ /Main\./' $L/m305rec-$c.rec | cut -c1-400
    grep -E '^record-a-counts' $L/m305rec-$c.rec | cut -c1-400; } > $L/m305rec-$c.log 2>&1
done
# --- lim.sh: a memory runaway, a time runaway with children, a child that leaves the session (as ../w194/guard.jl's)
{ hdr "lim.sh"
  echo "## 1. memory: a Julia that allocates without end, limit 2 GB, 120 s"
  bash $O/lim.sh 120 2 -- $NX --startup-file=no -e 'x = Any[]; while true; push!(x, ones(10^6)); end' 2>&1 | tail -2; echo "exit ${PIPESTATUS[0]}"
  echo "## 2. time: two children of a shell, limit 8 s"
  bash $O/lim.sh 8 4 -- bash -c 'sleep 3011 & sleep 3012 & wait' 2>&1 | tail -1; echo "exit ${PIPESTATUS[0]}"
  sleep 1; echo "survivors: $(pgrep -u $USER -fc 'sleep 301[12]')"
  echo "## 3. a child in a session of its own (setsid, as ../w194/guard.jl's), limit 8 s"
  bash $O/lim.sh 8 4 -- bash -c 'setsid sleep 3013 & sleep 3014' 2>&1 | tail -1; echo "exit ${PIPESTATUS[0]}"
  sleep 1; echo "survivors: $(pgrep -u $USER -fc 'sleep 301[34]') ($(pgrep -u $USER -fa 'sleep 301[34]' | awk '{print $2, $3}' | tr '\n' ' '))"
  pkill -u $USER -f 'sleep 3013'
  echo "## 4. its memory: a child Julia in a session of its own that holds 3 GB, limit 2 GB, 40 s"
  bash $O/lim.sh 40 2 -- bash -c "setsid $NX --startup-file=no -e 'x = ones(UInt8, 3 * 2^30); x .= 1; sleep(300)' & sleep 300" 2>&1 | tail -1; echo "exit ${PIPESTATUS[0]}"
  sleep 1; echo "survivors: $(pgrep -u $USER -fc 'ones\(UInt8, 3')"
  pkill -u $USER -f 'ones\(UInt8, 3'
} > $L/limtest.log 2>&1
cat $L/*.log | grep -vE '^\s*$' | cut -c1-300 | head -150

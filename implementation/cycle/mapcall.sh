#!/bin/bash
# which code calls the runtime's dispatch and its type table in `map` over a Vector{Any} under `all`, next and this stage: logs/mapcall.log    (JITDUMPDIR: LLVM's dumps go to the workspace, not to the home directory)
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/mapcall.log; : > $L
f=$(mktemp); sed '/^for w in (w_typed/,$d' $H/../big/tails.jl > $f; echo "for _ in 1:40; w_map_any(); end" >> $f
for a in next cycle; do ( export A=$a; source $H/common.sh; header >> $L; d=$TMPDIR/mc-$a; rm -rf $d; mkdir -p $d; export JITDUMPDIR=$d; P="perf --buildid-dir $d/b"
  ENABLE_JITPROFILING=1 $P record -q -k 1 --call-graph fp -e instructions:u -c 20000033 -o $d/p0 $J -t1 --compile-by-facts=all $f > /dev/null 2>&1; (cd $d; $P inject --jit -i $d/p0 -o $d/p > /dev/null 2>&1)
  $P script -i $d/p -F ip,sym 2>/dev/null | awk 'BEGIN{RS=""; FS="\n"} {n = 0; s = ""; for (i=1; i<=NF; i++) {split($i, x, " "); if (x[2] ~ /^(julia_|japi1_|jfptr_|jlsys_|japi3_|julia_toplevel)/) {split($(i-1), z, " "); s = s " " x[2] " -> " (i > 1 ? z[2] : "self") " |"; if (++n == 2) break}} split($1, y, " "); k = (y[2] == "lookup_typevalue" || y[2] == "ijl_eqtable_get") ? "TABLE" : "other"; print k s}' > $d/st
  echo "samples $(wc -l < $d/st)" >> $L; for k in TABLE other; do echo "== $k"; grep "^$k" $d/st | sort | uniq -c | sort -rn | head -14 | cut -c1-260; done >> $L; rm -rf $d ); done; rm $f; cat $L

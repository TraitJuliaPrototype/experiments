#!/bin/bash
# m391-review (E-874): the builder's points.jl (E-845), scenario `decl`, with a TraitWorld that holds the interrupt at a declaration (finding 493).
#   TW=<TraitWorld tree> [B=fix P=16] decl.sh <log>
. "$(dirname "$0")/lib.sh"; b=${B:-fix}; log=$H/logs/$1.log; head_ "decl, TraitWorld $(git -C ${TW:-$R/wt/m391r-tw} log -1 --format=%h)" >> $log; t=$(tree $b); D=$R/wt/m391r-depot
gcc -O2 -shared -fPIC -fno-omit-frame-pointer -I $t/usr/include/julia -o $D/ip-$b.so $H/../m391/prog/intpoint.c; o=
for s in jl_safepoint_pages jl_safepoint_enable_sigint jl_safepoint_consume_sigint 'i\?jl_signal_pending' member_checks_running member_asks jl_member_pending; do
  x=$(nm $t/usr/lib/libjulia-internal.so.1.13 | grep " $s\$" | head -1 | cut -d' ' -f1); [ -n "$x" ] && o=$o,$x; done
warm $b; export E="$(envof $b) IP_SO=$D/ip-$b.so IP_OFF=${o#,} IP_DEPTH=6" t H P=${P:-16}; T=$(mktemp -d -p $D); export T
one() { local p=$1 i=1 n=0 rc o; while [ $n -lt 100 ]; do n=$((n+1)); env $E timeout -s KILL 240 $t/julia -t 2,0 --startup-file=no $H/../m391/prog/points.jl ${SC:-decl} run $p $P $i > $T/$p 2>&1; rc=$?
  grep -aE '^points:|signal|rror:' $T/$p | grep -av ' next [0-9]*$' | cut -c1-400; o=$(grep -a '^points: .* next [0-9]*$' $T/$p | tail -1 | sed 's/.* //'); if [ $rc = 3 ] && [ -n "$o" ]; then i=$o; else [ $rc = 0 ] || echo "points: $p: exit $rc"; break; fi; done; }
export -f one; seq $P | xargs -P ${SLURM_CPUS_PER_TASK:-8} -I{} bash -c 'one {}' | tee -a $log; rm -rf $T

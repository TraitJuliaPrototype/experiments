#!/bin/bash
# w352b-review: one program over builds, K processes each.  [K=1 TH=1 LIMIT=100 PAR=8 LINES=6 BUILDS="next w352 fix"] probe.sh <log> <program> [args]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; log=$1; P=$2; shift 2; F=$H/prog/$P.jl; [ -f $F ] || F=$H/../w352-review/prog/$P.jl; mkdir -p $H/logs
T=$(mktemp -p $H/logs); echo "# $P $* | $(date -Is) $(hostname) load $(cut -d' ' -f1-2 /proc/loadavg) | K=${K:-1} -t ${TH:-1} limit ${LIMIT:-100}" > $T
for b in ${BUILDS:-next w352 fix}; do case $b in next) t=julia-next;; w352) t=wt/w352-julia;; vanilla) t=julia-vanilla;; fix) t=wt/w352b-julia;; r) t=wt/w352r-julia;; cand|cand2|final) t=wt/w352c-julia;; esac
  D=$R/wt/w352r-depot/b-$b; mkdir -p $D/pkgs; ln -sfn $R/TraitWorld $D/pkgs/TraitWorld; for p in RP RQ RA RB; do ln -sfn $H/../w352-review/prog/pkgs/$p $D/pkgs/$p; done
  V="JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_LOAD_PATH=$D/pkgs:@stdlib ${EXTRA:-X=1}"
  [ -n "${NOPRE:-}" ] || env $V $R/$t/julia --startup-file=no -e 'using RP' > /dev/null 2>&1
  for k in $(seq ${K:-1}); do echo "o=\$(env $V timeout -k 5 ${LIMIT:-100} $R/$t/julia -t ${TH:-1} --startup-file=no $F $* 2>&1); rc=\$?; echo \"\$o\" | grep -aE '^$P:|signal|rror:' | head -${LINES:-6} | cut -c1-400 | sed 's/^/$b $k: /'; echo \"$b $k: exit \$rc\""; done; done > $T.j
{ xargs -P ${PAR:-8} -d '\n' -n 1 bash -c < $T.j | sort -s -V -k1,2 >> $T; } ; ( flock 9; cat $T >> $H/logs/$log.log ) 9> $H/logs/.lock; cat $T; rm -f $T $T.j

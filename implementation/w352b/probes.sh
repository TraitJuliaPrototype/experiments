#!/bin/bash
# w352b: one program over builds, K processes each, PAR at a time; one line per process, sorted, appended to logs/<log>.log
#     [K=1 PAR=8 LIMIT=150 TH=1 GREP=<pattern> LINES=2] bash probes.sh <log> "<label>:<julia tree>[:VAR=x] ..." <program> [args ...]
# Programs: prog/ here, or ../w352-review/prog/, ../w352b-review/prog/. Library: wt/w352b-tw (fcf25c3). Depot: wt/w352b-depot/<label>.
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
log=$1; builds=$2; P=$3; shift 3
F=$H/prog/$P.jl; for d in ../w352-review ../w352b-review; do [ -f $F ] || F=$H/$d/prog/$P.jl; done
L=$H/logs/$log.log; mkdir -p $H/logs; T=$(mktemp -p $H/logs)
echo "# $P $* | $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | K=${K:-1} PAR=${PAR:-8} -t ${TH:-1} limit ${LIMIT:-150} s" >> $L
for b in $builds; do IFS=: read l t e <<< $b
  DEP=$R/wt/w352b-depot/$l; PK=$DEP/pkgs; mkdir -p $PK
  ln -sfn $R/wt/w352b-tw $PK/TraitWorld; for p in RP RQ RA RB; do ln -sfn $H/../w352-review/prog/pkgs/$p $PK/$p; done
  V="JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_LOAD_PATH=$PK:@stdlib"
  echo "#   $l: $t built $(env $V $R/$t/julia --startup-file=no -e 'using RP; print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null) ${e:-}" >> $L
  for k in $(seq ${K:-1}); do
    echo "o=\$(env $V ${e:-X=1} timeout -k 5 ${LIMIT:-150} $R/$t/julia -t ${TH:-1} --startup-file=no $F $* 2>&1); rc=\$?; echo \"$l $k: exit \$rc: \$(echo \"\$o\" | grep -aE '${GREP:-^$P|signal|rror:}' | head -${LINES:-2} | tr '\\n' ' ' | cut -c1-420)\""
  done
done | tee /dev/null > $T.jobs
xargs -P ${PAR:-8} -d '\n' -n 1 bash -c < $T.jobs > $T; sort -V $T >> $L; rm -f $T $T.jobs

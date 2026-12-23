#!/bin/bash
# m391 (E-847): interrupts during precompilation (PI, a depot of its own each time) and during a load (RP, its image exists), and of
#   a stdlib package (Pkg, any build).
#   [BUILDS="next fix" STD="0 0.05 …" PRE="0 0.5 …" LOAD="0 0.05 …"] load.sh <log>
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; T=$(mktemp -d -p $R/wt/m391-depot); echo "# load | $(date -Is) $(hostname)" >> $log
one() { local b=$1 p=$2 d=$3 D=$T/$1.$2.$3; mkdir -p $D
  o=$(env $4 JULIA_DEPOT_PATH=$D:$R/wt/m391-depot/b-$b:$R/.julia-depot: setsid -w $5/julia -t 2,0 --startup-file=no $H/prog/load.jl $p $d 2>&1); rc=$?
  echo "$b $p $d: $(echo "$o" | grep -a '^load:' | cut -c1-420) exit $rc$([ $rc = 0 ] || echo "$o" | grep -aE 'rror|signal|staticdata.c' | head -2 | cut -c1-200 | tr '\n' ' ')"; rm -rf $D; }
export -f one; export H R T LIMIT
for b in ${BUILDS:-next fix}; do warm $b; ln -sfn $H/prog/pkgs/PI $R/wt/m391-depot/b-$b/pkgs/PI; echo "# $b: $($(tree $b)/julia -e 'print(Base.GIT_VERSION_INFO.commit_short)')" >> $log; E="$(envof $b)"
  for d in ${STD-0 0.02 0.05 0.08 0.11 0.14 0.17 0.2 0.25 0.3}; do echo "one $b Pkg $d '$E' $(tree $b)"; done; [ $b = vanilla ] && continue
  for d in ${PRE-0 0.2 0.5 1 1.5 2 2.5 3 4 5 6 8 10}; do echo "one $b PI $d '$E' $(tree $b)"; done
  for d in ${LOAD-0 0.01 0.02 0.04 0.06 0.08 0.1 0.13 0.16 0.2 0.25 0.3 0.4 0.5}; do echo "one $b RP $d '$E' $(tree $b)"; done; done > $T/jobs
xargs -P ${PAR:-4} -d '\n' -n 1 bash -c < $T/jobs | tee -a $log; rm -rf $T

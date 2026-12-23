#!/bin/bash
# m391 (E-847): a SIGINT to the process group while a package precompiles: does the `using` end?  [BUILDS="vanilla next fix"] worker.sh <log> <package> <delays…>
#   exit 142: load.jl's own alarm (150 s) ended a process whose precompile worker never ends.
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; P=$2; shift 2; T=$(mktemp -d -p $R/wt/m391-depot); echo "# worker $P $* | $(date -Is) $(hostname)" >> $log
one() { local b=$1 p=$2 d=$3 D=$T/$1.$3; mkdir -p $D
  o=$(env $4 JULIA_DEPOT_PATH=$D:$R/wt/m391-depot/b-$b:$R/.julia-depot: setsid -w $5/julia -t 2,0 --startup-file=no $H/prog/load.jl $p $d 2>&1); rc=$?
  echo "$b $p $d: $(echo "$o" | grep -a '^load:' | cut -c1-300) exit $rc"; pkill -9 -f "output-o $D/" ; rm -rf $D; }
export -f one; export H R T
for b in ${BUILDS:-vanilla next fix}; do echo "# $b: $($(tree $b)/julia -e 'print(Base.GIT_VERSION_INFO.commit_short)')" >> $log; for d in $*; do echo "one $b $P $d '$(envof $b)' $(tree $b)"; done; done > $T/jobs
xargs -P ${PAR:-8} -d '\n' -n 1 bash -c < $T/jobs > $T/out; sort -V $T/out | tee -a $log
for b in ${BUILDS:-vanilla next fix}; do echo "$b $P: $(grep -c "^$b.*exit 142" $T/out) of $(grep -c "^$b" $T/out) do not end"; done | tee -a $log; rm -rf $T

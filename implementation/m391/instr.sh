#!/bin/bash
# m391 (E-849): the instructions (user) of prog/cost.jl's process and of a load of Pkg, builds in turn, N rounds: the median.   [N=5 BUILDS="next fix"] instr.sh <log>
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; echo "# instr | $(date -Is) $(hostname) | N=${N:-5}, 10^9 instructions" | tee $log
one() { env $(envof $1) perf stat -x, -e instructions:u $(tree $1)/julia -t 1,0 --startup-file=no "${@:2}" 2>&1 >/dev/null | grep instructions | cut -d, -f1; }
med() { sort -n | awk '{a[NR]=$1} END {printf "%.2f [%.2f, %.2f]", a[int((NR+1)/2)]/1e9, a[1]/1e9, a[NR]/1e9}'; }
T=$(mktemp -d -p $R/wt/m391-depot); for k in $(seq ${N:-5}); do for b in ${BUILDS:-next fix}; do one $b $H/prog/cost.jl >> $T/$b.all; one $b -e 'using Pkg' >> $T/$b.pkg; one $b -e 'x = 1' >> $T/$b.start; done; done
for w in all pkg start; do for b in ${BUILDS:-next fix}; do echo "$w $b $($(tree $b)/julia -e 'print(Base.GIT_VERSION_INFO.commit_short)'): $(med < $T/$b.$w)"; done; done | tee -a $log; rm -rf $T

#!/bin/bash
# the gates the serial run (final.sh gates) did not reach, side by side, and the stage gates: gates_rest.sh <build>   Log: logs/gates-rest-<build>.log
source "$(dirname "$0")/env.sh"; b=$1; export T=$(tree $b) R H LIB; G=$R/experiments/implementation/gates; export JULIA_DEPOT_PATH=$R/wt/s475r-depot-$b:$R/.julia-depot:; cd $R
L=$H/logs/gates-rest-$b.log; echo "# gates not reached by gates-all-$b.log | $(head_ $b)" > $L
(cd $G; ls *.jl | grep -v '^util.jl$') | while read g; do grep -q "^[A-Z]* $g" $H/logs/gates-all-$b.log || echo ${g%.jl}; done | xargs -P ${SLURM_CPUS_PER_TASK:-8} -I{} bash -c 'bash $H/../gates/run_all.sh $T {} 2>&1 | grep -v "^gates:"' >> $L
echo "# stage gates" >> $L; sed 's/#.*//' $G/stage_gates.txt | awk 'NF>=2 && $0 !~ /long/ {print $1, $2}' | xargs -P ${SLURM_CPUS_PER_TASK:-8} -L1 bash -c 'p=$LIB; [ $1 = stub ] && p=$R/experiments/implementation; o=$(nice $T/julia --startup-file=no $([ $1 = none ] || echo --project=$p) $R/experiments/implementation/$0 2>&1 </dev/null); r=$?; [ $r = 0 ] && echo "PASS $0" || { echo "FAIL $0 (exit $r)"; echo "$o" | tail -6 | sed "s/^/    /"; }' >> $L
echo "# passed $(grep -c ^PASS $L), failed $(grep -c ^FAIL $L)" >> $L

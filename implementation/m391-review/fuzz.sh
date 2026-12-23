#!/bin/bash
# m391-review (E-870): prog/fuzz.jl over builds and seeds.   [BUILDS="next fix" SEEDS="1 2 …" HOW="none once" N=60 TH=3,1 PAR=<cores/3>] fuzz.sh <log>
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; T=$(mktemp -d -p $R/wt/m391r-depot); { head_ "fuzz N=${N:-60} -t ${TH:-3,1} ${EXTRA:-}"; } >> $log
for b in ${BUILDS:-next fix}; do warm $b; gcc -O1 -shared -fPIC -I $(tree $b)/usr/include/julia -o $T/st-$b.so $H/prog/state.c || exit 1; echo "# $b: $(rev_ $b)" >> $log
  for h in ${HOW:-none once}; do for s in ${SEEDS:-1 2 3 4}; do
    echo "o=\$(env $(envof $b) $(off $b) RV_SO=$T/st-$b.so ${EXTRA:-X=1} timeout -s QUIT -k 10 130 $(tree $b)/julia -t ${TH:-3,1} --startup-file=no $H/prog/fuzz.jl $s $h ${N:-60} 2>&1); rc=\$?; [ \$rc = 0 ] || echo \"\$o\" > $H/logs/fuzz-$1-$b-$s-$h.txt; { echo \"\$o\" | grep -aE '^fuzz|^ERROR|rror:|signal \(' | cut -c1-700 | sed 's/^/$b /'; [ \$rc = 0 ] || echo \"$b $s $h: exit \$rc\"; }"; done; done; done > $T/jobs
xargs -P ${PAR:-$(( ${SLURM_CPUS_PER_TASK:-6} / 3 ))} -d '\n' -n 1 bash -c < $T/jobs | tee -a $log; rm -rf $T

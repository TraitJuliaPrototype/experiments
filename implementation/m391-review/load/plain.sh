#!/bin/bash
# plainfuzz.jl on v1.13.2 and on the merged build, 192 seeds each, 32 at a time: the load of run.sh
R=/p/projects/coen/julia-trait-bound; cd $R; H=wt/m391r-exp/implementation/m391-review/load
for t in julia-vanilla wt/m391r-julia; do export J=$t/julia H; export JULIA_DEPOT_PATH=$R/wt/hang391/depot-plain:
 echo "# $t $($J -e 'print(VERSION, " ", Base.GIT_VERSION_INFO.commit_short)') $(hostname) load $(cut -d' ' -f1 /proc/loadavg)"
 seq 1001 1192 | xargs -P 32 -I{} bash -c 'r=$(timeout -s KILL 140 $J -t 3,1 --startup-file=no $H/plainfuzz.jl {} 60 2>&1); rc=$?; m=$(echo "$r" | grep -E "^all end|^tasks that" | tail -1); echo "${m:-no answer, exit $rc: $(echo "$r" | grep -v "^$" | head -2 | tr "\n" " " | sed "s/[0-9]\{4,\}/N/g" | cut -c1-110)}"' | sort | uniq -c; done

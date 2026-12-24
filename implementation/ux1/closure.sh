#!/bin/bash
# what the binary needs beside itself: every shared library it maps when it runs, with its size
R=/p/projects/coen/julia-trait-bound; W=${WORK:-$R/wt/ux1-root/work}; cd $W
LD_DEBUG=files ./decay visit2.csv 2>&1 >/dev/null | grep -a -o 'calling init: .*' | awk '{print $3}' | sort -u | while read l; do echo "$(stat -Lc %s $l) $l"; done | sort -rn | awk '{s+=$1; print} END {print s/1e6 " MB in all"}' | sed "s|$R/||"
echo "--- a copy of the binary where the depot cannot be seen"; mkdir -p $R/wt/ux1-tmp/alone; cp decay visit2.csv $R/wt/ux1-tmp/alone; cd $R/wt/ux1-tmp/alone; JULIA_DEPOT_PATH=/nonexistent HOME=/nonexistent ./decay visit2.csv; echo "exit $?"; strings -a decay | grep -c "ux1-depot\|\.julia-depot"

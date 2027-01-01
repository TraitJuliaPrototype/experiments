#!/bin/bash
# one.sh: the session up to the build at a prompt (the build keeps its directory), twice; the parts of the build each alone.
#   tools-local/onnode.sh -c 8 -m 48G -t 40:00 -- <this>
source "$(dirname "$0")/common.sh"; N=${1:-one}; X=$U/$N; 
{ header
[ -d $U/$DEP/compiled ] || { workdir $U/pre; cd $U/pre; $J --startup-file=no --project=. -e 'using Pkg; Pkg.precompile(; timing=true)' 2>&1 | tail -12; }
workdir $X; { awk '/^#-- 7 the binary/{exit} {print}' $I/ux2/sessions/written.jl; cat $H/build-inputs.jl; } > $X/s.jl
session $X $X/s.jl s; tail -12 $X/s.tsv; grep -v '^$' $X/s.log | tail -40
header; } > $L/$N.log 2>&1; cat $L/$N.log

#!/bin/bash
# gate.sh <log name> <gate>...: gates in the library's project on a node; ROOT, DEPOT choose another library
S=/p/projects/coen/julia-trait-bound/wt/sc2-exp/implementation/sc2; L=$1; shift; cd /p/projects/coen/julia-trait-bound
tools-local/onnode.sh -c ${C:-8} -t 30 -- bash -c "source $S/env.sh; head_of; for g in $*; do s=\$SECONDS; PROJ=\$ROOT/TraitWorld bash $S/j.sh $S/../gates/\$g*.jl; echo \"\$g: exit \$?, \$((SECONDS-s)) s\"; done" > $S/logs/$L.log 2>&1

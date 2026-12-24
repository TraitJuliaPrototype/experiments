#!/bin/bash
# run.sh <log name> <script> [arguments]: a script of this directory on a node, in the library's project; its log under logs/
S=/p/projects/coen/julia-trait-bound/wt/sc2-exp/implementation/sc2; L=$1; shift
cd /p/projects/coen/julia-trait-bound
tools-local/onnode.sh -c ${C:-4} -t ${T:-30} -- bash -c "source $S/env.sh; head_of; PROJ=\${PROJ:-$PWD/wt/sc2-root/TraitWorld} bash $S/j.sh $S/$*" > $S/logs/$L.log 2>&1

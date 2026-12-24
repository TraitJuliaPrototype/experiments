#!/bin/bash
# pkgfile.sh <log name> <test file of TraitWorld>...: single test files of the library, on a node
S=/p/projects/coen/julia-trait-bound/wt/sc2-exp/implementation/sc2; L=$1; shift; cd /p/projects/coen/julia-trait-bound
tools-local/onnode.sh -c ${C:-4} -t 60 -- bash -c "source $S/env.sh; head_of; for f in $*; do PROJ=\$ROOT/TraitWorld bash $S/j.sh \$ROOT/TraitWorld/test/\$f; echo \"\$f: exit \$?\"; done" > $S/logs/$L.log 2>&1

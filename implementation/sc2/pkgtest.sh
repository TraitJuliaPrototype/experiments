#!/bin/bash
# pkgtest.sh <log name> <package>...: the packages' tests, on a node (Pkg writes the links of the root into Project.toml: undone), with the stage's julia, root and depot
S=/p/projects/coen/julia-trait-bound/wt/sc2-exp/implementation/sc2; L=$1; shift; cd /p/projects/coen/julia-trait-bound
tools-local/onnode.sh -c ${C:-8} -t 60 -- bash -c "source $S/env.sh; head_of; for p in $*; do \$J --startup-file=no --project=\$ROOT/\$p -e 'using Pkg; Pkg.test()'; echo \"\$p: exit \$?\"; git -C \$ROOT/\$p checkout -q -- Project.toml; done" > $S/logs/$L.log 2>&1

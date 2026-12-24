#!/bin/bash
# n.sh <probe.jl> [args]: a probe on a node, in the session's directory; its output to logs/<probe>.log
R=/p/projects/coen/julia-trait-bound; H=$R/wt/sch-exp/implementation/sch; p=$1; shift; L=$H/logs/$(basename $p .jl)${LABEL:+-$LABEL}.log
$R/tools-local/onnode.sh -c ${C:-4} -- bash -c 'cd '$R'/wt/sch-root/work; export JULIA_DEPOT_PATH='$R'/wt/sch-depot-'${SET:-main}':'$R'/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR='$R'/wt/sch-tmp; '"${ENVV:-}"' '$R'/wt/ops-julia2/julia --startup-file=no --project=. "$@"' _ $JLOPT $H/$p "$@" > $L 2>&1; echo "exit $?" >> $L; cut -c1-${W:-260} $L | head -${N:-200}

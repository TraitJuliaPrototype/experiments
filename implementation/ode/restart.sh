#!/bin/bash
# The session `s` anew: the stage's library, the base's port (ode-mix-root), on a node. restart.sh [job id to stop: this stage's own]
cd /p/projects/coen/julia-trait-bound; [ -n "$1" ] && scancel $1
# (the job of a session: the one of 8 hours and 40G, `squeue -o "%i %l %m"`)
XROOT=$PWD/wt/ode-mix-root DEPOT=$PWD/wt/ode-depot/mix-on nohup tools-local/onnode.sh -c 4 -m 40G -t 8:00:00 -- bash wt/ode-exp/implementation/ode/serve.sh ${S:-s} > wt/ode-tmp/srv-${S:-s}.job 2>&1 &

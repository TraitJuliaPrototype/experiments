#!/bin/bash
# measure.sh off|on|plain|python: a warm-up and three fresh sessions, then (Julia) one that counts what is compiled
R=/p/projects/coen/julia-trait-bound; H=$R/wt/ux1-exp/implementation/ux1
case $1 in
 off|on) export SET=$1 F=sessions/final.jl ;;
 plain) export SET=plain F=sessions/plain.jl WORK=$R/wt/ux1-root/work-plain JULIA=$R/julia-vanilla/julia ;;
 python) cd $R/wt/ux1-root/work-plain; export MPLCONFIGDIR=$R/wt/ux1-tmp/mpl PYTHON_BASIC_REPL=1
   for i in 0 1 2 3; do python3 $H/prompt.py --typed --prompt '>>> ' --log $H/logs/python-$i.log --tsv $H/logs/python-$i.tsv $H/sessions/python.py -- $R/wt/ux1-pyenv/bin/python -q > /dev/null; done; exit ;;
esac
for i in 0 1 2 3; do $H/run.sh final-$1-$i $F > /dev/null; done
TRACE=1 $H/run.sh final-$1-trace $F > /dev/null

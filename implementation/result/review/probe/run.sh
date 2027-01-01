#!/bin/bash
# One probe on one arm, its output to logs/<probe>-<arm>.log     A=result|base [P=<project>] tools-local/onnode.sh -c 4 -m 24G -t 20:00 -- bash <this> <probe>.jl [julia flags]
source "$(dirname "$0")/common.sh"; f=$1; shift
{ header; $J "$@" --project=${P:-$ROOT/TraitWorld} $D/$f 2>&1 < /dev/null; echo "exit $?"; } | tee $L/$(basename $f .jl)-$A${LOG:+-$LOG}.log

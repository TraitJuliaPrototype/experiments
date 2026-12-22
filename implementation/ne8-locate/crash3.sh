#!/bin/bash
# Finding 384 under gdb: tools-local/onnode.sh -c 4 -t 30:00 -m 24G -- bash wt/ne8l-exp/implementation/ne8-locate/crash3.sh
H0=$(cd "$(dirname "$0")" && pwd); R0=$(cd "$H0/../../../.." && pwd); T=ne8l-tw
export LIB=$R0/wt/$T DEPOT=$R0/wt/ne8l-depot-arms-$T; source $H0/common.sh
P=$H0/tmp-warm-$T; mkdir -p $P; cp $H/env/Project.toml $P/; cp $H/env/Manifest.toml $P/
{ header; FTA2_TRIAL=none timeout 900 gdb -batch -x $H0/crash.gdb --args $JT/usr/bin/julia --startup-file=no --project=$P $H0/warm.jl $H0/logs/gdbtmp; } > $H0/logs/crash-gdb.log 2>&1
rm -rf $P $H0/logs/gdbtmp*

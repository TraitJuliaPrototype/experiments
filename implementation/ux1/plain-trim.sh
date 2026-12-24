#!/bin/bash
# plain Julia v1.13.2's own trimmed build of the plain program (the build script Julia ships in test/trimming)
R=/p/projects/coen/julia-trait-bound; H=$R/wt/ux1-exp/implementation/ux1; V=$R/julia-vanilla; J=$V/julia
export JULIA_DEPOT_PATH=$R/wt/ux1-depot-plain:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/ux1-tmp; cd $R/wt/ux1-root/work-plain
hostname; a=$(date +%s)
$J -t 1 -J $V/usr/lib/julia/sys.so --startup-file=no --history-file=no --project=. --output-o plain-o.a --output-incremental=no --strip-ir --strip-metadata --experimental \
   --trim=${TRIM:-safe} $V/test/trimming/juliac-buildscript.jl $H/plain-program.jl --output-exe true > $H/logs/plain-trim-full.log 2>&1
echo "exit $? after $(( $(date +%s) - a )) s"; ls -la plain-o.a 2>&1
grep -c '^Verifier error' $H/logs/plain-trim-full.log; grep '^Trim verify finished' $H/logs/plain-trim-full.log; head -c 6000 $H/logs/plain-trim-full.log
gzip -f $H/logs/plain-trim-full.log

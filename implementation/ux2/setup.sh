#!/bin/bash
# writes the package images of the session's environment into the stage's own depot, timed.   tools-local/onnode.sh -c 8 -m 48G -t 30:00 -- <this>
source "$(dirname "$0")/common.sh"
{ header; workdir $U/pre; cd $U/pre; time $J --startup-file=no --project=. -e 'using Pkg; Pkg.precompile(; timing=true)'; du -sh $U/depot; } > $L/setup.log 2>&1; tail -30 $L/setup.log

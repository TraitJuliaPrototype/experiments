#!/bin/bash
# Run probes, each in a process of its own, with a limit of 10 minutes; logs/<probe>.log.
#     tools-local/onnode.sh -c 16 -t 0:40:00 -- bash wt/types-exp/implementation/types/runall.sh [probe names ...]
H=$(cd "$(dirname "$0")" && pwd)
cd "$H/probes"
ps=("$@"); [ ${#ps[@]} = 0 ] && ps=($(ls p*.jl | sed 's/\.jl$//'))
one() { timeout 600 bash "$1/run.sh" "$2.jl" > "$1/logs/$2.log" 2>&1; echo "$2 rc=$?"; }
export -f one
printf '%s\n' "${ps[@]}" | xargs -P 8 -I{} bash -c "one $H {}"

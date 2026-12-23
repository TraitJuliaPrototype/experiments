#!/bin/bash
# One round of a piece: its trait layer read by the check; the original's tests through the plain layer (setting off); then the same
# sources at members (its log is not read before the last round). Commit first.
#     round.sh <piece> <n> <module,module>
cd "$(dirname "$0")"; p=$1 n=$2 m=$3
SETTING=off bash one.sh instances.jl $p-r$n $p ../tier.jl,trait.jl,plain.jl $m $p/instances-r$n.txt &
bash one.sh check.jl $p-r$n $p ../tier.jl,trait.jl $m &
bash one.sh said.jl $p-r$n $p ../tier.jl,trait.jl &
wait
[ -n "${NOMEMBERS:-}" ] || TAIL=1 bash one.sh members.jl $p-r$n $p ../tier.jl,trait.jl,plain.jl $m $p/instances-r$n.txt

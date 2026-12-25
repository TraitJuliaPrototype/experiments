P=$(cd $(dirname ${BASH_SOURCE[0]}) && pwd)
q() { echo "#### ${SHOW:+shown: }$*"; LIMIT=150 bash $P/run.sh trace230.jl "$@" 2>&1 | grep -v '^arm'; }
q 2 2 2; q -2 2 2; q 1 2 2; q -1 -2 2 2; q 3 2; q 4 2; q 7 2; q 9 2; q 2 3; q 2 1; q 3 3 3; q -3 3 3
SHOW=1 q 3 2
SHOW=1 q -2 2 2

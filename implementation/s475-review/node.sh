#!/bin/bash
# onnode.sh, but never on csp14c08: a job that lands there ends at once and is asked for again.    node.sh <onnode options> -- <command>
R=/p/projects/coen/julia-trait-bound; o=(); while [ "$1" != -- ]; do o+=("$1"); shift; done; shift; cd $R
for k in $(seq 40); do
  tools-local/onnode.sh "${o[@]}" -- bash -c '[ "$(hostname -s)" = csp14c08 ] && exit 75; exec "$@"' _ "$@"; rc=$?
  [ $rc = 75 ] || exit $rc; sleep 20; done; echo "no other node in 40 tries"; exit 75

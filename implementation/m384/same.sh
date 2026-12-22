#!/bin/bash
# An image with no check, written by two runtimes on one system image (tree A's): sizes, and how many bytes differ.
# tools-local/onnode.sh -c 4 -t 30:00 -m 24G -- bash wt/m384-exp/implementation/m384/same.sh <julia tree A> <julia tree B>
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$H/../../../.." && pwd); source $R/env.sh > /dev/null 2>&1; ulimit -c 0
A=$(cd "$1" && pwd); B=$(cd "$2" && pwd); export JULIA_PKG_OFFLINE=true
{ echo "node $(hostname), $(date -Is), the system image of $(git -C $A rev-parse --short=10 HEAD); runtimes $(git -C $A rev-parse --short=10 HEAD) (A) twice, $(git -C $B rev-parse --short=10 HEAD) (B)"
  for a in A1:$A A2:$A B1:$B; do D=$R/wt/m384-depot-same-${a%%:*}; rm -rf $D; mkdir -p $D
    JULIA_DEPOT_PATH=$D:$R/.julia-depot: ${a#*:}/usr/bin/julia -J $A/usr/lib/julia/sys.so --startup-file=no --project=$H/env -e 'using TraitWorld, ODECore' 2>&1 | head -5; done
  D=$R/wt/m384-depot-same
  for p in TraitWorld ODECore; do for e in ji so; do f() { ls $D-$1/compiled/v1.13/$p/*.$e | head -1; }
    echo "$p.$e: A $(stat -c %s $(f A1)), A again $(stat -c %s $(f A2)), B $(stat -c %s $(f B1)) bytes; bytes that differ: A to A again $(cmp -l $(f A1) $(f A2) 2>/dev/null | wc -l), A to B $(cmp -l $(f A1) $(f B1) 2>/dev/null | wc -l)"; done; done; } > $H/logs/same.log 2>&1

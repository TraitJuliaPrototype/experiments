#!/bin/bash
# m424 (E-797): the library's precompile time and load time, plain first-use too, on the two trees in turn.   load.sh <rounds>
M=$(cd "$(dirname "$0")" && pwd); source $M/common.sh; o=$M/logs/load.log; : > $o
for a in w352c-julia m424-julia; do JT=$R/wt/$a; ARM=$a; header >> $o; done
for r in $(seq ${1:-3}); do for a in w352c-julia m424-julia; do
  d=$(mktemp -d $R/wt/m424-depot/load.XXXX); export JULIA_DEPOT_PATH=$d:$R/.julia-depot:; j="$R/wt/$a/julia --startup-file=no --project=$LIB"
  s=$(date +%s.%N); $j -e 'using TraitWorld' > /dev/null 2>&1; e=$(date +%s.%N)
  l=$(for i in 1 2 3 4 5 6 7; do $j -e 'print(@elapsed(using TraitWorld), "\n")'; done | sort -n | head -1)
  echo "$a: precompile and load $(echo "$e - $s" | bc) s; load, least of 7: $l s" >> $o; rm -rf $d
done; done; cat $o

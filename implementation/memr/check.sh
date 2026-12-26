#!/bin/bash
# check.sh <label> <programs.txt>[:names]...: the session's check of the same programs (../mem/review/check.jl), four processes; logs/<label>-check-<side>.log
source "$(dirname "$0")/env.sh"; label=$1; shift; D=$(mktemp -d); F=()
for a in "$@"; do f=${a%%:*}; [ -e "$f" ] || f=$M/review/$f; d=$D/$(basename $f .txt); mkdir -p $d; $J --startup-file=no $M/review/split.jl $f $d > /dev/null
  if [[ $a == *:* ]]; then for n in $(tr ',' ' ' <<< ${a#*:}); do F+=($d/$n.jl); done; else F+=($d/*.jl); fi; done
# (as run.sh: programs8's `pkg` programs take the set from the package ../mem/review/pk/MP)
for f in "${F[@]}"; do case $f in */pkg?.jl) { echo "using TraitWorld, MP"; sed '1,/^@noinline forget/d' $f; } > $f.new; mv $f.new $f;; esac; done; export JULIA_LOAD_PATH="@:@stdlib:$M/review/pk"
$J --startup-file=no --project=$TWP -e 'using TraitWorld'; N=${N:-4}
for i in $(seq 0 $((N-1))); do G=(); for ((k=i;k<${#F[@]};k+=N)); do G+=("${F[k]}"); done; $J --startup-file=no --project=$TWP $M/review/check.jl "${G[@]}" > $D/$i.out 2>&1 & done; wait
{ head_of; cat $D/*.out | grep "^CHECK\|^NOT" | sort; grep -L "^CHECK" $D/*.out | while read f; do tail -20 $f; done; echo DONE; } > $ME/logs/$label-check-$SIDE.log; rm -rf $D

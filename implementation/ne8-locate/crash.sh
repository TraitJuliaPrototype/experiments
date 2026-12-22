#!/bin/bash
# Finding 384: a second check of ODECore in a session after the first one's tables were emptied, by library; three processes each, one variant after another.
#     tools-local/onnode.sh -c 4 -t 40:00 -m 24G -- bash wt/ne8l-exp/implementation/ne8-locate/crash.sh <label> <tree>…
H0=$(cd "$(dirname "$0")" && pwd); R0=$(cd "$H0/../../../.." && pwd); label=$1; shift; out=$H0/logs/crash-$label.log; : > $out
for T in "$@"; do
  export LIB=$R0/wt/$T DEPOT=$R0/wt/ne8l-depot-arms-$T; source $H0/common.sh; header >> $out
  P=$H0/tmp-crash-$T; mkdir -p $P; cp $H/env/Project.toml $P/; sed "s#wt/ne8l-tw\"#wt/$T\"#" $H/env/Manifest.toml > $P/Manifest.toml
  $J --project=$P -e 'using TraitWorld, ODECore' > /dev/null 2>&1
  run() { n=$1; shift; for i in 1 2 3; do o=$("$@" 2>&1); r=$?; echo "$T $n: exit $r; $(echo "$o" | grep -m1 'signal\|verdicts\|rror') $(echo "$o" | sed -n '/signal/,$p' | grep -m1 ' at ' | sed 's#/p/.*/##')" >> $out; done; }
  U='using TraitWorld, ODECore; const B = TraitWorld.Bounds; r = check_bounds(ODECore)'; Z='r = check_bounds(ODECore); println("verdicts ", length(r.verdicts))'
  run "reset, gc, check"        $J --project=$P -e "$U; r = nothing; B.reset!(); GC.gc(); $Z"
  run "reset, check"            $J --project=$P -e "$U; r = nothing; B.reset!(); GC.enable(false); $Z"
  run "gc, a definition, check" $J --project=$P -e "$U; r = nothing; GC.gc(); zz() = 1; $Z"
  run "drop_code (a module's end in an image), gc, check" $J --project=$P -e "$U; r = nothing; B.drop_code!(); GC.gc(); $Z"
  run "reset, julia's tables emptied, gc, check" $J --project=$P -e "$U; r = nothing; B.reset!(); empty!(B.LOOKUPS); empty!(B.JRT); empty!(B.SPLITS); GC.gc(); $Z"
  run "reset, SPLITS emptied, gc, check" $J --project=$P -e "$U; r = nothing; B.reset!(); isdefined(B, :SPLITS) && empty!(B.SPLITS); GC.gc(); $Z"
  run "reset, JRT emptied, gc, check" $J --project=$P -e "$U; r = nothing; B.reset!(); empty!(B.JRT); GC.gc(); $Z"
  rm -rf $P
done

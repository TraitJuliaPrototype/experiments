#!/bin/bash
# the cases of the list before the switch, engine on: list.jl, ../ne9-review/sampled.jl, finding 420's twenty forms (../ne8b-review/reach420.jl), the second
# net's gates (372). logs/list-<label>.log      [STAGE=base] tools-local/onnode.sh -c 16 -m 60G -t 40:00 -- bash <this> <label> [part: list sampled reach gates]
source "$(dirname "$0")/common.sh"; l=$1; shift; o=$AH/logs/list-$l.log; T=$(mktemp -d); parts=${*:-list sampled reach gates}
$J --project=$LIB -e 'using TraitWorld' > $T/pre 2>&1
want() { [[ " $parts " == *" $1 "* ]]; }
want list && { (cd $AH; timeout 900 $J --project=$LIB $I/ne9-review/harness.jl list.jl) > $T/a-list 2>&1 & }
want sampled && { (cd $I/ne9-review; timeout 1500 $J --project=$LIB harness.jl sampled.jl) > $T/b-sampled 2>&1 & }
want gates && { sed 's#JULIA_LOAD_PATH"\] = join(\[envdir, "@stdlib"\]#JULIA_LOAD_PATH"] = join([envdir, "'$I'/ne8b/prefs-on", "@stdlib"]#' $I/gates/n93_*.jl > $T/n93.jl
  for g in n95 n96; do sed 's#join(\[envdir, "@stdlib"\]#join([envdir, "'$I'/ne8b/prefs-on", "@stdlib"]#' $I/gates/${g}_*.jl > $T/$g.jl; done; echo "include(\"$(ls $I/gates/n36_*.jl)\")" > $T/n36.jl
  for g in n93 n95 n96 n36; do { timeout 900 $J --project=$LIB $T/$g.jl; echo "GATE $g exit $?"; } > $T/d-$g 2>&1 & done; }
# (the forms at an entry's variable under the set, as the review wrote them, and at one under no bound)
sed -e 's/where {T<:Base.Equatable}\\n return/where {T}\\n return/' -e 's/"wr", k/"free", k/' -e '/(run1, "union"/d' $I/ne8b-review/reach420.jl > $T/free.jl
want reach && for k in $(grep -o '^ "[a-zA-Z]*" =>' $I/ne8b-review/reach420.jl | tr -d ' "=>'); do
  { timeout 200 $J --project=$LIB $I/ne8b-review/reach420.jl $k; $J --project=$LIB $T/free.jl $k; echo "$k: exit $?"; } > $T/c-$k 2>&1 & while [ $(jobs -r | wc -l) -ge 12 ]; do sleep 0.3; done; done; wait
{ header; cat $T/[abcd]*; } > $o; rm -rf $T
echo "wrong acceptances: list+sampled $(grep -c "WRONG ACCEPTANCE$\|WRONG ACCEPTANCE  " $o), 420 $(grep -c "^wr.*WRONG\|^free.*WRONG\|^union.*WRONG" $o)"; grep "WRONG\|false ref\|^GATE\|exit [1-9]" $o | cut -c1-200

#!/bin/bash
# ne8b (E-775; from the review's mkmut.sh and mutants.sh, E-769): the table on an engine broken on purpose. Each mutant is a copy of
# the library with one kind of kept question dropped; the table has to fail on it.
#     tools-local/onnode.sh -c 24 -t 6:00:00 -m 90G -- env JOBS=22 bash wt/ne8b-exp/implementation/ne8b/mutants.sh <label> [kind…]
# DB=<dir> gives a run beside another its own packages. One line per kind: the table's verdict. `trusted` and `residuals` are expected to pass (README, "Questions that never decide alone");
# since stage ne10 `passed` too: each method a call runs is asked beside it, and a method of a package that did not pass is not discharged.
source "$(dirname "$0")/common.sh"
label=$1; shift; M=$DB/mutants; S=$LIB; LD=${LOGS:-$H/logs}; out=$LD/mutants-$label.log
kinds=${@:-lookup global invoke code subtype meet signature passed discharged residuals trusted julia known asserts loose}
mk() { mkdir -p $M/m-$1; cp -r $S/{src,test,Project.toml} $M/m-$1/; [ -f $S/Manifest.toml ] && cp $S/Manifest.toml $M/m-$1/
  python3 -c 'import sys; p,a,b=sys.argv[1:]; s=open(p).read(); assert s.count(a)==1; open(p,"w").write(s.replace(a,b))' "$M/m-$1/src/bounds.jl" "$2" "$3" || exit 2; }
KA='    i = get!(K.index, (kind, a, b)) do'
header > $out; e=0
for k in $kinds; do
  case $k in
    julia) mk julia "            elseif q.kind === :julia
                keep_julia!(K, R, st, q.a)" "            elseif q.kind === :julia" ;;
    known) mk known "                keep_known!(K, R, st, q.a::KnownRow)" "                nothing" ;;
    asserts) mk asserts "function asserts(K::Kept, @nospecialize(m))
" "function asserts(K::Kept, @nospecialize(m))
    return false
" ;;
    loose) mk loose "append!(rests, st.loose))" "rests)" ;;
    *) mk $k "$KA" "    kind === :$k && return answer_of(kind, a, b, world)
$KA" ;;
  esac
  LIB=$M/m-$k JT=$JT DB=$M/db bash $H/table.sh mutant-$label-$k > /dev/null 2>&1
  L=$LD/table-mutant-$label-$k.log; v=$(grep '^VERDICT' $L); w=$(grep '^wrong acceptances\|^passes held' $L | awk -F'[: ]+' '{match($0, /: [0-9]+/); t+=substr($0, RSTART+2, RLENGTH-2)} END {print t+0}')
  echo "dropped $k: $w wrong acceptances or passes held wrongly; ${v:0:200}" | tee -a $out
  case $k in trusted|residuals|passed) [ "$v" = "VERDICT: PASS" ] ;; *) [ "$w" -gt 0 ] ;; esac || e=1
done
[ $e = 0 ] && echo "MUTANTS: as expected" | tee -a $out || echo "MUTANTS: NOT as expected" | tee -a $out; exit $e

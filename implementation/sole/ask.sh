#!/bin/bash
# part 1's first question: does the build's question, asked while a package's image is written, say what it says in a session? Real packages (../engrev/cases/);
# SOLE_TEST=<file>: at the module's end each entry is asked with the build's Base as the library's image holds it ("laid") and without it ("none"). logs/ask-<case>.log
#     tools-local/onnode.sh -c 16 -m 80G -t 1:00:00 -- bash <this> [case…]
H0=$(cd "$(dirname "$0")" && pwd); export NOTRIM=1; source $H0/common.sh
$J --project=$LIB -e 'using TraitWorld' > $TMPDIR/pre.out 2>&1; tail -5 $TMPDIR/pre.out
one() { c=$1; o=$H0/logs/ask-$c.log; export SOLE_TEST=$TMPDIR/ask-$c.sole; rm -f $SOLE_TEST; bash $H0/../engrev/cases/three.sh $c > $o 2>&1; cat $SOLE_TEST >> $o
  D=$TMPDIR/three-$c-$ARM; cat > $D/ahead.jl <<X
using TraitWorld
for p in ("A", "B", "C")
    isdir("$D/${c^}\$p") || continue
    N = Symbol("${c^}", p)
    M = try Base.require(Main, N) catch; continue end
    r = Base.invokelatest(builds_ahead, M)
    for e in r.entries; println(stderr, "SOLE session|", M, "|", TraitWorld.Bounds.entry_name(e.verdict.method), "|", e.state, "|", first(replace(TraitWorld.Bounds.ahead_reason(e), r"\\s+" => " "), 300)); end
    println(stderr, "SOLE session time|", M, "|", round(r.ask_seconds; digits = 2), " s, asked ", r.asked, ", check ", round(r.check_seconds; digits = 2))
end
X
  $J --project=$D/env $D/ahead.jl >> $o 2>&1; }
for c in ${*:-config wide heap parser fixed}; do LINES_=400 one $c & done; wait
for c in ${*:-config wide heap parser fixed}; do echo "== $c"; grep -a 'SOLE.*time' $H0/logs/ask-$c.log; for a in laid none session; do grep -a "SOLE $a|" $H0/logs/ask-$c.log | sed "s/SOLE $a|//" | sort > $TMPDIR/$c.$a; done
  echo "laid against session: $(diff $TMPDIR/$c.laid $TMPDIR/$c.session | grep -c '^[<>]') lines differ of $(wc -l < $TMPDIR/$c.session); none against session: $(diff $TMPDIR/$c.none $TMPDIR/$c.session | grep -c '^[<>]')"; done

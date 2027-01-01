#!/bin/bash
# speed.jl by turns on the base and the stage, and plain code (opt's first.jl and plainrun.jl, tjoin's plain.jl) on both and on v1.13.2.   N=5 tools-local/onnode.sh -c 4 -m 40G -t 1:00:00 -- bash <this>     logs/speed.log
P=$(cd "$(dirname "$0")" && pwd); R=/p/projects/coen/julia-trait-bound; N=${N:-5}; I=$P/../..
run() { ( case $1 in base) export JT=$R/wt/tjoin-julia ROOT=$R/wt/tjoin-root ;; vanilla) export JT=$R/julia-vanilla ;; esac; source $P/common.sh; shift; "$@" ); }
s() { $J --project=$ROOT/work $P/speed.jl; }; r() { $J $I/opt/probe/plainrun.jl; }
f() { perf stat -x, -e instructions:u -o $X/p-$1 $J $I/opt/probe/first.jl > $X/first-$1 2>&1; echo "CASE	first.jl, M instructions	$(grep instr $X/p-$1 | awk -F, '{printf "%.0f", $1 / 1e6}')"; }
source $P/common.sh; X=$(mktemp -d -p $TMPDIR); export X
for a in base result; do run $a s > $X/warm-$a 2>&1; done
for i in $(seq $N); do for a in base result; do run $a s 2>&1 | sed "s/^CASE/$a/" >> $X/all; done; done
for i in 1 2 3; do for a in vanilla base result; do { run $a r; run $a f $a; } 2>&1 | sed "s/^CASE/$a/" >> $X/all; done; done
for a in base result; do run $a eval '$J -e "for m in (Core, Base), n in names(m); isdefined(m, n) || continue; t = getglobal(m, n); t isa Type && println(t); end"' | sort -u > $X/n-$a; done; comm -12 $X/n-base $X/n-result > $X/n0
run vanilla eval '$J -e "for m in (Core, Base), n in names(m); isdefined(m, n) || continue; t = getglobal(m, n); t isa Type && println(t); end"' | sort -u | comm -12 - $X/n0 > $X/n
for a in vanilla base result; do run $a eval '$J $I/tjoin/probes/plain.jl $X/pl-'$a' $X/n' > $X/l-$a 2>&1 & done; wait
{ run base header; run result header
python3 - $X/all <<'Q'
import sys
d = {}
for l in open(sys.argv[1]):
    p = l.rstrip("\n").split("\t")
    if len(p) == 3 and p[0] in ("vanilla", "base", "result"): d.setdefault(p[1], {}).setdefault(p[0], []).append(float(p[2]))
print("case (the least of the processes)\tvanilla\tbase\tresult\tresult/base")
for k, v in d.items(): m = {a: min(x) for a, x in v.items()}; print(k, *(f"{m[a]:.4g}" if a in m else "-" for a in ("vanilla", "base", "result")), f"{m['result'] / m['base']:.2f}" if "base" in m and "result" in m else "-", sep="\t")
Q
grep -v "^CASE\|^vanilla\|^base\|^result" $X/all | head -20
for a in base result; do cmp $X/first-vanilla $X/first-$a && echo "first.jl: $a prints what v1.13.2 prints"; cmp $X/pl-vanilla $X/pl-$a && echo "tjoin/probes/plain.jl: $a answers what v1.13.2 answers ($(wc -l < $X/pl-$a) lines)"; done; } 2>&1 | tee $L/speed.log; rm -rf $X

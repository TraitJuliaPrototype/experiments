#!/bin/bash
# session.sh [name]: the target session typed at a real prompt (../sch/prompt.py): a quick binary, an edit of the right-hand side
# and the binary again, twice; the trimmed binary at the end. Then the three compared: text and pictures, a wrong file, no file,
# and what a run compiles, with standard output a file, a pipe and a terminal. The prepared image is there before.
R=/p/projects/coen/julia-trait-bound; H=$R/wt/quick-exp/implementation/quick2; N=${1:-session}; W=$R/wt/quick2-tmp/$N
rm -rf $W; mkdir -p $W/p/s; cp $H/../ux1/data/*.csv $W/p/; for f in $R/wt/quick-root/work/*.csv; do cp -n $f $W/p/; done
sed '/^#-- 7 the binary/,$d' $H/../sch/sessions/target.jl > $W/target.jl
edit() { printf 'function decay!(du, u, p, t)\n    @. du = -p * u / (1 + u / %s)\n    nothing\nend\n' $1; }
{ cat <<'J'
#-- 7 a quick binary
make_executable(main, "decay"; quick = true)
#-- 8 its run
run(`./decay visit2.csv`)
#-- 9 the right-hand side edited
J
edit 30; cat <<'J'
#-- 9 a quick binary
make_executable(main, "decay"; quick = true)
#-- 9 its run
run(`./decay visit2.csv`)
#-- 10 edited again
J
edit 20; cat <<'J'
#-- 10 a quick binary
make_executable(main, "decay"; quick = true)
#-- 10 the session
cd(() -> analyze("../visit2.csv"), "s")
#-- 11 the trimmed binary
make_executable(main, "small")
J
} >> $W/target.jl
export JULIA_DEPOT_PATH=$R/wt/quick2-depot:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/quick2-tmp; cd $W/p
strip() { sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g; s/\r//g'; }
{ hostname; date -Is; cat /proc/loadavg; [ -n "$KEEP" ] || python3 $H/../sch/prompt.py --log $W/out.txt --tsv $W/out.tsv ${TRACE:+--trace $W/trace.txt} $W/target.jl -- $R/wt/ops-julia2/julia ${TRACE:+--trace-compile=$W/trace.txt} --startup-file=no --banner=no --history-file=no --project=$R/wt/quick-root/work > /dev/null; echo "session exit $?"; cat $W/out.tsv
sed -n '/a quick binary/,$p;/make_executable(main/,$p' $W/out.txt | strip | cut -c1-400
echo "=== quick against trimmed, each in a directory of its own"
for p in decay small; do mkdir -p $p.d; (cd $p.d; for f in visit2 visit1 full wrong wrongtype none; do ../$p ../$f.csv; echo "exit $?"; [ $f = visit2 ] && cp hist.png h2.png && cp fit.png f2.png; done > out.txt 2>&1); done
cat decay.d/out.txt; cmp decay.d/out.txt small.d/out.txt && echo "text equal"
for x in hist fit; do cmp decay.d/$x.png small.d/$x.png && echo "$x.png equal"; done
cmp s/hist.png decay.d/h2.png && cmp s/fit.png decay.d/f2.png && echo "pictures equal to the session's (visit2)"
echo "=== what a run compiles: --trace-compile, output to a file, a pipe, a terminal"
mkdir -p t; sed "s/--startup-file=no/--startup-file=no --trace-compile=\"\$TRACE\"/; s#\"\$here\"/#$W/p/#" decay > t/decay; chmod +x t/decay
TRACE=$W/tf ./t/decay visit2.csv > $W/of; TRACE=$W/tp ./t/decay visit2.csv | cat > $W/op; TRACE=$W/tt script -qc "./t/decay visit2.csv" /dev/null | strip > $W/ot
# (control: the trace is a file only where something is compiled)
sed "s#[^ ]*/load.jl#-e 'println(sum(big, [0x01, 0x02]))'#" t/decay > t/control; chmod +x t/control; TRACE=$W/tc ./t/control > /dev/null
wc -l $W/of $W/op $W/ot; for x in tf tp tt tc; do echo "$x: $(cat $W/$x 2>/dev/null | wc -l) compiled"; done
echo "=== start: whole runs, seconds"; for p in decay small decay small; do for i in 1 2 3 4 5; do s=$(date +%s%N); ./$p visit2.csv > /dev/null; e=$(date +%s%N); echo -n "$(( (e-s)/1000000 )) "; done; echo "ms $p"; done
ls -la decay small decay.quick; } > $H/logs/$N.log 2>&1

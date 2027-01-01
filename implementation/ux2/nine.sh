#!/bin/bash
# the session followed by step 9 (sessions/nine.jl), twice; then the binaries: output against the session's, sizes, start, errors, libraries.
#   tools-local/onnode.sh -c 8 -m 48G -t 1:00:00 -- <this>
source "$(dirname "$0")/common.sh"; X=$U/nine; rm -rf $X
{ header
for k in 1 2; do workdir $X/$k; session $X/$k $H/sessions/nine.jl s; echo "== run $k"; cat $X/$k/s.tsv; done
cd $X/2; echo "== sizes"; ls -lL decay quick small small-fast; ls -l decay quick small small-fast quick.* 2>/dev/null; du -sh quick.quick 2>/dev/null
echo "== step 9: five runs each by turns (20,000 draws), then the quick one"
for i in 1 2 3 4 5; do for b in quick small small-fast; do [ -e $b ] && { echo "--- $b"; ( TIMEFORMAT='whole %R s'; time ./$b visit1.csv 20000 ) 2>&1; }; done; done
echo "== same output: the session's analyze and the binary decay"
awk '/^#-- 7 the binary/{exit} {print}' $I/sch/sessions/target.jl > defs.jl
for f in visit1 visit2 full; do
  mkdir -p same/s same/b; cp *.csv same/s/; cp *.csv same/b/
  (cat defs.jl; echo "open(\"out.txt\", \"w\") do io; redirect_stdout(() -> analyze(\"$f.csv\"), io); end") > $f.jl
  $J --startup-file=no --project=. -e 'cd(ARGS[1]); include(ARGS[2])' $PWD/same/s $PWD/$f.jl > $f.session.log 2>&1; echo "session exit $?"
  (cd same/b; ../../decay $f.csv > out.txt; echo "binary exit $?")
  for x in out.txt hist.png fit.png; do if cmp -s same/s/$x same/b/$x; then echo "$f $x identical ($(stat -c %s same/b/$x) bytes)"; else echo "$f $x DIFFERS"; fi; done
  echo "--- the output"; cat same/b/out.txt
done
echo "== wrong files"
for a in wrong.csv wrongtype.csv none.csv ""; do echo "--- ./decay $a"; ./decay $a > out.txt 2> err.txt; c=$?; sed 's/^/out: /' out.txt; sed 's/^/err: /' err.txt | head -30; echo "exit $c, $(wc -l < err.txt) lines on stderr"; done
echo "== times, 10 runs each (s, median)"
python3 -I - "$PWD/decay" <<'P'
import subprocess, time, statistics, sys
for c in ([sys.argv[1], "visit2.csv"], [sys.argv[1], "none.csv"], [sys.argv[1]], ["/bin/true"]):
    t = []
    for _ in range(10):
        a = time.perf_counter(); subprocess.run(c, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL); t.append(time.perf_counter() - a)
    print(" ".join(c[1:]) or c[0].split("/")[-1], round(statistics.median(t), 3), "min", round(min(t), 3))
P
echo "== libraries the binary maps"
LD_DEBUG=files ./decay visit2.csv 2>&1 >/dev/null | grep -a -o 'calling init: .*' | awk '{print $3}' | sort -u | while read l; do echo "$(stat -Lc %s $l) $l"; done | sort -rn | awk '{s+=$1; if (NR<=12) print} END {print s/1e6 " MB in all, " NR " files"}' | sed "s|$R/||; s|$U/|U/|"
mkdir -p alone; cp decay visit2.csv alone/; (cd alone; JULIA_DEPOT_PATH=/nonexistent HOME=/nonexistent ./decay visit2.csv 2>&1 | head -5; echo "exit ${PIPESTATUS[0]}")
echo "== with bundle = true"
(cat defs.jl; echo 'make_executable(main, "decay-bundle"; bundle = true)') > bundle.jl
$J --startup-file=no --project=. bundle.jl > bundle.log 2>&1; echo "exit $?"; grep -v '^ ' bundle.log | tail -12 | cut -c1-300; du -shL decay-bundle 2>/dev/null; ls -l decay-bundle/bin 2>/dev/null
header
} > $L/nine.log 2>&1; cp $X/2/s.log $L/nine-session.log; cat $L/nine.log

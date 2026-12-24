#!/bin/bash
# binary.sh <label>: the binary the session built, on every file, with its exit codes and times
R=/p/projects/coen/julia-trait-bound; H=$R/wt/ux1-exp/implementation/ux1; W=${WORK:-$R/wt/ux1-root/work}; B=${BIN:-decay}; cd $W
{ hostname; ls -l $B; ldd $B | awk '{print $1, $3}'
for a in visit1.csv visit2.csv full.csv wrong.csv wrongtype.csv none.csv "" ; do
  echo "--- ./$B $a"; ./$B $a > out.txt 2> err.txt; c=$?; sed 's/^/out: /' out.txt; sed 's/^/err: /' err.txt | cut -c1-300 | head -40; echo "exit $c"; done
echo "--- times, 10 runs each (s, median): ./$B visit2.csv; ./$B none.csv; /bin/true"
python3 -I - "$PWD/$B" <<'P'
import subprocess, time, statistics, sys
for c in ([sys.argv[1], "visit2.csv"], [sys.argv[1], "none.csv"], ["/bin/true"]):
    t = []
    for _ in range(10):
        a = time.perf_counter(); subprocess.run(c, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL); t.append(time.perf_counter() - a)
    print(" ".join(c[1:]) or "true", round(statistics.median(t), 3), "min", round(min(t), 3))
P
./$B visit2.csv > /dev/null; sha256sum hist.png fit.png; } > $H/logs/$1.log 2>&1

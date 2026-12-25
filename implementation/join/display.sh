#!/bin/bash
# finding 981: what the display compiles, instance by instance, on the arms of describe.sh: logs/display-<arm>.log      tools-local/onnode.sh -c 4 -m 20G -t 30:00 -- bash <this> <arm…>
H=$(cd "$(dirname "$0")" && pwd); source <(sed -n '/^H=/,/^printf/p' $H/describe.sh | sed 's/^H=.*source/source/; s/^n=.*$//; s/^printf.*//' | sed "1i H=$H; R=/p/projects/coen/julia-trait-bound; W=\$R/wt; I=\$H/..")
for a in "$@"; do ( arm $a; P=$H/probes/display.jl
  printf '#-- 1 using\nusing TraitTables, TraitCSV\n#-- 2 read\nt = TraitCSV.read("visit1.csv")\n#-- 3 warm\ninclude("%s"); D.start()\n#-- 4 describe\ndescribe(t)\n#-- 5 stop\nD.stop("%s")\n' $P $H/logs/display-$a.log > $RT/in.jl
  $J --project=$RT/work -e 'using TraitTables, TraitCSV' > /dev/null 2>&1
  python3 -I $I/sch/prompt.py --log $RT/d.txt --tsv $RT/d.tsv $RT/in.jl -- $J --banner=no --history-file=no --project=$RT/work > /dev/null 2>&1; grep describe $RT/d.tsv; head -1 $H/logs/display-$a.log ); done

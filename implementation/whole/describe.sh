#!/bin/bash
# finding 981: what `describe` of a table compiles at a prompt, with its times, on the base before stages rec, ends and keep, on `next` and on the stage; logs/describe.log
#     tools-local/onnode.sh -c 2 -m 12G -t 20:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd)
for a in base next stage; do export STAGE=$a; source $D/common.sh; T=$TMPDIR/desc-$a; mkdir -p $T; cp $W/whole-root/work/*.csv $T; cd $T; header; rm -f trace
  printf '#-- 1 using\nusing TraitTables, TraitCSV\n#-- 2 read\nt = TraitCSV.read("visit1.csv")\n#-- 3 describe\ndescribe(t)\n#-- 4 again\ndescribe(t)\n' > in.jl
  python3 -I $I/sch/prompt.py --log o.txt --tsv o.tsv in.jl -- $J --trace-compile=$T/trace --trace-compile-timing --banner=no --history-file=no --project=$WORK > /dev/null 2>&1; cat o.tsv
  grep -a "precompile(" trace | awk '{for(i=1;i<=NF;i++) if($i=="#="){print $(i+1), $0; break}}' | sort -rn | head -8 | cut -d' ' -f2- | cut -c1-260; done > $D/logs/describe.log 2>&1

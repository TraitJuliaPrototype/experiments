#!/bin/bash
# finding 980: does a session leave what its checks found for the next one? The same program by a script and typed at a prompt, the store of checks emptied before
# each; probes/left.jl prints at exit what was left and for which packages. logs/left-<arm>.log
#     [STAGE=next] tools-local/onnode.sh -c 4 -m 30G -t 1:00:00 -- bash <this>
export STORE=1; source "$(dirname "$0")/common.sh"; C=${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks; T=$TMPDIR/left-$ARM; rm -rf $T; mkdir -p $T/s $T/sample; cp $W/whole-root/work/*.csv $T; cd $T
run() { n=$1; shift; echo "== $n"; rm -rf $C; "$@" 2>&1 | sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g' | grep -a "^LEFT\|^ROOTS\| ms;\|ERROR" | cut -c1-700; for k in $(seq 240); do ls $C/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done; echo "images left: $(ls $C/*.so 2>/dev/null | wc -l)"; }
{ header; run "a script" $J --project=$WORK -L $I/whole/probes/left.jl $I/kept/binary.jl $T
  { echo "#-- 0 at exit"; echo "include(\"$I/whole/probes/left.jl\")"; sed '/^#-- 7 the trimmed/,$d' $I/whole/probes/session.jl; } > in.jl
  run "a prompt" bash -c "python3 -I $I/sch/prompt.py --log $T/out.txt --tsv $T/out.tsv in.jl -- $J --banner=no --history-file=no --project=$WORK > /dev/null 2>&1; cat $T/out.txt"; grep "quick\|exit" $T/out.tsv
  echo 'println("DATES ", [k.name for k in keys(Base.loaded_modules) if k.name == "Dates"], " its image ", [k.name for k in keys(Base.loaded_precompiles) if k.name == "Dates"])' > d.jl
  echo "== is Dates a loaded package, after \`using TraitTables\`? a script, a prompt"; $J --project=$WORK -e "using TraitTables; include(\"$T/d.jl\")"
  printf '#-- 1 using\nusing TraitTables\n#-- 2 asked\ninclude("d.jl")\n' > in3.jl; python3 -I $I/sch/prompt.py --log o3.txt --tsv o3.tsv in3.jl -- $J --banner=no --history-file=no --project=$WORK > /dev/null 2>&1; sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g' o3.txt | grep -a "^DATES"; } > $AH/logs/left-$ARM.log 2>&1

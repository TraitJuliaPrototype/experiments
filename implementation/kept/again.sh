#!/bin/bash
# again.sh [sessions]: the target program's first check in new sessions, one after the other, each once the writer of the one before is done; the store of checks is
# emptied first. OUT=directory: each session's verdicts, compared with the first's
source "$(dirname "$0")/env.sh"; head_of; N=${1:-3}; O=${OUT:-$R/wt/keep-work/again}; mkdir -p $O; cd $WORK
D=${JULIA_DEPOT_PATH%%:*}/compiled/v1.13/checks; [ "${KEEP:-0}" = 1 ] || rm -rf $D
$J --startup-file=no --project=$WORK -e 'using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations' || exit 1
for i in $(seq $N); do
  echo "session $i"; t=$(date +%s%N); OUT=$O/v$i.txt $J --startup-file=no --project=$WORK $KH/${ASK:-ask.jl}; echo "$(( ($(date +%s%N) - t) / 1000000 )) ms in all"
  for k in $(seq 600); do ls $D/writer.p* >/dev/null 2>&1 || break; sleep 0.5; done; echo "written after $((k / 2)) s"; tail -3 $D/writer.log; ls -l $D | awk '{print $5, $9}' | grep "so\|sigs"
  [ $i = 1 ] || cmp $O/v1.txt $O/v$i.txt && echo "verdicts equal to the first session's"
done

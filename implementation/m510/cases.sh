#!/bin/bash
# m510 (E-881): cases.jl, a process per history, or with `each` one per history and way (where a crash hides the rest).
#      TREE=<tree> cases.sh [each]
source "$(dirname "$0")/common.sh"; cd $H; o=$H/logs/cases-$L${1:+-$1}.log; header > $o; export J t=$(tmpd)
$J -e 'using TraitWorld' >> $o 2>&1
one() { h=$1 w=$2 f="$t/$3"; timeout -k 5 600 $J cases.jl "$h" ${w:+"$w"} > $f.o 2>&1 || echo "$h${w:+, $w}  CRASH $(grep -am1 -oE 'signal [0-9]+|ERROR.*' $f.o) WRONG" >> $f.o
  grep -E '^  WRONG|DONE|CRASH' $f.o | cut -c1-220 > $f.r; }; export -f one
$J cases.jl list > $t/list; echo > $t/ways; [ -n "$1" ] && $J cases.jl ways > $t/ways
n=100; while IFS= read -r h; do while IFS= read -r w; do n=$((n+1)); printf '%s\0%s\0%s\0' "$h" "$w" "$n"; done < $t/ways; done < $t/list | xargs -0 -P ${PAR:-14} -n 3 bash -c 'one "$1" "$2" "$3"' _
cat $t/*.r | { if [ -n "$1" ]; then grep -vE '^  WRONG'; else cat; fi; } >> $o
echo "runs right $(grep -c 'DONE.*right$' $o), wrong $(grep -cE 'DONE.*WRONG$|CRASH' $o), of them crashed $(grep -c CRASH $o)" >> $o; tail -1 $o

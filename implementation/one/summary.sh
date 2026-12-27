#!/bin/bash
# The table of the README from the committed logs: calls (caller, line, callee, variable) by the callee's owner, the binding, its origin, whose code makes the call.   bash summary.sh > logs/summary.log
cd "$(dirname "$0")/logs"
row() { awk -F'\t' -v t="$1" '$1==t {k=$3"\t"$4"\t"$5"\t"$6; c=$2"|"k"|"$9"|"$10"|"$11"|"$13"|"$15; if (!(c in s)) {s[c]=1; n[$2"\t"k]++}} END {for (x in n) print x"\t"n[x]}' "${@:2}" | sort; }
echo "== point 1: the checks of the twelve modules (module, binding, callee, origin, caller's code, calls)"; row CALL calls/*.log
echo "== point 2: the builds (program, …)"; row BUILD prog/*.log
echo "== the calls themselves, but for left_open"
grep -h '^CALL\|^BUILD' calls/*.log prog/*.log | awk -F'\t' '$3!="left_open" {print $1"\t"$2"\t"$3"\t"$4"\t"$5"\t"$6"\t"$10"\t"$11"\t"$13"\t"$12"\t"$14"\t"$15}' | sort | uniq -c
echo "== left_open in a package's own code (caller's line, callee, variable)"
grep -h '^CALL\|^BUILD' calls/*.log prog/*.log | awk -F'\t' '$3=="left_open" && $6=="own_code" {print $1"\t"$2"\t"$4"\t"$10"\t"$11"\t"$13"\t"$12"\t"$14"\t"$15}' | sort | uniq -c

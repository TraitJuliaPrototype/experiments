#!/bin/bash
# w197-review: the binaries locate.sh keeps (wt/w197-review-bin/), compared: their sections (`size -A`, the sections over
# 1 kB) and the functions one has and the other lacks (`nm`, names without their numeric suffix, counted). Seconds; runs
# on the login node. Log: logs/symbols.txt
B=$(cd "$(dirname "$0")/../../.." && pwd)/../wt/w197-review-bin; B=$(cd $B && pwd)
L=$(dirname "$0")/logs/symbols.txt
syms() { nm -S --defined-only $1 | awk '$3 ~ /[tT]/ {n=$4; gsub(/_[0-9]+(_gfthunk)?$/, "", n); print n}' | sort | uniq -c; }
{
echo "# symbols $(date -Is) | $B"
for f in $(ls $B); do echo "## $f: $(stat -c %s $B/$f) bytes"; size -A $B/$f | awk '$2 > 1000 && $1 ~ /^\./ {printf "  %s %s\n", $1, $2}'; done
for p in "table-next-none table-fix-none" "table-fix-none table-fix-nomember" "table-fix-none table-fix-nodef" "ode-next-none ode-fix-none"; do
  set -- $p; echo "## functions: $1 (<) against $2 (>)"
  diff <(syms $B/$1) <(syms $B/$2) | grep -E '^[<>]' | grep -vE 'j_[0-9]+$|gfthunk' | sed 's/^/  /'
done
} > $L
cat $L

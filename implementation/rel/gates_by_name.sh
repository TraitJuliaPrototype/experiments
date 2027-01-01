#!/bin/bash
# The stage's gates on an arm, with the product setting and with --compile-by-facts=all: logs/gates-<arm><tag>.log.     A=<arm> [LIB=<tree>] [TAG=<tag>] tools-local/onnode.sh -c 12 -m 40G -- bash <this> [gate …]
source "$(dirname "$0")/common.sh"; G=$H/../gates; [ $# -gt 0 ] || set -- $(cd $G; ls n44?_*.jl | cut -d_ -f1)
$J --project=$LIB -e 'using TraitWorld' || exit 2; export J LIB G
one() { l=$(timeout -s KILL 900 $J $2 --project=$LIB $G/$1_*.jl 2>&1 < /dev/null); e=$?; echo "$1 ${2:-product}: exit $e, $([ $e = 0 ] && echo "$l" | tail -1 || echo "$l" | grep -a 'ERROR: \|Unreachable\|signal' | head -1 | cut -c1-400)"; }
export -f one
{ header; for g in $*; do for f in "" --compile-by-facts=all; do printf '%s\0%s\0' "$g" "$f"; done; done | xargs -0 -n 2 -P 6 bash -c 'one "$0" "$1"' | sort; } > $H/logs/gates-$A${TAG:-}.log; cat $H/logs/gates-$A${TAG:-}.log

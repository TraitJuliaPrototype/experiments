#!/bin/bash
# C-192 (E-616): Julia's `Compiler/inline` and `Compiler/inference` tests on julia trees (the fix, next, vanilla), one
# run each, niced; the test summary of each (passes, failures, errors, broken). Logs: logs/base-<tree label>-<test>.log.
#     tools-local/onnode.sh -c 4 -m 64G -t 1:00:00 -- bash <this> <label>:<julia tree> [...]   (TESTS, SUFFIX: a subset, a log suffix)
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
for lt in "$@"; do
  l=${lt%%:*}; T=$R/${lt#*:}
  for t in ${TESTS:-Compiler/inline Compiler/inference}; do
    f=$H/logs/base-$l-$(echo $t | tr / _)${SUFFIX:-}.log; s=$(date +%s)
    nice -n 10 "$T/julia" --startup-file=no -e "Base.runtests([\"$t\"]; ncores=1)" > "$f" 2>&1; rc=$?
    echo "$l $(git -C $T log -1 --format=%h) $t | exit $rc | $(( $(date +%s) - s )) s | $(grep -E 'SUCCESS|FAILURE' "$f" | tail -1 | tr -s ' ') | $(grep -A3 -E '^Test Summary' "$f" | tail -2 | tr -s ' ' | tr '\n' ' ')"
  done
done

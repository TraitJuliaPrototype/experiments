#!/bin/bash
# Steps 2: every build, tool and form in its own process (a tool may abort). onnode.sh -c 16 -- bash grad.sh <build>...
source "$(dirname "$0")/common.sh"
export H L S R ENVD
export -f jl jbin twdir
PLAIN="plain_one plain_mix plain_closure"
TRAIT="known boxed wrapped stored boxvec callable callwrapped known64 boxed64 stored64 boxvec64 callable64"
for b in "$@"; do
  forms=$PLAIN; [ $b != v ] && forms="$PLAIN $TRAIT"
  for t in fwd enzrev enzfwd moon; do for f in $forms; do
    # the Float64 forms refuse ForwardDiff's number type, as an annotation would
    [ $t = fwd ] && case $f in *64) continue ;; esac
    echo "$b $t $f"
  done; done
done | TL=900 xargs -P ${P:-8} -n 3 bash -c 'jl $0 $H/grad.jl $1 $2 > $L/grad-$0-$1-$2.log 2>&1; r=$?; grep -h "^RESULT" $L/grad-$0-$1-$2.log | sed "s/^RESULT/$0/" || true; grep -q "^RESULT" $L/grad-$0-$1-$2.log || echo "$0 $1 $2 NORESULT exit=$r $(grep -m1 -E "ERROR|signal|LLVM|Assertion" $L/grad-$0-$1-$2.log | cut -c1-200)"'

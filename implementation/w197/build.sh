#!/bin/bash
# w197 (W-197, E-635), from ../m305/build.sh (E-633), itself from ../m305-review/build.sh (E-629): the programs of prog/ as trimmed builds (--trim=safe, the tree's juliac-buildscript.jl, as
# ../w194/progs.sh and ../w166/build_c.sh) with TraitWorld's project, the member checks' trace
# (JULIA_MEMBER_CHECKS_REPORT=2) and the build's report (JULIA_CLOSED_BUILD_REPORT=1): the verifier's errors, the
# trace's decisions in the build's process, and, where built, the binary against the program run in a session.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:40:00 -- bash <this> <label> <julia tree> <library tree> [prog ...]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; shift 3; J=$T/julia
D0=$R/wt/w197-depot-build-$label; mkdir -p $D0
export JULIA_DEPOT_PATH=$D0:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/build-$label.log
echo "# builds $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e "print(Base.GIT_VERSION_INFO.commit_short)" 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
nice -n 10 $J -t 1 -J $T/usr/lib/julia/sys.so --startup-file=no --project=$LIB -e 'Base.Precompilation.precompilepkgs(["TraitWorld"])' > $H/logs/build-$label-images.log 2>&1
for p in ${@:-faultmember}; do
  D=$(mktemp -d); o=$D/$p-o.a; s=$(date +%s)
  JULIA_MEMBER_CHECKS_REPORT=2 JULIA_CLOSED_BUILD_REPORT=1 nice -n 10 timeout -s KILL ${BLIMIT:-600} $J -t 1 -J $T/usr/lib/julia/sys.so \
    --startup-file=no --history-file=no --project=$LIB --output-o $o --output-incremental=no --strip-ir --strip-metadata \
    --experimental --trim=safe $T/test/trimming/juliac-buildscript.jl $H/prog/$p.jl --output-exe true > $D/build.log 2>&1; rc=$?
  cp $D/build.log $H/logs/build-$label-$p.build.log
  echo "$p: build exit $rc ($(( $(date +%s) - s )) s); verifier errors $(grep -cE '^(Verifier error|Error) #' $D/build.log); member notes $(grep -c '^member note' $D/build.log), left $(grep -c '^member note.*| left$' $D/build.log); $(grep -E '^member checks:' $D/build.log | tail -1)" >> $L
  grep -E "^(Verifier error|Error) #|^closed build:" $D/build.log | cut -c1-220 | sed 's/^/    /' >> $L
  if [ $rc = 0 ] && [ -f $o ]; then
    flags=$($J --startup-file=no $T/usr/share/julia/julia-config.jl --ldflags --ldlibs)
    cc -o $D/$p -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$T/usr/lib -L$T/usr/lib/julia \
      -Wl,-rpath,$T/usr/lib -Wl,-rpath,$T/usr/lib/julia $flags -ljulia-internal >> $L 2>&1
    b=$(timeout 60 $D/$p a b c 2>&1); brc=$?
    ses=$(timeout 120 $J --startup-file=no --project=$LIB -e "include(\"$H/prog/$p.jl\"); exit(main([\"a\", \"b\", \"c\"]))" 2>&1); src=$?
    echo "    binary exit $brc \"$(echo $b | cut -c1-200)\"; session exit $src \"$(echo $ses | cut -c1-200)\"; $([ "$b" = "$ses" ] && echo equal || echo DIFFERENT)" >> $L
  fi
  rm -rf $D
done
cat $L

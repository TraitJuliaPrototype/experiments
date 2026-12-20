#!/bin/bash
# w316-review (E-680): ../w316/builds.sh with the review's programs (prog/), its own depot, and the argument sets of prog/positions.jl.
# builds (--trim=safe, the tree's juliac-buildscript.jl), the library's image written first into a depot of the stage's own,
# so that the build's process loads the library from its image: each build's verifier errors, the member checks' summary,
# the named lines, and where a binary is made, its output against the program run in a session. ../w197-review/ways.sh, its
# programs from prog/ or ../w197-review/prog/.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:50:00 -- bash <this> <label> <julia tree> <library tree> [prog ...]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; shift 3; J=$T/julia
D0=$R/wt/w316r-depot/builds-$label; mkdir -p $D0
export JULIA_DEPOT_PATH=$D0:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/builds-$label.log; mkdir -p $H/logs/builds
echo "# builds $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e "print(Base.GIT_VERSION_INFO.commit_short)" 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
nice -n 10 $J -t 1 -J $T/usr/lib/julia/sys.so --startup-file=no --project=$LIB -e 'Base.Precompilation.precompilepkgs(["TraitWorld"])' > $H/logs/builds/$label-images.log 2>&1
echo "images: exit $?" >> $L
for p in ${@:-box goodbox split splitgood direct splitmethod forwarder unused callable qnew}; do
  P=$H/prog/$p.jl
  D=$(mktemp -d); o=$D/$p-o.a; s=$(date +%s)
  JULIA_MEMBER_CHECKS_REPORT=2 JULIA_CLOSED_BUILD_REPORT=1 nice -n 10 timeout -s KILL ${BLIMIT:-600} $J -t 1 -J $T/usr/lib/julia/sys.so \
    --startup-file=no --history-file=no --project=$LIB --output-o $o --output-incremental=no --strip-ir --strip-metadata \
    --experimental --trim=safe $T/test/trimming/juliac-buildscript.jl $P --output-exe true > $D/build.log 2>&1; rc=$?
  cp $D/build.log $H/logs/builds/$label-$p.build.log
  echo "$p: build exit $rc ($(( $(date +%s) - s )) s); verifier errors $(grep -cE '^(Verifier error|Error) #' $D/build.log); warnings $(grep -cE '^Warning #' $D/build.log); $(grep -E '^member checks:' $D/build.log | tail -1)" >> $L
  grep -E "^member note: .*(FW|GW)" $D/build.log | cut -c1-200 | sed 's/^/    /' >> $L
  grep -E "^(Verifier error|Error|Warning) #|^closed build:|^Trim verify" $D/build.log | cut -c1-300 | sed 's/^/    /' >> $L
  if [ $rc = 0 ] && [ -f $o ]; then
    flags=$($J --startup-file=no $T/usr/share/julia/julia-config.jl --ldflags --ldlibs)
    cc -o $D/$p -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$T/usr/lib -L$T/usr/lib/julia \
      -Wl,-rpath,$T/usr/lib -Wl,-rpath,$T/usr/lib/julia $flags -ljulia-internal >> $L 2>&1
    echo "    binary bytes $(stat -c %s $D/$p)" >> $L
    for args in ${ARGSETS:-"uarg" "tfield" "vecw" "varg"}; do
      b=$(timeout 60 $D/$p $args 2>&1); brc=$?
      ses=$(timeout 300 $J --startup-file=no --project=$LIB -e "include(\"$P\"); exit(main(String.(split(\"$args\"))))" 2>&1); src=$?
      echo "    args '$args': binary exit $brc \"$(echo $b | cut -c1-240)\"; session exit $src \"$(echo $ses | cut -c1-240)\"; $([ "$b" = "$ses" ] && echo equal || echo DIFFERENT)" >> $L
    done
  else
    ses=$(timeout 300 $J --startup-file=no --project=$LIB -e "include(\"$P\"); exit(main([\"a\", \"b\", \"c\"]))" 2>&1); src=$?
    echo "    no binary; session (a b c) exit $src \"$(echo $ses | cut -c1-240)\"" >> $L
  fi
  rm -rf $D
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L

#!/bin/bash
# w336 (E-687): prog/positions_build.jl as trimmed builds, one per way (W336_WAY), the library's image written first into a
# depot of the stage's own, so that the build's process loads the library from its image: each build's verifier errors,
# the member checks' summary, the lines naming the member, and where a binary is made, its output against the program run
# in a session. ../w316-review/builds.sh, one program built once per way.
#     tools-local/onnode.sh -c 4 -m 16G -t 1:30:00 -- bash <this> <label> <julia tree> <library tree> [way ...]
# logs/builds-<label>.log (grep `<way>: build exit`), each build's log in logs/builds/<label>-<way>.build.log
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; shift 3; J=$T/julia; P=$H/prog/positions_build.jl
D0=$R/wt/w336-depot/builds-$label; mkdir -p $D0
export JULIA_DEPOT_PATH=$D0:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/builds-$label.log; mkdir -p $H/logs/builds
echo "# builds $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e "print(Base.GIT_VERSION_INFO.commit_short)" 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
nice -n 10 $J -t 1 -J $T/usr/lib/julia/sys.so --startup-file=no --project=$LIB -e 'Base.Precompilation.precompilepkgs(["TraitWorld"])' > $H/logs/builds/$label-images.log 2>&1
echo "images: exit $?" >> $L
for w in ${@:-uarg ufield tfield vecw nested vafw vagw nspw good}; do
  export W336_WAY=$w
  D=$(mktemp -d -p $R/wt/w336-depot); o=$D/$w-o.a; s=$(date +%s)
  JULIA_MEMBER_CHECKS_REPORT=2 JULIA_CLOSED_BUILD_REPORT=1 nice -n 10 timeout -s KILL ${BLIMIT:-600} $J -t 1 -J $T/usr/lib/julia/sys.so \
    --startup-file=no --history-file=no --project=$LIB --output-o $o --output-incremental=no --strip-ir --strip-metadata \
    --experimental --trim=safe $T/test/trimming/juliac-buildscript.jl $P --output-exe true > $D/build.log 2>&1; rc=$?
  cp $D/build.log $H/logs/builds/$label-$w.build.log
  echo "$w: build exit $rc ($(( $(date +%s) - s )) s); verifier errors $(grep -cE '^(Verifier error|Error) #' $D/build.log); $(grep -E '^member checks:' $D/build.log | tail -1)" >> $L
  grep -E "^(Verifier error|Error) #|failed its check" $D/build.log | cut -c1-300 | sed 's/^/    /' | head -8 >> $L
  ses=$(timeout 300 $J --startup-file=no --project=$LIB -e "include(\"$P\"); exit(main([\"a\", \"b\", \"c\"]))" 2>&1 | head -1); src=$?
  if [ $rc = 0 ] && [ -f $o ]; then
    flags=$($J --startup-file=no $T/usr/share/julia/julia-config.jl --ldflags --ldlibs)
    cc -o $D/$w -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$T/usr/lib -L$T/usr/lib/julia \
      -Wl,-rpath,$T/usr/lib -Wl,-rpath,$T/usr/lib/julia $flags -ljulia-internal >> $L 2>&1
    b=$(timeout 60 $D/$w a b c 2>&1 | head -1); brc=$?
    echo "    binary (a b c): \"$(echo $b | cut -c1-200)\"; session: \"$(echo $ses | cut -c1-200)\"; $([ "$b" = "$ses" ] && echo equal || echo DIFFERENT)" >> $L
  else
    echo "    no binary; session (a b c): \"$(echo $ses | cut -c1-200)\"" >> $L
  fi
  rm -rf $D
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L

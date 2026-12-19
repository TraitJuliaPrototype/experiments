#!/bin/bash
# w197-review: where a demonstrator's trimmed build changes between julia `next` and the fix (W-197): the build's phases
# timed (tdriver.jl), the build's report of members and rounds (JULIA_CLOSED_BUILD_REPORT=1), the member checks, the
# binary's sections and symbols. Variants of the fix switch one part of the library's work in the build's process off
# (tdriver.jl). The same node runs every build of one call, one after another. The binaries are kept outside the
# repository (wt/w197-review-bin/) for the comparison of their symbols (symbols.sh).
#     tools-local/onnode.sh -c 4 -m 16G -t 1:30:00 -- bash <this> <app> <label>:<julia tree>:<env dir>:<variant> ...
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
app=$1; shift
A=$R/experiments/implementation/w135/apps; BIN=$R/wt/w197-review-bin; mkdir -p $BIN $H/logs/locate
case $app in
  table)  P="TraitWorld TraitCSV TraitTables" ;;
  plot)   P="TraitWorld TraitMakie" ;;
  report) P="TraitWorld TraitCSV TraitTables TraitMakie" ;;
  ode)    P="TraitWorld TraitDifferentialEquations" ;;
esac
L=$H/logs/locate-$app.log
D=$(mktemp -d); awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > "$D/t.csv"
CSV=$R/experiments/interfaces/App/data/sample.csv
echo "# locate $app $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $*" >> $L
for spec in "$@"; do
  IFS=: read label T E variant <<< "$spec"
  J=$R/$T/julia; LIB=$R/$T/usr/lib; proj=$R/$E
  DP=$R/wt/w197-review-depot/locate-$label; mkdir -p $DP
  export JULIA_DEPOT_PATH=$DP:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_NUM_PRECOMPILE_TASKS=4
  tw=$(cd $proj && $J --startup-file=no --project=. -e 'print(pkgdir(Base.require(Base.identify_package("TraitWorld"))))' 2>/dev/null)
  echo "## $label ($T built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null); library ${tw#$R/} $(git -C $tw log -1 --format=%h 2>/dev/null); variant $variant)" >> $L
  t0=$(date +%s)
  nice -n 10 $J -t 1 -J $LIB/julia/sys.so --startup-file=no --history-file=no --project=$proj \
    -e 'Base.Precompilation.precompilepkgs(String.(ARGS))' $P > $H/logs/locate/$app-$label-images.log 2>&1
  echo "images: exit $? after $(( $(date +%s) - t0 )) s" >> $L
  name=$app-$label-$variant; BL=$H/logs/locate/$name.build.log; o=$D/$name-o.a
  s=$(date +%s.%N)
  W197R_VARIANT=$variant W197R_PKGS="$P" JULIA_MEMBER_CHECKS_REPORT=2 JULIA_CLOSED_BUILD_REPORT=1 nice -n 10 timeout -s KILL 900 \
    $J -t 1 -J $LIB/julia/sys.so --startup-file=no --history-file=no --project=$proj --output-o $o --output-incremental=no \
    --strip-ir --strip-metadata --experimental --trim=safe $H/tdriver.jl $A/$app.jl --output-exe true > $BL 2>&1; rc=$?
  e=$(date +%s.%N)
  end=$(grep -oE 'to its end [0-9.]+ s' $BL | grep -oE '[0-9.]+')
  echo "build: exit $rc after $(awk -v a=$s -v b=$e 'BEGIN{printf "%.1f", b-a}') s; script end at ${end:-?} s; output phase $(awk -v a=$s -v b=$e -v c=${end:-0} 'BEGIN{printf "%.1f", b-a-c}') s; verifier errors $(grep -c '^Error #' $BL)" >> $L
  grep -E '^phase:|^member checks:|^closed build:|^Trim verify' $BL | cut -c1-260 | sed 's/^/    /' >> $L
  if [ $rc = 0 ]; then
    cc -o $BIN/$name -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$LIB -L$LIB/julia -Wl,-rpath,$LIB -Wl,-rpath,$LIB/julia \
      $($J --startup-file=no $R/$T/usr/share/julia/julia-config.jl --ldflags --ldlibs) -ljulia-internal >> $L 2>&1
    case $app in table) a="$D/t.csv" ;; report) a="$CSV $D/b.png" ;; plot) a="$D/b.png" ;; *) a="" ;; esac
    b=$(cd $D && timeout 120 $BIN/$name $a 2>&1 | md5sum | cut -c1-12)
    echo "    binary $(stat -c %s $BIN/$name) bytes; output md5 $b; $(size -A $BIN/$name | awk '$1 ~ /^\.(text|data|rodata|data\.rel\.ro|bss)$/ {printf "%s %s ", $1, $2}')" >> $L
  fi
  rm -f $o
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
rm -rf $D
cat $L

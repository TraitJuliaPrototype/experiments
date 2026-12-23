#!/bin/bash
# The four trimmed builds (W-195a; as experiments/implementation/w194/mbuilds.sh, W-158's m-builds.sh): the
# demonstrators' programs (implementation/w135/apps: table report plot ode) trimmed by the workspace's
# implementation/w166/build_c.sh with the demo environment (implementation/w156/env_demo), each binary run and its
# output (and PNG) compared with a session's.
#     bash mbuilds.sh <julia tree> <out dir> <depot> [app ...]
# One line per app in <out dir>/mbuilds.txt: `<app> | errors <n> | ... | binary exit <n> | output equal: yes|no | PNG: equal|differ|-`
set -u; ulimit -c 0
R=$TW_ROOT; T=$1; OUT=$2; DM=$3; shift 3; APPS=${@:-table report plot ode}
export JULIA_DEPOT_PATH=$DM:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_NUM_THREADS=1
mkdir -p $DM $OUT/mbuilds
LOG=$OUT/mbuilds.txt; P=$R/experiments/implementation/w156/env_demo; W=$R/experiments/implementation/w166; O=$(mktemp -d)
D=$(mktemp -d); awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > "$D/t.csv"
CSV=$R/experiments/interfaces/App/data/sample.csv
rev() { git -C $1 log -1 --format=%h; }
echo "# mbuilds $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg) | $T $(rev $T) TraitWorld $(rev $R/TraitWorld) TraitDifferentialEquations $(rev $R/TraitDifferentialEquations) TraitMakie $(rev $R/TraitMakie) TraitTables $(rev $R/TraitTables)" >> "$LOG"
# Standard output is compared with standard output. Each side's standard error is kept beside it (<app>.session.err,
# <app>.bin.err) and not compared: a session writes there what is no output of the app, as a precompile notice or a
# library's warning (fontconfig's, on a node with no writable cache).
for app in $APPS; do
  sargs=; bargs=
  case $app in
    table)  sargs="$D/t.csv"; bargs="$D/t.csv" ;;
    report) sargs="$CSV $D/s.png"; bargs="$CSV $D/b.png" ;;
    plot)   sargs="$D/s.png"; bargs="$D/b.png" ;;
  esac
  rm -f $D/s.png $D/b.png
  ses=$(cd $D && nice -n 10 $T/julia -t 1 --startup-file=no --project=$P -e 'include(ARGS[1]); exit(main(ARGS[2:end]))' $R/experiments/implementation/w135/apps/$app.jl $sargs 2>$OUT/mbuilds/$app.session.err | sed "s|$D/s.png|OUT.png|")
  JULIA_TREE=${T#$R/} DEPOT=$DM NAME=o-$app LOGDIR=$OUT/mbuilds OUTDIR=$O bash $W/build_c.sh $app $P > /dev/null 2>&1
  BL=$OUT/mbuilds/w166c-o-$app.build.log; errs=$(grep -c '^Error #' $BL 2>/dev/null); bin=-; same=-; png=-; size=-
  if [ -x $O/w166c-o-$app ]; then
    size=$(stat -c %s $O/w166c-o-$app)
    b=$(cd $D && timeout 120 $O/w166c-o-$app $bargs 2>$OUT/mbuilds/$app.bin.err | sed "s|$D/b.png|OUT.png|"); bin=$?
    [ "$b" = "$ses" ] && same=yes || same=no
    [ -f $D/s.png ] && [ -f $D/b.png ] && { cmp -s $D/s.png $D/b.png && png=equal || png=differ; }
    echo "$b" > $OUT/mbuilds/$app.bin.out; echo "$ses" > $OUT/mbuilds/$app.session.out
  fi
  echo "$app | errors ${errs:-?} | $(grep -E '^(object|link):' $BL 2>/dev/null | tr '\n' ' ')| $size bytes | binary exit $bin | output equal: $same | PNG: $png" >> "$LOG"
  [ "$bin" != - ] && [ "$bin" != 0 ] && head -5 $OUT/mbuilds/$app.bin.err | cut -c1-240 | sed 's/^/    /' >> "$LOG"
  rm -f $O/w166c-o-$app
done
rm -rf "$D" "$O"

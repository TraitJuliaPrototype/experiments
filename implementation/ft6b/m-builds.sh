#!/bin/bash
# FT-6b (W-192): the four demonstrators' programs trimmed on the FT-6b trees (julia wt/ft3-julia, ft6b/env_demo: W-134's demo
# environment with the library wt/ft3-tw), each binary run and its output (and PNG) compared with a session's; a copy
# of ../w158/m-builds.sh. bash m-builds.sh <label> [app ...]; logs: logs/m-builds-<label>.log, logs/w166c-m-<label>-<app>.*
set -u; ulimit -c 0
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0 JULIA_DEPOT_PATH=$R/wt/ft3-depot:$R/.julia-depot:
L=$1; shift; APPS=${@:-table report plot ode}; T=wt/ft3-julia
LOG=$H/logs/m-builds-$L.log; P=$H/env_demo; W=$R/experiments/implementation/w166; O=$(mktemp -d)
D=$(mktemp -d); awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > "$D/t.csv"
CSV=$R/experiments/interfaces/App/data/sample.csv
rev() { git -C $R/$1 log -1 --format=%h; }
echo "# FT-6b m-builds $L $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg) | $T $(rev $T) TraitWorld $(rev wt/ft3-tw) TraitDifferentialEquations $(rev TraitDifferentialEquations)$(git -C $R/TraitDifferentialEquations diff --quiet || echo +dirty) TraitMakie $(rev TraitMakie) TraitTables $(rev TraitTables)" | tee -a "$LOG"
for app in $APPS; do
  sargs=; bargs=
  case $app in
    table)  sargs="$D/t.csv"; bargs="$D/t.csv" ;;
    report) sargs="$CSV $D/s.png"; bargs="$CSV $D/b.png" ;;
    plot)   sargs="$D/s.png"; bargs="$D/b.png" ;;
  esac
  rm -f $D/s.png $D/b.png
  ses=$(cd $D && nice -n 10 $R/$T/julia -t 1 --startup-file=no --project=$P -e 'include(ARGS[1]); exit(main(ARGS[2:end]))' $R/experiments/implementation/w135/apps/$app.jl $sargs 2>&1 | sed "s|$D/s.png|OUT.png|")
  JULIA_TREE=$T DEPOT=$R/wt/ft3-depot NAME=m-$L-$app LOGDIR=$H/logs OUTDIR=$O bash $W/build_c.sh $app $P > /dev/null 2>&1
  BL=$H/logs/w166c-m-$L-$app.build.log; errs=$(grep -c '^Error #' $BL); bin=-; same=-; png=-; size=-
  if [ -x $O/w166c-m-$L-$app ]; then
    size=$(stat -c %s $O/w166c-m-$L-$app)
    b=$(cd $D && timeout 120 $O/w166c-m-$L-$app $bargs 2>$D/err | sed "s|$D/b.png|OUT.png|"); bin=$?
    [ "$b" = "$ses" ] && same=yes || same=no
    [ -f $D/s.png ] && [ -f $D/b.png ] && { cmp -s $D/s.png $D/b.png && png=equal || png=differ; }
    echo "$b" > $H/logs/m-$L-$app.bin.out; echo "$ses" > $H/logs/m-$L-$app.session.out
  fi
  echo "$app | errors $errs | $(grep -E '^(object|link):' $BL | tr '\n' ' ')| $size bytes | binary exit $bin | output equal: $same | PNG: $png" | tee -a "$LOG"
  [ "$bin" != - ] && [ "$bin" != 0 ] && head -5 $D/err | cut -c1-240 | sed 's/^/    /' | tee -a "$LOG"
  [ "$same" = no ] && { echo "$b" | head -4 | sed 's/^/    binary:  /'; echo "$ses" | head -4 | sed 's/^/    session: /'; } | tee -a "$LOG"
  rm -f $O/w166c-m-$L-$app
done
echo "# load after $(cut -d' ' -f1-3 /proc/loadavg)" | tee -a "$LOG"
rm -rf "$D" "$O"

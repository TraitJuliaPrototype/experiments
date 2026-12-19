#!/bin/bash
# w198 (W-198, E-641), from ../w197/mbuilds.sh (E-636): the four trimmed builds on a julia tree (JT, default wt/w197-julia)
# with env_demo here (../w156/env_demo with the library at wt/w198-tw; the demonstrators at their heads, read only) and a
# depot of its own (DEPOTM); each build's process with the member checks' report (JULIA_MEMBER_CHECKS_REPORT=1, the build
# only: its line `member checks:` in the build log and the summary; MCR=2 also traces each member noted). ENVDIR overrides
# the environment. Logs here.
# W-158 (E-510), the main session's check after a merge: bash m-builds.sh <label> [app ...] -- the four demonstrators'
# programs (../w135/apps: table report plot ode) trimmed by ../w166/build_c.sh on julia-next with the project
# ../w156/env_demo (the library at TraitWorld/, the port at TraitDifferentialEquations/), each binary run and its
# output (and PNG) compared with a session's. Logs: logs/m-builds-<label>.log, build logs logs/w166c-m-<label>-<app>.*.
# One job at a time, niced; no core file. (As f-builds.sh, which builds with the library of a worktree.)
# W-194: with the queue's report of named instances (JULIA_NAMED_INSTANCES_REPORT=1) where the tree has it: the build log
# and the images' log hold its lines.
set -u; ulimit -c 0
export JULIA_NAMED_INSTANCES_REPORT=1
S=$(cd "$(dirname "$0")" && pwd); H=${TW_ROOT:?source the workspace env.sh}/experiments/implementation/w158; source "$H/env.sh"; R=$TW_ROOT
DM=${DEPOTM:-wt/w198-depot-mbuilds}; mkdir -p $R/$DM; export JULIA_DEPOT_PATH=$R/$DM:$R/.julia-depot:
L=$1; shift; APPS=${@:-table report plot ode}; T=${JT:-wt/w197-julia}
LOG=$S/logs/m-builds-$L.log; P=${ENVDIR:-$S/env_demo}; W=$R/experiments/implementation/w166; O=$(mktemp -d)
D=$(mktemp -d); awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > "$D/t.csv"
CSV=$R/experiments/interfaces/App/data/sample.csv
rev() { git -C $R/$1 log -1 --format=%h; }
echo "# W-158 m-builds $L $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg) | $T (built $($R/$T/julia --startup-file=no -e "print(Base.GIT_VERSION_INFO.commit_short)" 2>/dev/null)) library $(git -C $(cd $P && julia_tw=$(grep -A3 "deps.TraitWorld" Manifest.toml | sed -n "s/^path = \"\(.*\)\"/\1/p"); cd $julia_tw && pwd) log -1 --format=%h) TraitDifferentialEquations $(rev TraitDifferentialEquations)$(git -C $R/TraitDifferentialEquations diff --quiet || echo +dirty) TraitMakie $(rev TraitMakie) TraitTables $(rev TraitTables)" | tee -a "$LOG"
for app in $APPS; do
  sargs=; bargs=
  case $app in
    table)  sargs="$D/t.csv"; bargs="$D/t.csv" ;;
    report) sargs="$CSV $D/s.png"; bargs="$CSV $D/b.png" ;;
    plot)   sargs="$D/s.png"; bargs="$D/b.png" ;;
  esac
  rm -f $D/s.png $D/b.png
  ses=$(cd $D && nice -n 10 $R/$T/julia -t 1 --startup-file=no --project=$P -e 'include(ARGS[1]); exit(main(ARGS[2:end]))' $R/experiments/implementation/w135/apps/$app.jl $sargs 2>&1 | sed "s|$D/s.png|OUT.png|")
  JULIA_MEMBER_CHECKS_REPORT=${MCR:-1} JULIA_TREE=$T DEPOT=$R/$DM TW=TraitWorld NAME=m-$L-$app LOGDIR=$S/logs/build OUTDIR=$O bash $W/build_c.sh $app $P > /dev/null 2>&1
  BL=$S/logs/build/w166c-m-$L-$app.build.log; errs=$(grep -c '^Error #' $BL); bin=-; same=-; png=-; size=-
  if [ -x $O/w166c-m-$L-$app ]; then
    size=$(stat -c %s $O/w166c-m-$L-$app)
    b=$(cd $D && timeout 120 $O/w166c-m-$L-$app $bargs 2>$D/err | sed "s|$D/b.png|OUT.png|"); bin=$?
    [ "$b" = "$ses" ] && same=yes || same=no
    [ -f $D/s.png ] && [ -f $D/b.png ] && { cmp -s $D/s.png $D/b.png && png=equal || png=differ; }
    echo "$b" > $S/logs/build/m-$L-$app.bin.out; echo "$ses" > $S/logs/build/m-$L-$app.session.out
  fi
  echo "$app | errors $errs | $(grep -E '^(object|link):' $BL | tr '\n' ' ')| $size bytes | binary exit $bin | output equal: $same | PNG: $png" | tee -a "$LOG"
  echo "    $(grep -E '^member checks:' $BL | tail -1)" | tee -a "$LOG"
  [ "$bin" != - ] && [ "$bin" != 0 ] && head -5 $D/err | cut -c1-240 | sed 's/^/    /' | tee -a "$LOG"
  [ "$same" = no ] && { echo "$b" | head -4 | sed 's/^/    binary:  /'; echo "$ses" | head -4 | sed 's/^/    session: /'; } | tee -a "$LOG"
  rm -f $O/w166c-m-$L-$app
done
echo "# load after $(cut -d' ' -f1-3 /proc/loadavg)" | tee -a "$LOG"
rm -rf "$D" "$O"

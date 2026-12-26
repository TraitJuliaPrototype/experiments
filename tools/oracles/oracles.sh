#!/bin/bash
# The oracles (W-195a; the playbook §7, "Stages, reviews and merges"): the full matrix on a julia tree, run with no
# agent, one summary with a verdict line per oracle. See README.md.
#     experiments/tools/oracles/oracles.sh <julia tree> <label> [--quick] [oracle ...]
# Outside a Slurm job it submits itself to a compute node (tools-local/onnode.sh: partition priority, QoS standby;
# CORES, MEM, TIME) and waits. The oracles: corpus gates lib suites mbuilds base scan record sagc (--quick: corpus gates
# record sagc). Each writes <out>/<oracle>.fails (one line per failing item), <oracle>.counts and its logs under <out>/;
# verdict.py matches the fails against known.txt and writes <out>/summary.md.
# Restartable: an oracle with <out>/<oracle>.done that records the heads now current (julia, TraitWorld, experiments, with
# +dirty) is not run again (FORCE=1 runs it again; another head runs it again); a preempted job is run again with the
# same arguments.
# Environment: ENGINE (off, default, or on: the bounds engine), OUT (default <experiments>/implementation/oracle-runs/<label>), LIB (the library tree, default the
# workspace's TraitWorld), VANILLA (default julia-vanilla), DEPOT (default wt/oracles-depot-<tree's basename>), PAR
# (parallel gates: default 8 in a job of 16 cores or more, else 4), SAGC_BASE, SAGC_TOOL and the limits below.
set -u
H=$(cd "$(dirname "$0")" && pwd); EXP=$(cd "$H/../.." && pwd)
R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
[ $# -ge 2 ] || { sed -n 2,14p "$0"; exit 2; }
# (a stage's oracles are called through its root: by the path of its own tree, R would be the workspace, with the merged library)
[ "$(realpath "$EXP")" = "$(realpath "$R/experiments")" ] || {
  echo "oracles.sh: called from $EXP, but the root found is $R, whose experiments are $(realpath "$R/experiments"): its library and ports are not this stage's. Call it through the stage's root (cd wt/<stage>-root; bash experiments/tools/oracles/oracles.sh ...)"; exit 2; }
if [ -z "${SLURM_JOB_ID:-}" ] && [ "${ORACLES_LOCAL:-0}" != 1 ]; then
  exec "$R/tools-local/onnode.sh" -c "${CORES:-16}" -m "${MEM:-$(( ${CORES:-16} * 54 / 10 ))G}" -t "${TIME:-6:00:00}" -- bash "$H/oracles.sh" "$@"
fi
cd "$R"; source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TW_ROOT=$R
T=$(cd "$R" && cd "$1" && pwd) || exit 2; label=$2; shift 2
quick=0; only=()
for a in "$@"; do [ "$a" = --quick ] && quick=1 || only+=("$a"); done
if [ ${#only[@]} = 0 ]; then
  [ $quick = 1 ] && only=(corpus gates record sagc) || only=(corpus gates lib suites mbuilds base scan record sagc)
fi
OUT=${OUT:-$EXP/implementation/oracle-runs/$label}; mkdir -p "$OUT"
LIB=$(cd "$R" && cd "${LIB:-TraitWorld}" && pwd)
V=$(cd "$R" && cd "${VANILLA:-julia-vanilla}" && pwd)
DEP=${DEPOT:-wt/oracles-depot-$(basename "$T")}; case $DEP in /*) ;; *) DEP=$R/$DEP ;; esac; mkdir -p "$DEP" # (a path from the root stands as it is: /p/tmp)
export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot:
J=$T/julia; LIM=$H/lim.sh
[ "${ENGINE:-off}" = on ] && export JULIA_LOAD_PATH="@:$EXP/implementation/ne8b/prefs-on:@stdlib"      # (the bounds engine: the library's preference)
NC=${SLURM_CPUS_PER_TASK:-$(nproc)}; [ "$NC" -ge 16 ] && PAR=${PAR:-8} || PAR=${PAR:-4}
U=$EXP/implementation; source "$H/envs.sh"
rev() { git -C "$1" log -1 --format=%h 2>/dev/null; }
dirty() { git -C "$1" diff --quiet HEAD 2>/dev/null || echo +dirty; }
# the experiments tree is dirty by what it holds besides this run's own output (OUT, where it is inside the tree)
edirty() { local x=""; case $OUT in $EXP/*) x=":(exclude)${OUT#$EXP/}" ;; esac
           git -C "$EXP" diff --quiet HEAD -- . ${x:+"$x"} 2>/dev/null || echo +dirty; }
HEADS="julia $(rev $T)$(dirty $T) (${T#$R/}) TraitWorld $(rev $LIB)$(dirty $LIB) experiments $(rev $EXP)$(edirty) vanilla $(rev $V)"
# the heads an oracle's verdict rests on: its .done records them; another head runs the oracle again
DH="julia $(rev $T)$(dirty $T) TraitWorld $(rev $LIB)$(dirty $LIB) experiments $(rev $EXP)$(edirty)"
echo "# oracles $label $(date -Is) $(hostname) job ${SLURM_JOB_ID:-local} load $(cut -d' ' -f1-3 /proc/loadavg) | $HEADS | ${only[*]}" >> "$OUT/run.log"
echo "$HEADS" > "$OUT/heads.txt"
note() { echo "$(date +%T) $*" >> "$OUT/run.log"; }
done_() { [ "${FORCE:-0}" != 1 ] && [ -f "$OUT/$1.done" ] && [ "$(sed 's/^[^|]*| //' "$OUT/$1.done")" = "$DH" ]; }
finish_() { echo "$(date -Is) $2 s | $DH" > "$OUT/$1.done"; note "$1 done ($2 s)"; }
# lim <seconds> <GB> <log> -- command: the command under its limits, its output to the log; the limit's line ends the log
lim() { local s=$1 g=$2 log=$3; shift 3; [ "$1" = -- ] && shift; bash "$LIM" "$s" "$g" -- "$@" > "$log" 2>&1; }

# --- the must-refuse corpus ----------------------------------------------------------------------------------------
# (a process per row: a row's verdict rests on no other's packages; the engine's in a session of all the rows takes an hour)
corpus_row() { lim ${TL_ROW:-900} ${ML_ROW:-16} $OUT/corpus/$(basename $1 .jl).log -- env CORPUS_QUIET=1 nice -n 10 $J --startup-file=no --project=$LIB $U/ne6/corpus.jl -v $1; }
export -f corpus_row lim
o_corpus() {
  local log=$OUT/corpus.log t0=$(date +%s) D=$U/must-refuse/rows f; rm -rf $OUT/corpus; mkdir -p $OUT/corpus
  $J --startup-file=no --project=$LIB -e 'using TraitWorld' > $OUT/corpus/library 2>&1
  export CORPUS_DIR=$D; ls $D/*.jl | xargs -P ${PARC:-$NC} -I{} bash -c 'corpus_row {}'
  for f in $D/*.jl; do cat $OUT/corpus/$(basename $f .jl).log; done > $log
  # (a row's line: its id, any capitals, digits and letters, `C-ok` and `RV2B` among them, and its `must`; ne6: the
  # pattern `^[A-Z]+[0-9]+[a-z]* ` read no id with a capital after its digits, E5B2's, E6A1's, RV2B's)
  { grep -E '^[A-Z][A-Za-z0-9-]* .* must (refuse|report|pass) ' $log | awk '{id=$1} / XFAIL \(/ {match($0, / XFAIL \([^)]*\)/); print id, substr($0, RSTART+1, RLENGTH-1); next} / FAIL / {print id, "FAIL"}'
    for f in $D/*.jl; do f=$(basename $f .jl); grep -qE ' must (refuse|report|pass) ' $OUT/corpus/$f.log || echo "$f no verdict: $(tail -n 2 $OUT/corpus/$f.log | tr '\n' ' ' | cut -c1-200)"; done; } > $OUT/corpus.fails
  echo "rows: $(grep -E ' must (refuse|report|pass)( .*)? PASS ' $log | wc -l) of $(ls $D/*.jl | wc -l) pass; $(grep -c XFAIL $OUT/corpus.fails) expected failures of a deviation row" > $OUT/corpus.counts
  finish_ corpus $(( $(date +%s) - t0 ))
}

# --- the gates in force and the stage gates (as implementation/gates/run_all.sh, each under its limits) --------------
gate_one() {   # <name> <script> <project> [verdict]
  local name=$1 g=$2 proj=$3 v=${4:-} log=$OUT/gates/$1.log p rc
  case $proj in stub) p="--project=$TW_ROOT/experiments/implementation" ;; stubhere) p="--project=$U" ;; TraitWorld) p="--project=$LIB" ;; none) p="" ;; esac
  local s=$(date +%s)
  lim ${TL_GATE:-1800} ${ML_GATE:-24} $log -- nice -n 10 $J --startup-file=no $p $g < /dev/null; rc=$?
  if [ $rc = 0 ] && [ "$v" = verdict ] && ! grep -v '^LIMIT:' $log | tail -1 | grep -q ': OK'; then rc=verdict; fi
  local why=""; [ $rc = 124 ] || [ $rc = 125 ] && why=" ($(grep '^LIMIT: killed' $log | tail -1 | sed 's/^LIMIT: //'))"
  [ $rc = 0 ] && echo "PASS $name $(( $(date +%s) - s ))" || echo "FAIL $name (exit $rc)$why $(( $(date +%s) - s ))"
}
export -f gate_one; export OUT U LIB J LIM
o_gates() {
  local t0=$(date +%s); mkdir -p $OUT/gates
  # every gate in force and every stage gate runs from the tree under review ($U), and the stub library is its own
  # (the gates that find the workspace take it from TW_ROOT; n72, n74, n79)
  { for g in $U/gates/*.jl; do
      [ "$(basename $g)" = util.jl ] && continue
      grep -q '^# project: TraitWorld' $g && p=TraitWorld || p=stubhere
      echo "$(basename $g) $g $p"
    done
    while read -r path proj flags; do
      case $path in ''|'#'*) continue ;; esac
      if [[ " $flags " == *" long "* ]] && [ "${ALL:-0}" != 1 ]; then echo "SKIP $path" >&2; continue; fi
      v=; [[ " $flags " == *" verdict "* ]] && v=verdict
      echo "stage:$(echo $path | tr / :) $U/$path $proj${v:+ $v}"   # (no trailing blank: xargs -L joins such a line with the next)
    done < $U/gates/stage_gates.txt; } 2> $OUT/gates.skipped > $OUT/gates.list
  xargs -P $PAR -L 1 bash -c 'gate_one "$@"' _ < $OUT/gates.list > $OUT/gates.txt
  sort -k2 -o $OUT/gates.txt $OUT/gates.txt
  grep '^FAIL' $OUT/gates.txt | sed 's/ [0-9]*$//' > $OUT/gates.fails
  echo "gates in force and stage gates: $(grep -c '^PASS' $OUT/gates.txt) passed, $(grep -c '^FAIL' $OUT/gates.txt) failed, $(grep -c . $OUT/gates.skipped) skipped (long)" > $OUT/gates.counts
  finish_ gates $(( $(date +%s) - t0 ))
}

# --- the library's test files, each in a process of its own --------------------------------------------------------
lib_one() {
  local f=$1 log=$OUT/lib/$1.log s=$(date +%s) rc
  lim ${TL_LIB:-1200} ${ML_LIB:-16} $log -- nice -n 10 $J --startup-file=no --project=$LIB -e \
    "Base.include(Module(Symbol(splitext(\"$f\")[1])), joinpath(\"$LIB\", \"test\", \"$f\"))"; rc=$?
  local why=""; [ $rc = 124 ] || [ $rc = 125 ] && why=" ($(grep '^LIMIT: killed' $log | tail -1 | sed 's/^LIMIT: //'))"
  [ $rc = 0 ] && echo "PASS $f $(( $(date +%s) - s ))" || echo "FAIL $f (exit $rc)$why $(( $(date +%s) - s ))"
}
export -f lib_one
o_lib() {
  local t0=$(date +%s); mkdir -p $OUT/lib
  grep -oE '"[a-z_]+\.jl"' $LIB/test/runtests.jl | tr -d '"' > $OUT/lib.list
  xargs -P ${PARLIB:-2} -L 1 bash -c 'lib_one "$@"' _ < $OUT/lib.list > $OUT/lib.txt
  grep '^FAIL' $OUT/lib.txt | sed 's/ [0-9]*$//' > $OUT/lib.fails
  echo "files: $(grep -c '^PASS' $OUT/lib.txt) passed, $(grep -c '^FAIL' $OUT/lib.txt) failed of $(grep -c . $OUT/lib.list)" > $OUT/lib.counts
  finish_ lib $(( $(date +%s) - t0 ))
}

# --- the ODE port's suite, the forks' session check, NetworkDynamics' subset ---------------------------------------
o_suites() {
  # (the port of the root the oracles run in; its manifest names `../TraitWorld`, read from where the tree really is.
  # Not by `Pkg.test()`, which refuses a source behind a link, as a stage's root has it; `--check-bounds=yes` is Pkg's)
  local t0=$(date +%s) TDE=$(cd "$R" && cd "${TDE:-TraitDifferentialEquations}" && pwd -P) rc e x
  : > $OUT/suites.fails; : > $OUT/suites.counts
  [ -f "$TDE/Manifest.toml" ] || cp $H/env/tde/Manifest.toml "$TDE/"      # (not kept in the port's repository)
  for e in "$TDE" "$(env_for forks)" "$(env_for nd)"; do x=$(lib_is "$e") || echo "$x" >> $OUT/suites.fails; done
  lim ${TL_TDE:-2400} ${ML_TDE:-32} $OUT/tde.log -- bash -c "cd $TDE/test && nice -n 10 $J --startup-file=no --check-bounds=yes --project=$TDE -e 'include(\"runtests.jl\"); println(\"TraitDifferentialEquations tests passed\")'"; rc=$?
  local l=$(grep -E 'tests passed|Some tests did not pass' $OUT/tde.log | tail -1 | tr -s ' ')
  echo "tde (TDE $(rev $TDE)): exit $rc |$l" >> $OUT/suites.counts
  [ $rc = 0 ] && grep -q 'tests passed' $OUT/tde.log || echo "tde exit $rc: $l $(grep '^LIMIT: killed' $OUT/tde.log)" >> $OUT/suites.fails
  mkdir -p $OUT/tmp-forks
  lim ${TL_FORKS:-3600} ${ML_FORKS:-32} $OUT/forks.log -- env TMPDIR=$OUT/tmp-forks JULIA_LOCK=$OUT/tmp-forks/lock bash $R/forks/scripts/check_session.sh $J $OUT/env/forks; rc=$?
  l=$(grep -E '^check_session:' $OUT/forks.log | tail -1)
  echo "forks (forks $(rev $R/forks)): exit $rc | $l" >> $OUT/suites.counts
  [ "$l" = "check_session: pass" ] || echo "forks exit $rc: $l $(grep '^LIMIT: killed' $OUT/forks.log)" >> $OUT/suites.fails
  lim ${TL_ND:-2400} ${ML_ND:-32} $OUT/nd.log -- nice -n 10 $J --startup-file=no --threads=2 --project=$OUT/env/nd $R/ndport/scripts/r3_nd_tests.jl; rc=$?
  echo "nd (ndport $(rev $R/ndport)): exit $rc | $(grep -E '^TEST ' $OUT/nd.log | awk '{print $2, $3, $4, $5}' | tr '\n' ';')" >> $OUT/suites.counts
  grep -E '^TEST ' $OUT/nd.log | grep -vE 'fail=0 error=0' | awk '{print "nd", $2, $4, $5}' >> $OUT/suites.fails
  [ "$(grep -c '^TEST ' $OUT/nd.log)" -ge 6 ] || echo "nd exit $rc: $(grep -c '^TEST ' $OUT/nd.log) of 6 files $(grep '^LIMIT: killed' $OUT/nd.log)" >> $OUT/suites.fails
  finish_ suites $(( $(date +%s) - t0 ))
}

# --- the four trimmed builds -----------------------------------------------------------------------------------------
o_mbuilds() {
  local t0=$(date +%s) x; rm -f $OUT/mbuilds.txt
  lim ${TL_MBUILDS:-5400} ${ML_MBUILDS:-48} $OUT/mbuilds.log -- bash $H/mbuilds.sh $T $OUT $DEP-mbuilds
  local rc=$?
  grep -E '^(table|report|plot|ode) ' $OUT/mbuilds.txt 2>/dev/null | grep -vE 'errors 0 .*binary exit 0 \| output equal: yes \| PNG: (equal|-)$' | cut -d'|' -f1,2,5- > $OUT/mbuilds.fails
  x=$(lib_is $R/experiments/implementation/w156/env_demo) || echo "$x" >> $OUT/mbuilds.fails
  [ "$(grep -cE '^(table|report|plot|ode) ' $OUT/mbuilds.txt 2>/dev/null)" = 4 ] || echo "mbuilds exit $rc: $(grep -cE '^(table|report|plot|ode) ' $OUT/mbuilds.txt 2>/dev/null) of 4 builds $(grep '^LIMIT: killed' $OUT/mbuilds.log)" >> $OUT/mbuilds.fails
  grep -E '^(table|report|plot|ode) ' $OUT/mbuilds.txt 2>/dev/null | awk -F'|' '{printf "%s:%s,%s,%s; ", $1, $2, $6, $7}' > $OUT/mbuilds.counts
  finish_ mbuilds $(( $(date +%s) - t0 ))
}

# --- Base's test files against vanilla --------------------------------------------------------------------------------
base_tree() {   # <julia> <prefix>: one line per file, `<file> | exit <n> | <counts> | <status>`; then detect_ambiguities
  local JJ=$1 pre=$2 t f rc
  for t in subtype core ambiguous worlds Compiler/inline Compiler/inference; do
    f=$pre-$(echo $t | tr / _).log
    lim ${TL_BASE:-1500} ${ML_BASE:-24} $f -- nice -n 10 $JJ --startup-file=no -e "Base.runtests([\"$t\"]; ncores=1)"; rc=$?
    local sum=$(grep -A3 -E '^Test Summary' $f | grep '|' | tail -1 | sed -E 's/ +[0-9]+m[0-9.]+s *$//; s/ +[0-9.]+s *$//' | tr -s ' ' | cut -d'|' -f2)
    echo "$t | exit $rc |$sum| $(grep -oE 'SUCCESS|FAILURE' $f | tail -1) $(grep '^LIMIT: killed' $f | sed 's/^LIMIT: //')"
  done
  lim ${TL_BASE:-1500} ${ML_BASE:-24} $pre-detect.log -- nice -n 10 $JJ --startup-file=no -e 'using Test; println("detect_ambiguities(Base): ", length(Test.detect_ambiguities(Base)))'
  echo "detect_ambiguities(Base) | $(grep -E '^detect_ambiguities' $pre-detect.log | sed 's/.*: //') $(grep '^LIMIT: killed' $pre-detect.log | sed 's/^LIMIT: //')"
}
o_base() {
  local t0=$(date +%s); mkdir -p $OUT/base
  local vref=$H/vanilla/base-$(rev $V).txt
  if [ ! -f $vref ] || [ "${VANILLA_AGAIN:-0}" = 1 ]; then
    mkdir -p $H/vanilla $OUT/base/vanilla
    base_tree $V/julia $OUT/base/vanilla/v > $OUT/base/vanilla.txt
    { echo "# Base's test files on vanilla $(rev $V), $(date -Is) $(hostname), by oracles.sh (one run)"; cat $OUT/base/vanilla.txt; } > $vref
  fi
  base_tree $J $OUT/base/t > $OUT/base.txt
  # each line against vanilla's (the counts: pass, fail, error, broken, total as Test prints them; the exit status)
  : > $OUT/base.fails
  while IFS= read -r l; do
    k=${l%% |*}; v=$(grep -F "$k |" $vref | head -1)
    a=$(echo "$l" | cut -d'|' -f2-3 | tr -s ' ' | sed -E 's/ [0-9]+m *$/ /; s/ *$//'); b=$(echo "$v" | cut -d'|' -f2-3 | tr -s ' ' | sed -E 's/ [0-9]+m *$/ /; s/ *$//')
    [ "$a" = "$b" ] || echo "base $k:$a against vanilla's$b $(echo "$l" | grep -o 'killed.*')" | tr -s ' ' >> $OUT/base.fails
  done < $OUT/base.txt
  awk -F'|' '{printf "%s:%s%s; ", $1, $2, $3}' $OUT/base.txt | tr -s ' ' > $OUT/base.counts
  finish_ base $(( $(date +%s) - t0 ))
}

# --- the φ-type scan (implementation/c192/scan) ---------------------------------------------------------------------
o_scan() {
  local t0=$(date +%s) S=$U/c192/scan/run_scan.jl P=$R/experiments/implementation/w156/env_demo A=$U/w135/apps
  local D=$(mktemp -d); awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > "$D/t.csv"
  local CSV=$U/../interfaces/App/data/sample.csv
  mkdir -p $OUT/scan; : > $OUT/scan.fails; : > $OUT/scan.counts
  for t in corpus table report plot ode lib; do
    local L=$OUT/scan/$t.log rc
    case $t in
      corpus) lim ${TL_SCAN:-1800} ${ML_SCAN:-32} $L -- nice -n 10 $J -t1 --startup-file=no --project=$LIB $S $label corpus ;;
      table)  lim ${TL_SCAN:-1800} ${ML_SCAN:-32} $L -- bash -c "cd $D && nice -n 10 $J -t1 --startup-file=no --project=$P $S $label program $A/table.jl $D/t.csv" ;;
      report) lim ${TL_SCAN:-1800} ${ML_SCAN:-32} $L -- bash -c "cd $D && nice -n 10 $J -t1 --startup-file=no --project=$P $S $label program $A/report.jl $CSV $D/s.png" ;;
      plot)   lim ${TL_SCAN:-1800} ${ML_SCAN:-32} $L -- bash -c "cd $D && nice -n 10 $J -t1 --startup-file=no --project=$P $S $label program $A/plot.jl $D/s.png" ;;
      ode)    lim ${TL_SCAN:-1800} ${ML_SCAN:-32} $L -- bash -c "cd $D && nice -n 10 $J -t1 --startup-file=no --project=$P $S $label program $A/ode.jl" ;;
      lib)    lim ${TL_SCAN:-1800} ${ML_SCAN:-32} $L -- nice -n 10 $J -t1 --startup-file=no --project=$LIB $S $label script $U/ft3/libtests.jl $LIB ;;
    esac
    rc=$?
    echo "$t: $(grep -E '^phiscan:' $L | tail -1) (exit $rc)" >> $OUT/scan.counts
    grep -E '^  site ' $L | sed -E "s/^  site /scan $t: /" >> $OUT/scan.fails
    grep -q '^phiscan:' $L || echo "scan $t exit $rc: no count $(grep '^LIMIT: killed' $L)" >> $OUT/scan.fails
  done
  rm -rf "$D"
  finish_ scan $(( $(date +%s) - t0 ))
}

# --- the record against the code (E-632; record.sh) -----------------------------------------------------------------
o_record() {
  local t0=$(date +%s)
  OUT=$OUT J=$J LIB=$LIB bash $H/record.sh "$T" "$OUT" ${RECORD_CASES:-}   # (RECORD_CASES: a part of the fixed set)
  finish_ record $(( $(date +%s) - t0 ))
}

# --- the static check of GC roots, where the tree's runtime C code differs from its base (playbook §3, item 8) -----------
o_sagc() {
  local t0=$(date +%s) tool=$R/${SAGC_TOOL:-julia-next} base files rc
  base=${SAGC_BASE:-$(git -C $T merge-base HEAD next 2>/dev/null)}
  : > $OUT/sagc.fails
  if [ -z "$base" ]; then echo "no base (no branch next in the tree; set SAGC_BASE)" > $OUT/sagc.fails
  else
    files=$(git -C $T diff --name-only $base -- src | grep -E '^src/[^/]+\.c$' | sed 's|src/||' | grep -vE '^(rtutils|gc-mmtk|staticdata_utils|precompile_utils|iddict|idset|crc32c-tables|signals-[a-z]+|mach_excServer)\.c$')
    if [ -z "$files" ]; then echo "skipped: no src/*.c differs from $(echo $base | cut -c1-10)" > $OUT/sagc.counts
    else
      lim ${TL_SAGC:-1800} ${ML_SAGC:-16} $OUT/sagc.log -- bash $U/w163/sagc.sh $tool $T $OUT/sagc.findings $files; rc=$?
      grep -E '^[a-z0-9_-]+\.c: [0-9]+ findings' $OUT/sagc.findings 2>/dev/null | sed 's/^/sagc /' >> $OUT/sagc.fails
      [ $rc = 0 ] || echo "sagc exit $rc: $(tail -2 $OUT/sagc.log | tr '\n' ' ')" >> $OUT/sagc.fails
      echo "$(echo $files | wc -w) files against $(echo $base | cut -c1-10): $(tail -1 $OUT/sagc.findings 2>/dev/null) (exit $rc)" > $OUT/sagc.counts
    fi
  fi
  finish_ sagc $(( $(date +%s) - t0 ))
}

# the groups run side by side; the oracles of a group one after another
group() { for o in "$@"; do [[ " ${only[*]} " == *" $o "* ]] || continue; done_ $o && continue; note "$o start"; o_$o; done; }
t0=$(date +%s)
group corpus &
group gates &
group lib base sagc &
group suites mbuilds &
group scan record &
wait
note "all done ($(( $(date +%s) - t0 )) s)"
python3 -I $H/verdict.py "$OUT" "$H/known.txt" ${only[*]} | tee "$OUT/verdicts.txt"

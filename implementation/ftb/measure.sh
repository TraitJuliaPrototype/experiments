#!/bin/bash
# measure.sh <label> <runs> <julia tree>[,<tree>...] <app>[,<app>...] [variant] : trimmed objects timed, every arm's runs side by side on
# one node, each build one thread. An app is one of ../w135/apps (hello, table, report, plot, ode); its packages' images are written first,
# per tree, into DEPOTS (default wt/ftb-depot-<tree>). `tdriver.jl` gives the phases and, by its variant, takes a hook of the library out.
# PROJ and LIBT name an environment and the library in it (default the workspace's), DEPOTS the depots of their images.
# `hello0` is hello with the tree's own driver and no library. PROJ: the environment (default ../w156/env_demo).
#     tools-local/onnode.sh -c 30 -m 120G -t 1:00:00 -- bash <this> before-after 3 wt/s475r-julia2,wt/ftb-julia2 hello0,hello,table,ode
set -eu; ulimit -c 0; R=$PWD; H=$(cd "$(dirname "$0")" && pwd); l=$1 N=$2 TS=${3//,/ } AS=${4//,/ } V=${5:-none}; O=$(mktemp -d); LOG=$H/logs/$l.log
proj=${PROJ:-$R/experiments/implementation/w156/env_demo}; export JULIA_PKG_OFFLINE=true JULIA_IMAGE_THREADS=1 JULIA_IMAGE_TIMINGS=1 W197R_VARIANT=$V
pk() { case $1 in table) echo TraitWorld TraitCSV TraitTables;; ode) echo TraitWorld TraitDifferentialEquations;; report) echo TraitWorld TraitCSV TraitTables TraitMakie;; plot) echo TraitWorld TraitMakie;; hello0) ;; *) echo TraitWorld;; esac; }
depot() { echo $R/${DEPOTS:-wt/ftb-depot}-$(basename $1):$R/.julia-depot:; }
echo "# $l $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $(for T in $TS; do echo -n "$T $(git -C $T log -1 --format=%h) "; done)| TraitWorld $(git -C ${LIBT:-TraitWorld} log -1 --format=%h) | variant $V, $N runs each, one image thread" | tee $LOG
for T in $TS; do for a in $AS; do [ -z "$(pk $a)" ] || JULIA_DEPOT_PATH=$(depot $T) $R/$T/julia -t1 --startup-file=no --project=$proj -J $R/$T/usr/lib/julia/sys.so \
  -e 'Base.Precompilation.precompilepkgs(String.(ARGS))' $(pk $a) > $O/pre.log 2>&1 || { tail -20 $O/pre.log; exit 1; }; done; done
echo "# images written; load $(cut -d' ' -f1-3 /proc/loadavg)" | tee -a $LOG
one() { # <tree> <app> <run>
  local T=$1 a=$2 n; n=$(basename $1)-$2-$3; local D=$H/tdriver.jl s e rc=0
  if [ $a = hello0 ]; then D=$R/$T/test/trimming/juliac-buildscript.jl; [ -f $D ] || D=$R/$T/contrib/juliac/juliac-buildscript.jl; fi
  s=$(date +%s.%N)
  JULIA_DEPOT_PATH=$(depot $T) W197R_PKGS="$(pk $a)" $R/$T/julia -t 1 -J $R/$T/usr/lib/julia/sys.so --startup-file=no --history-file=no --project=$proj \
    --output-o $O/$n.a --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $D \
    $R/experiments/implementation/w135/apps/${a%0}.jl --output-exe true > $O/$n.log 2>&1 || rc=$?
  e=$(date +%s.%N)
  python3 - $O/$n.log "$(basename $T)" $a $3 $rc $s $e $(stat -c %s $O/$n.a 2>/dev/null || echo 0) >> $O/res <<'P'
import re,sys
t=open(sys.argv[1]).read(); T,a,i,rc,s,e,sz=sys.argv[2:]
g=lambda p:(lambda m: float(m[1]) if m else None)(re.search(p,t))
script=g(r'to its end ([\d.]+) s'); w=float(e)-float(s)
llvm=sum(float(x) for x in re.findall(r'\(([\d.]+) wall clock\)',t))
f=lambda x:'-' if x is None else '%.1f'%x
load=f(g(r'TraitWorld loaded in ([\d.]+) s')); pkgs=f(g(r'other packages loaded in ([\d.]+) s')); scr=f(g(r'replacements\) in ([\d.]+) s'))
rest=f(None if script is None else w-script); ne=len(re.findall(r'^(?:Verifier e|E)rror #',t,re.M))
print(f"{a:7} {T:14} run {i} exit {rc} | {w:6.1f} s | load the library {load}, packages {pkgs}, script {scr}; from its end {rest}, of it LLVM {llvm:.1f} | errors {ne} | {int(sz)} bytes")
P
  [ $rc = 0 ] || cp $O/$n.log $H/logs/$l-$n.failed.log
}
for i in $(seq $N); do for T in $TS; do for a in $AS; do one $T $a $i & done; done; done; wait
sort $O/res | tee -a $LOG; echo "# end load $(cut -d' ' -f1-3 /proc/loadavg)" | tee -a $LOG; rm -rf $O

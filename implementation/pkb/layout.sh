#!/bin/bash
# layout.sh <label> [sizes] [runs] : E-963. The program's modules in a package, against the script and the plain twins; first build, rebuild, rebuild after an edit.
#     tools-local/onnode.sh -c 30 -m 150G -t 1:00:00 -- bash <this> main
# ARMS (default typed plain vanilla script), JT, LIB, ENGINE=1: the bounds engine compiled in (depots of its own). Log: logs/layout-<label>.log
set -eu; ulimit -c 0; R=$PWD; H=$(cd "$(dirname "$0")" && pwd); l=$1 S=${2:-4 16} N=${3:-3}; J=$R/${JT:-wt/ftb-julia2} V=$R/julia-vanilla LIB=$R/${LIB:-wt/pkb-tw}
D=$R/wt/pkb-p/$l; mkdir -p $D; LOG=$H/logs/layout-$l.log; export JULIA_PKG_OFFLINE=true JULIA_IMAGE_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1
[ -z "${ENGINE:-}" ] || export JULIA_LOAD_PATH="@:$H/../ne10/prefs-on:@stdlib"
python3 $H/gen.py $D $S
jl() { case $1 in vanilla) echo $V;; *) echo $J;; esac; }
dep() { echo $R/wt/pkb-depot-$( [ $1 = vanilla ] && echo v || echo j)${ENGINE:+-on}; }
names() { case $1 in typed) lib=FTP$2 app=FTA$2 prog=app$2;; script) lib=FTP$2 app= prog=prog$2;; *) lib=PTP$2 app=PTA$2 prog=plainapp$2;; esac; }
now() { date +%s.%N; }
echo "# $l $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $J log -1 --format=%h), vanilla $(git -C $V log -1 --format=%h), TraitWorld $(git -C $LIB log -1 --format=%h) | one image thread${ENGINE:+ | the bounds engine compiled in}" | tee $LOG
ARMS=${ARMS:-typed plain vanilla script}
for a in $ARMS; do for n in $S; do names $a $n; E=$D/env-$a-$n; mkdir -p $E; export JULIA_DEPOT_PATH=$(dep $a):$R/.julia-depot:
  ps="$D/$lib"; [ -z "$app" ] || ps="$ps $D/$app"; [[ $a = plain || $a = vanilla ]] || ps="$LIB $ps"
  $(jl $a)/julia --startup-file=no --project=$E -e 'using Pkg; Pkg.develop([PackageSpec(path=p) for p in ARGS])' $ps > $E/pkg.log 2>&1 || { tail $E/pkg.log; exit 1; }
  [ $a = plain ] || [ $a = vanilla ] || $(jl $a)/julia --startup-file=no --project=$E -e 'Base.Precompilation.precompilepkgs(["TraitWorld"])' > $E/pre0.log 2>&1
  s=$(now); $(jl $a)/julia -t1 --startup-file=no --project=$E -e 'Base.Precompilation.precompilepkgs(String.(ARGS))' $lib > $E/pre.log 2>&1
  python3 -c "print('%-8s %3s the first package (%s) precompiled: %.1f s'%('$a',$n,'$lib',$(now)-$s))" | tee -a $LOG; done; done
one() { # <arm> <size> <run>
  local a=$1 n=$2 i=$3 lib app prog W E JJ; names $a $n; W=$D/w-$a-$n-$i; rm -rf "${W:?}"; mkdir -p $W/depot; cp -r $D/env-$a-$n $W/env; E=$W/env; JJ=$(jl $a); [ -z "$app" ] || cp -r $D/$app $W/$app
  sed -i "s#$D/$app\"#$W/$app\"#" $E/Manifest.toml $E/Project.toml
  export JULIA_DEPOT_PATH=$W/depot:$(dep $a):$R/.julia-depot:
  for k in first same edit; do [ -n "$app" ] || [ $k = first ] || continue; local p0 p1 rc=0
    [ $k != edit ] || sed -i "s/\" readings \"/\" readings, edited \"/;t done;b;:done;n;:rest;n;b rest" $W/$app/src/$app.jl
    p0=$(now); [ -z "$app" ] || $JJ/julia -t1 --startup-file=no --project=$E -e 'Base.Precompilation.precompilepkgs(String.(ARGS))' $app > $W/pre-$k.log 2>&1 || rc=$?
    p1=$(now); P2_PKGS="$lib $app" $JJ/julia -t1 -J $JJ/usr/lib/julia/sys.so --startup-file=no --history-file=no --project=$E --output-o $W/$k.a --output-incremental=no --strip-ir --strip-metadata \
      --experimental --trim=safe $H/../ftb/p2/driver.jl $D/$prog.jl --output-exe true > $W/$k.log 2>&1 || rc=$?
    python3 - $a $n $i $k $rc $p0 $p1 $(now) $W/$k.log $(stat -c %s $W/$k.a 2>/dev/null || echo 0) $(ls $W/depot/compiled/v1.13/$app/*.ji 2>/dev/null | wc -l) >> $W/res <<'P'
import re,sys
a,n,i,k,rc,p0,p1,p2,log,z,ji=sys.argv[1:]; t=open(log).read(); g=lambda p:(lambda m: float(m[1]) if m else 0)(re.search(p,t))
l,s=g(r'packages loaded ([\d.]+)'),g(r'script done ([\d.]+)')
print(f"{a:8} {int(n):3} {k:5} run {i} exit {rc} | precompile {float(p1)-float(p0):5.1f} s | object {float(p2)-float(p1):5.1f} s (packages {l:.1f}, script {s-l:.1f}) | whole {float(p2)-float(p0):5.1f} s | errors {len(re.findall('^(?:Verifier e|E)rror #',t,re.M))} | {int(z)} bytes | images {ji}")
P
  done; }
for i in $(seq $N); do for a in $ARMS; do for n in $S; do one $a $n $i & done; done; done; wait
cat $D/w-*/res | sort >> $LOG; echo "# end load $(cut -d' ' -f1-3 /proc/loadavg)" >> $LOG; cat $LOG

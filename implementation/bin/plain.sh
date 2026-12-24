#!/bin/bash
# plain.sh: without `bundle`, the target program's file built by the library before this stage (76fc0f6, mounted at this stage's
# path) and by this stage's: byte for byte, but for the random name of the build's temporary directory. Twice before, as the control.
R=/p/projects/coen/julia-trait-bound; H=$R/wt/bin-exp/implementation/bin; O=$R/wt/bin-root/out/plain; mkdir -p $O; B=$R/wt/bin-tmp/tw-base
[ -d $B ] || git clone -q $R/TraitWorld $B; git -C $B checkout -q 76fc0f6; cp -n $R/wt/bin-tw/Manifest.toml $B/ 2>/dev/null
export JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/bin-tmp; cd $R/wt/bin-root/work
b() { # <out> <depot> <bwrap's arguments>
  local o=$1 d=$2; shift 2; JULIA_DEPOT_PATH=$R/wt/bin-depot-$d:$R/.julia-depot bwrap --dev-bind / / "$@" $R/wt/ops-julia2/julia --startup-file=no --project=. $H/build.jl target plain $O/$o 2>&1; }
{ hostname; date -Is
b before1 plain --bind $B $R/wt/bin-tw; b before2 plain --bind $B $R/wt/bin-tw; b now main
for f in before1 before2 now; do sed 's/jl_[A-Za-z0-9]\{6\}/jl_XXXXXX/g' $O/$f > $O/$f.n; echo "$f $(stat -c %s $O/$f) bytes"; done
for f in before1 before2 now; do echo "$f: $(nm $O/$f | grep -ci ' t ') functions, $(size -A $O/$f | awk '/^.text|^.ldata/{printf "%s %s bytes ",$1,$2}')"; done; cmp -s $O/before1.n $O/before2.n && echo 'the two builds before are equal' || echo 'the two builds before differ'
d=$R/wt/bin-tmp/plainrun; mkdir -p $d; for f in before1 now; do (cd $d; JULIA_DEPOT_PATH=$R/.julia-depot $O/$f ../../bin-root/work/visit2.csv > $f.txt; echo "$f exit $?"; md5sum < fit.png; md5sum < hist.png); done; cmp $d/before1.txt $d/now.txt && echo "output equal"; } > $H/logs/plain.log 2>&1; cat $H/logs/plain.log

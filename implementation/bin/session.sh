#!/bin/bash
# session.sh: the target session typed at a real prompt (../sch/prompt.py) with `bundle = true` in its line of the binary, in a
# directory of its own; then the bundle it wrote, alone (alone.sh); then a program that names a library which is nowhere
R=/p/projects/coen/julia-trait-bound; H=$R/wt/bin-exp/implementation/bin; W=$R/wt/bin-tmp/session
rm -rf $W; mkdir -p $W/p; cp $R/wt/bin-root/work/*.toml $H/../ux1/data/*.csv $W/p/; for f in $R/wt/bin-root/work/*.csv; do cp -n $f $W/p/; done
sed -e 's/^make_executable(main, "decay")$/make_executable(main, "decay"; bundle = true)/' -e 's|`./decay |`./decay/bin/decay |' $H/../sch/sessions/target.jl > $W/target.jl
cat >> $W/target.jl <<'J'
#-- 9 a library that is nowhere
frob(args::Vector{String}) = Int(ccall((:frob, "libfrob.so.2"), Cint, ()))
#-- 9 its bundle
make_executable(frob, "frob"; bundle = true)
J
export JULIA_DEPOT_PATH=$R/wt/bin-depot-main:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/bin-tmp; cd $W/p
sed -i "s#\.\./\.\./#$R/wt/#g; s#path = \"\.\./#path = \"$R/wt/bin-root/#" Manifest.toml Project.toml
{ hostname; date -Is; python3 $H/../sch/prompt.py --log $W/out.txt --tsv $W/out.tsv $W/target.jl -- $R/wt/ops-julia2/julia --startup-file=no --banner=no --history-file=no --project=. > /dev/null; echo "session exit $?"; cat $W/out.tsv
sed -n '/make_executable(main/,$p' $W/out.txt | sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g; s/\r//g'
echo "--- alone"; FONTS=1 $H/alone.sh $W/p/decay $W/p /app/bin/decay visit2.csv 2>/dev/null; echo "exit $?"; } > $H/logs/session.log 2>&1; cat $H/logs/session.log

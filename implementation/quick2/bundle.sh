#!/bin/bash
# bundle.sh: the target program with `quick = true, bundle = true`, over the prepared image and without one, run where neither
# this Julia nor its depot is (../bin/alone.sh; the script's shell, `dirname` and `readlink` added); then without LLVM
R=/p/projects/coen/julia-trait-bound; H=$R/wt/quick-exp/implementation/quick2; W=$R/wt/quick2-tmp/g; rm -rf $W; mkdir -p $W/a $W/b $W/c; cd $W
hostname; date -Is; cat /proc/loadavg; for d in a b c; do cp $H/../ux1/data/*.csv $d; cp $R/wt/quick-root/work/visit2.csv $d; done
export FONTS=1 EXTRA="--ro-bind /bin/sh /bin/sh --ro-bind /usr/bin/dirname /usr/bin/dirname --ro-bind /usr/bin/readlink /usr/bin/readlink --ro-bind /lib64/libtinfo.so.6 /lib64/libtinfo.so.6 --setenv PATH /usr/bin"
ARMS="${FIRST:-build wait bundle}" $H/j.sh $H/script.jl $W/a 2>&1 | grep -v "soft scope\|timing.jl"
echo "--- alone"; for f in visit2 none; do s=$(date +%s%N); bash $H/../bin/alone.sh a/given a /app/bin/given $f.csv; echo "exit $? $(( ($(date +%s%N)-s)/1000000 )) ms"; done
mkdir u; cp a/visit2.csv u; (cd u; ../a/decay visit2.csv); for x in hist fit; do cmp a/$x.png u/$x.png && echo "$x.png equal"; done
du -sm a/given a/given/lib a/given/share/julia/quick a/given/share/julia/artifacts; ls -laS a/given/lib a/given/lib/julia 2>/dev/null | head -8 | cut -c20-
echo "--- without LLVM and the code generator"; cp -r a/given c/given; find c/given -name "libLLVM*" -delete; find c/given -name "libjulia-codegen*" -delete; du -sm c/given
bash $H/../bin/alone.sh c/given c /app/bin/given visit2.csv; echo "exit $?"
echo "--- over the packages' own images"; mv $R/wt/quick2-depot/quick $R/wt/quick2-depot/quick.away; ARMS="bundle" $H/j.sh $H/script.jl $W/b 2>&1 | grep -v "soft scope\|timing.jl"; pkill -P $$ -f _prepare; rm -rf $R/wt/quick2-depot/quick; mv $R/wt/quick2-depot/quick.away $R/wt/quick2-depot/quick
bash $H/../bin/alone.sh b/given b /app/bin/given visit2.csv; echo "exit $?"

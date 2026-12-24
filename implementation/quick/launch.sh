#!/bin/bash
# launch.sh: way B's program as a directory of its own (dist/): launch.c, the image of Julia and the packages, the user's image; run from
# another directory with no depot and no JULIA_* set, and what it opens outside the directory
source $(dirname $0)/env.sh; D=$W/proj; O=$W/dist; rm -rf $O; mkdir -p $O; cd $W
{ hostname; cut -d' ' -f1-3 /proc/loadavg; t=$(now)
c=$(ls -t $R/wt/quick-depot/compiled/v1.13/Decay/*.ji | head -1); cp $c $O/app.ji; cp ${c%.ji}.so $O/app.so; ln $W/b/pk.so $O/pk.so 2>/dev/null || cp $W/b/pk.so $O/pk.so
F="$($J $JR/usr/share/julia/julia-config.jl --cflags --ldflags --ldlibs | tr '\n' ' ' | tr -d "'")"
cc -O1 -DIMAGE='"pk.so"' -DNAME='"Decay"' -DUUID='"5d0c3b9e-7f14-4f6e-8a21-7a3c1e529b4d"' $Q/launch.c -o $O/decay $F -ljulia-internal -L$JR/usr/lib/julia -Wl,-rpath,$JR/usr/lib -Wl,-rpath,$JR/usr/lib/julia; echo "directory made: cc exit $? $(el $t) s"
# the artifacts a run opens, copied beside the program
(cd $W/tmp && cp $W/visit2.csv . && env -i HOME=/nonexistent LAUNCH_DEPOT=$R/.julia-depot strace -f -e trace=file $O/decay visit2.csv 2>&1 | grep -o "$R/.julia-depot/artifacts/[0-9a-f]\{40\}" | sort -u) > $W/tmp/artifacts.txt
mkdir -p $O/artifacts; for a in $(cat $W/tmp/artifacts.txt); do cp -r $a $O/artifacts/; done; echo "artifacts $(wc -l < $W/tmp/artifacts.txt), $(du -sm $O/artifacts | cut -f1) MB"
mkdir -p $W/run2; cp $W/visit1.csv $W/visit2.csv $W/wrong.csv $W/run2/; cd $W/run2; rm -f *.png
for f in visit2 none wrong visit2 visit2; do t=$(now); env -i HOME=/nonexistent PATH=/usr/bin $O/decay $f.csv > $f.txt 2> $f.err; echo "run $f: exit $? $(el $t) s; $(head -c 200 $f.err | head -3)"; done
cmp visit2.txt $W/c-asis.txt && echo "text equal to today's binary"; $W/c-asis visit2.csv > /dev/null; for x in hist fit; do cp $x.png $W/tmp/$x-trim.png; done; rm -f *.png; env -i HOME=/nonexistent $O/decay visit2.csv > /dev/null; for x in hist fit; do cmp $x.png $W/tmp/$x-trim.png && echo "$x.png equal"; done
env -i HOME=/nonexistent strace -f -e trace=openat,open $O/decay visit2.csv 2>&1 | grep -v ENOENT | grep -o '"/[^"]*"' | sort -u | grep -v '"/\(lib64\|proc\|sys\|etc\|dev\)' > $Q/logs/launch-opens.txt; wc -l < $Q/logs/launch-opens.txt; du -sm $O/pk.so $O/app.so $O/artifacts $JR/usr/lib/libjulia-codegen.so.1.13 $(ls $JR/usr/lib/julia/libLLVM*.so* $JR/usr/lib/libLLVM*.so* 2>/dev/null | head -1); } 2>&1 | tee $Q/logs/launch.log

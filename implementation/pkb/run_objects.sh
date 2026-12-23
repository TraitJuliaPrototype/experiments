#!/bin/bash
# run_objects.sh <label> <size> : the objects of layout.sh's run linked and run: the script's, the package's (first, same, edit) and the plain twin's; the outputs side by side.
set -u; ulimit -c 0; R=$PWD J=$PWD/wt/ftb-julia2 D=$PWD/wt/pkb-p/$1 n=$2
for o in script-$n-1/first typed-$n-1/first typed-$n-1/same typed-$n-1/edit plain-$n-1/first; do x=$D/w-$o.exe
  gcc -rdynamic -o $x -Wl,--whole-archive $D/w-$o.a -Wl,--no-whole-archive -L$J/usr/lib -L$J/usr/lib/julia -Wl,-rpath,$J/usr/lib -Wl,-rpath,$J/usr/lib/julia -ljulia -ljulia-internal || { echo "$o: no link"; continue; }
  s=$($x 2>&1); echo "$o: exit $?, $(echo "$s" | wc -l) lines, $(stat -c %s $x) bytes, md5 $(echo "$s" | sed 's/, edited//' | md5sum | cut -c1-8) | $(echo "$s" | tail -1 | cut -c1-90)"; rm -f $x
done

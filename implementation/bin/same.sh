#!/bin/bash
# same.sh session|alone|other: the five programs' output and PNG files, byte for byte, against the session's.
#   session  runs each in a session of this Julia, into wt/bin-tmp/same/s
#   alone    runs the bundles where nothing but the bundle, the input and the C library is there (alone.sh), and compares.
#            The system's fonts are there (FONTS=1); FONTS=0 leaves them out
#   other    copies the bundles to this node's own disk and runs them there with an empty environment, then with an
#            environment that points elsewhere (JULIA_DEPOT_PATH, LD_LIBRARY_PATH with wrong libraries)
R=/p/projects/coen/julia-trait-bound; H=$R/wt/bin-exp/implementation/bin; O=$R/wt/bin-root/out; W=$R/wt/bin-tmp/same; L=$H/logs/same-$1${LABEL:+-$LABEL}.log
RUNS="target:visit1.csv target:visit2.csv target:full.csv table:t.csv report:sample.csv,report.png plot:plot.png ode:"
input() { mkdir -p $1; cp $H/../ux1/data/*.csv $R/wt/bin-root/experiments/interfaces/App/data/sample.csv $1/
  awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > $1/t.csv; }
compare() { local x # <run> <directory>
  for x in $(cd $W/s/$1; ls out.txt *.png 2>/dev/null); do cmp $W/s/$1/$x $2/$x > /dev/null && echo "$1 $x equal ($(stat -c %s $2/$x) bytes)" || echo "$1 $x DIFFERS"; done; }
{ hostname; date -Is
case $1 in
session)
  export JULIA_DEPOT_PATH=$R/wt/bin-depot-main:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/bin-tmp; rm -rf $W/s
  for r in $RUNS; do a=${r%%:*} x=${r#*:}; d=$W/s/$r; input $d
    if [ $a = target ]; then P=$R/wt/bin-root/work; awk '/^#-- 7 the binary/{exit} {print}' $H/../sch/sessions/target.jl > $W/target.jl; f=$W/target.jl; else P=$R/wt/bin-root/experiments/implementation/w156/env_demo; f=$H/../w135/apps/$a.jl; fi
    (cd $d; $R/wt/ops-julia2/julia --startup-file=no --project=$P -e 'f, a, x = ARGS; redirect_stdout(() -> include(f), devnull); foreach(p -> rm(p; force = true), ("hist.png", "fit.png")); open("out.txt", "w") do io; redirect_stdout(io) do; @eval main($(String.(split(x, ","; keepempty = false)))); end; end; exit(0)' $f $a "$x"); echo "$r session exit $?"; done ;;
alone)
  for r in $RUNS; do a=${r%%:*} x=${r#*:}; d=$W/a${FONTS:-1}/$r; rm -rf $d; input $d
    FONTS=${FONTS:-1} $H/alone.sh $O/$a $d /app/bin/$a ${x//,/ } > $d/out.txt 2> $d/err.txt; echo "$r exit $?, $(grep -c . $d/err.txt) lines on standard error"; compare $r $d; done ;;
other)
  T=$(mktemp -d /tmp/bundles-XXXX); echo "at $T ($(stat -f -c %T $T))"; for a in target table report plot ode; do cp -r $O/$a $T/; done
  mkdir $T/wrong; for l in libgmp.so.10 libmpfr.so.6 libopenblas64_.so libgfortran.so.5 libz.so.1 libpng16.so.16 libstdc++.so.6 libcairo.so.2; do echo 'int wrong;' | gcc -shared -Wl,-soname,$l -o $T/wrong/$l -x c -; done
  for e in empty elsewhere; do E=(HOME=$T/home); mkdir -p $T/home; [ $e = elsewhere ] && E+=(JULIA_DEPOT_PATH=/nonexistent JULIA_LOAD_PATH=/nonexistent LD_LIBRARY_PATH=$T/wrong)
  for r in $RUNS; do a=${r%%:*} x=${r#*:}; d=$T/$e/$r; input $d
    (cd $d; env -i "${E[@]}" $T/$a/bin/$a ${x//,/ } > out.txt 2> err.txt); echo "$e: $r exit $?, $(grep -c . $d/err.txt) lines on standard error"; compare $r $d
    # what it opens, from the system calls that succeeded: a file for each thread, so that no call is split
    (cd $d; S=(); for v in "${E[@]}"; do S+=(-E "$v"); done; env -i strace -ff -z -e trace=%file "${S[@]}" -o trace $T/$a/bin/$a ${x//,/ } > /dev/null 2>&1; echo "   traced: exit $?"
     cat trace.* | grep -oE '"/[^"]*"' | tr -d '"' | grep -v "^$T" | sort -u > opened
     echo "   outside the bundle: $(grep -vE '^/(proc|sys|dev|usr/share/fonts|var/cache/fontconfig)' opened | tr '\n' ' ')and $(grep -cE '^/(usr/share/fonts|var/cache/fontconfig)' opened) files of the system's fonts; under /p or /home: $(grep -cE '^/(p|home)(/|$)' opened)"); done; done
  rm -rf $T ;;
esac; } > $L 2>&1; cat $L

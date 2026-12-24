#!/bin/bash
# sizes.sh: what the bundles hold, by file, and the libraries a run opens, from the bundle and without one (plain.sh's program)
R=/p/projects/coen/julia-trait-bound; H=$R/wt/bin-exp/implementation/bin; O=$R/wt/bin-root/out; W=$R/wt/bin-root/work; T=$(mktemp -d $R/wt/bin-tmp/sizes-XXXX)
mb() { awk '{s += $1} END {printf "%.1f MB in %d files\n", s / 1e6, NR}'; }
opened() { # <program> <argument>: the shared libraries that its run opens
  (cd $T; JULIA_DEPOT_PATH=$R/.julia-depot strace -f -z -e trace=openat -o tr "$1" "$2" > /dev/null 2>&1; grep -oE '"/[^"]*\.so[^"]*"' tr | tr -d '"' | xargs -n1 readlink -f | sort -u | xargs stat -c '%s %n'); }
{ hostname; date -Is
for a in target table report plot ode; do echo "$a: $(find $O/$a -type f -printf '%s\n' | mb): bin $(find $O/$a/bin -type f -printf '%s\n' | mb), lib $(find $O/$a/lib -type f -printf '%s\n' | mb), share $(find $O/$a/share -type f -printf '%s\n' 2>/dev/null | mb)"; done
echo "target's largest:"; find $O/target -type f -printf '%s %P\n' | sort -rn | head -25 | awk '{printf "%6.1f MB  %s\n", $1/1e6, $2}'
echo "target without OpenBLAS and what only it needs (gfortran, quadmath): $(find $O/target -type f ! -name 'libopenblas*' ! -name 'libgfortran*' ! -name 'libquadmath*' -printf '%s\n' | mb)"
echo "target, files that are not libraries or the program: $(find $O/target/share -type f ! -name '*.so*' -printf '%s\n' | mb)"
echo "a run of the bundle opens libraries of $(opened $O/target/bin/target $W/visit2.csv | mb)"
opened $O/plain/now $W/visit2.csv > $T/p; echo "a run of the program without a bundle opens libraries of $(mb < $T/p); the largest:"; sort -rn $T/p | head -8 | awk '{printf "%6.1f MB  %s\n", $1/1e6, $2}'
} > $H/logs/sizes.log 2>&1; rm -rf $T; cat $H/logs/sizes.log

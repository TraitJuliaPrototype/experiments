#!/bin/bash
# seed the tree R/wt/${TREE:-late-julia} from the built tree R/wt/${SRC:-sites-julia} (playbook §9).   tools-local/onnode.sh -c 4 -m 8G -t 40:00 -- bash <this>
set -e; R=/p/projects/coen/julia-trait-bound; A=$R/wt/${SRC:-sites-julia}; B=$R/wt/${TREE:-late-julia}
cp -a $A/usr $B/; mkdir -p $B/deps; cp -a $A/deps/scratch $A/deps/srccache $B/deps/ ; [ -d $A/deps/jlutilities/depot ] && cp -a $A/deps/jlutilities/depot $B/deps/jlutilities/ || true
cp -a $A/stdlib/srccache $B/stdlib/; for d in $A/stdlib/*/; do n=$(basename $d); [ -e $B/stdlib/$n ] || cp -a $d $B/stdlib/; done
for f in $A/stdlib/*_jll/StdlibArtifacts.toml; do cp -a $f $B/stdlib/$(basename $(dirname $f))/; done
[ -d $A/usr-staging ] && cp -a $A/usr-staging $B/ || true
# ignored files of the source directories: objects and generated files
cd $A; git ls-files -o -i --exclude-standard -- src cli base Compiler doc/src JuliaSyntax JuliaLowering 2>/dev/null | cpio -pdm --quiet $B || true
find $B/usr $B/base $B/stdlib -maxdepth 6 -type l -lname "$A/*" | while read -r l; do t=$(readlink "$l"); ln -sfn "$B${t#$A}" "$l"; done
bash $R/wt/late-exp/tools/seedcheck/seedcheck.sh --fix $B
find $B/usr -type l -lname "$A/*" | head
touch $R/wt/late-tmp/seed-${TREE:-late-julia}.done

#!/bin/bash
# m424r: seed
set -e
S=/p/projects/coen/julia-trait-bound/wt/m424-julia; D=/p/projects/coen/julia-trait-bound/wt/m424r-julia
L=$(mktemp -p /p/projects/coen/julia-trait-bound/wt)
cd $S
git status --ignored --porcelain | grep -E '^(!!|\?\?) ' | cut -c4- | grep -v -E '^tw-build.*\.log$|compile_commands' > $L
nice -n 15 rsync -a -r --files-from=$L $S/ $D/
rm -f $L
n=0
while IFS= read -r -d '' l; do
  t=$(readlink "$l")
  case "$t" in */julia-trait-bound/wt/m424-julia/*|*/julia-trait-bound/wt/m424-julia) ln -sfn "${t//\/julia-trait-bound\/wt\/m424-julia//julia-trait-bound/wt/m424r-julia}" "$l"; n=$((n+1));; esac
done < <(find $D -type l -print0)
echo "repointed $n links"
find $D -type l -lname "*/julia-trait-bound/wt/m424-julia*" | head
ls -la $D/usr/share/julia/base $D/base/JuliaSyntax $D/julia
bash /p/projects/coen/julia-trait-bound/experiments/tools/seedcheck/seedcheck.sh --fix $D
echo SEED DONE

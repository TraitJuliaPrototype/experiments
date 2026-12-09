#!/bin/bash
# Item 4 of the audit: a package's own tests under coverage of its sources, into an LCOV tracefile.
#     cov.sh <label> <env> <tracked source dir> <test file | pkg:<name> | pkg:> [timeout s]
# (pkg: runs Pkg.test of the package, or of the active project where no name is given)
# On a compute node (tools-local/onnode.sh), from the workspace root. Writes logs/cov-<label>.info and .log.
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1
export JULIA_DEPOT_PATH=$R/wt/ftaudit-depot:$R/.julia-depot JULIA_PKG_OFFLINE=true
J=${JULIA:-$R/wt/ft3-julia/julia}
label=$1; env=$2; src=$(cd "$R/$3" && pwd); t=$4; TO=${5:-1200}
out=$H/logs/cov-$label.info; rm -f "$out"
s=$(date +%s)
if [[ $t == pkg:* ]]; then
    n=${t#pkg:}; [ -n "$n" ] && n="\"$n\"; " || n=""
    timeout $TO $J --startup-file=no --project="$R/$env" -e "using Pkg; Pkg.test($n julia_args = [\"--code-coverage=@$src\", \"--code-coverage=$out\"])" > "$H/logs/cov-$label.log" 2>&1
else
    timeout $TO $J --startup-file=no --project="$R/$env" --code-coverage=@"$src" --code-coverage="$out" "$R/$t" > "$H/logs/cov-$label.log" 2>&1
fi
echo "exit $? $(( $(date +%s) - s )) s; julia $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)'); node $(hostname)" | tee -a "$H/logs/cov-$label.log"
grep -E 'Test Summary|Pass|Fail|Error' "$H/logs/cov-$label.log" | head -5
ls -la "$out" 2>&1

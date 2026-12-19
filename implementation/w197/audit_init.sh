#!/bin/bash
# w197 (W-197; open issue 312's pattern): where the library's guarantees rest on its `__init__` having run, or on which
# kind of process it runs in. Reads the library's source (never pinned): (1) what `__init__` installs or resets, by its
# lines (each `ccall(:jl_set_…`, each callback and hint, each `Ref` it resets, each function it calls); (2) every site
# that asks `jl_generating_output()`, with its line: each distinguishes a session from a process that writes an output,
# and so takes an image's build, a trimmed build and a system image's process alike unless it also reads
# `incremental` or `trim`. Output on stdout: the lines and the counts.
#     bash audit_init.sh <library tree>
LIB=${1:?library tree}; F=$LIB/src/TraitWorld.jl
echo "# audit_init $(date -Is) | library $LIB $(git -C $LIB log -1 --format=%h)"
echo "## (1) what __init__ installs or resets ($F)"
awk '/^function __init__\(\)/{on=1; next} on && /^end/{exit} on' $F | grep -vE '^\s*#|^\s*$' | sed 's/^ */    /' | tee /tmp/$$.init
echo "__init__ statements: $(wc -l < /tmp/$$.init); hooks set: $(grep -c 'ccall(:jl_set_' /tmp/$$.init); callbacks and hints: $(grep -cE '_callback_once!|_hint_once!|package_callbacks|register_error_hint' /tmp/$$.init); functions called: $(grep -cE '^\s*_[a-z_]+!\(\)' /tmp/$$.init)"
rm -f /tmp/$$.init
echo "## (2) the sites that ask jl_generating_output"
n=0; k=0
while IFS= read -r l; do
  n=$((n+1)); echo "$l" | grep -qE 'incremental|JLOptions\(\)\.trim' && { k=$((k+1)); tag="kind read"; } || tag="any output"
  echo "    [$tag] ${l#$LIB/}" | cut -c1-230
done < <(grep -nE 'jl_generating_output' $LIB/src/*.jl)
echo "sites: $n; reading the kind of output (incremental or trim): $k; any output alike: $((n-k))"

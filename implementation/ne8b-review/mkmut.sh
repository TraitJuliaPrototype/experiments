#!/bin/bash
# ne8b-review (E-769): copies of TraitWorld 1b654e2 (wt/ne8b-tw), each with one kind of kept question dropped: wt/ne8r-depot/mut/m-<kind>
H=$(cd "$(dirname "$0")" && pwd); W=$(cd $H/../../.. && pwd); M=$W/ne8r-depot/mut; mkdir -p $M
mk() { rm -rf $M/$1; mkdir $M/$1; cp -r $W/ne8b-tw/{src,test,Project.toml,Manifest.toml,README.md,LICENSE} $M/$1/
  python3 -c 'import sys; p,a,b=sys.argv[1:]; s=open(p).read(); assert s.count(a)==1; open(p,"w").write(s.replace(a,b))' "$M/$1/src/bounds.jl" "$2" "$3"; }
KA='    i = get!(K.index, (kind, a, b)) do'
for k in lookup global invoke code subtype meet signature passed discharged residuals trusted; do mk m-$k "$KA" "    kind === :$k && return answer_of(kind, a, b, world)
$KA"; done
mk m-julia "            elseif q.kind === :julia
                keep_julia!(K, R, st, q.a)" "            elseif q.kind === :julia"
mk m-asserts "    (m isa Method && !is_julias(m.module)) || return false
    return get!(K.index, (m, :asserts))" "    return false
    return get!(K.index, (m, :asserts))"
mk m-loose "append!(rests, st.loose))" "rests)"
# (m-trialsub: m-subtype with the first hunk of trial.diff, the fix of 423)

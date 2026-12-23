source "$(dirname "$0")/common.sh"; exec > $H/logs/selfsuper.log 2>&1
# m424-review (E-824): supertypes that name the declared type and end the process while they are declared, in plain Julia v1.13.2 as in ours.   selfsuper.sh  (writes logs/selfsuper.log)
A='abstract type A1{T} end; abstract type A2{T<:Union{Nothing,Q},S,U} <: A1{A2{S,S,Int}} end; abstract type A3{T<:Union{Nothing,Q}} <: A2{T,A3,Vector{T}} end; println("ok ", A3)'
A2='abstract type A1{T} end; abstract type A2{T<:Q,S,U} <: A1{A2{S,S,Int}} end; abstract type A3{T<:Q} <: A2{T,A3,Vector{T}} end; println("ok ", A3)'
P='abstract type Q end; '; S='using TraitWorld; @trait Q; '
for V in "/p/projects/coen/julia-trait-bound/julia-vanilla/julia --startup-file=no" "/p/projects/coen/julia-trait-bound/wt/m384-julia/julia --startup-file=no" "/p/projects/coen/julia-trait-bound/wt/m424-julia/julia --startup-file=no"; do for p in "$P$A" "$P$A2"; do echo "== plain $V"; timeout 60 $V -e "$p" 2>&1 | grep -v "^ *_\|^eval\|^do_call" | head -7 | cut -c1-200; done; done
for t in m384 m424; do for p in "$S$A" "$S$A2"; do echo "== set $t"; timeout 60 /p/projects/coen/julia-trait-bound/wt/$t-julia/julia --startup-file=no --project=$LIB -e "$p" 2>&1 | grep -v "^ *_\|^eval\|^do_call" | head -7 | cut -c1-200; done; done

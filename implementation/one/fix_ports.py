# the fixes of point 3, on two kinds: a trait in `Type{S}` (ODECore), a mixed column (TableCore)
import sys
root = sys.argv[1]
def edit(path, pairs):
    p = f"{root}/{path}"; s = open(p).read()
    for a, b in pairs:
        assert s.count(a) == 1, (path, a, s.count(a)); s = s.replace(a, b)
    open(p, "w").write(s)
edit("TraitDifferentialEquations/lib/ODECore/src/frontend.jl", [
    ("_partial(All{Callable{RHSSig{P,Float64},Nothing}, Callable{DualSig{P,DUAL_CHUNK},Nothing}}, f, p)", "_dual_rhs(f, p)"),
    ("_partial(Callable{RHSSig{P,T},Nothing}, f, p)", "_partial_rhs(T, f, p)"),
    ("_partial(Callable{JacSig{P,T},Nothing}, f, p)", "_partial_jac(T, f, p)"),
    ("_partial(::Type{S}, f::F, p::P) where {S,F,P} = PartialFn(f::S, p)\n",
     "_partial_rhs(::Type{T}, f::F, p::P) where {T,F,P} = PartialFn(f::Callable{RHSSig{P,T},Nothing}, p)\n"
     "_partial_jac(::Type{T}, f::F, p::P) where {T,F,P} = PartialFn(f::Callable{JacSig{P,T},Nothing}, p)\n"
     "_dual_rhs(f::F, p::P) where {F,P} = PartialFn(f::All{Callable{RHSSig{P,Float64},Nothing}, Callable{DualSig{P,DUAL_CHUNK},Nothing}}, p)\n"),
])
edit("TraitTables/src/TableCore.jl", [
    ("@implement Column{T} Vector{T} where {T} begin\n    nrows(c) = length(c)\n    cell(c, i) = c[i]\nend\n",
     "@implement Column{T} Vector{T} where {T} begin\n    nrows(c) = length(c)\n    cell(c, i) = c[i]\nend\n"
     "@implement Column{Union{Missing,T}} Vector{Union{Missing,T}} where {T} begin\n    nrows(c) = length(c)\n    cell(c, i) = c[i]\nend\n"),
    ("function othersummary(c::Column{E}, name::String, n::Int, nmiss::Int, T::String)::ColSummary where {E}\n    seen = Set{E}()",
     "othersummary(c::Column{Union{Missing,E}}, name::String, n::Int, nmiss::Int, T::String) where {E} = _othersummary(Set{E}(), c, name, n, nmiss, T)\n"
     "othersummary(c::Column{E}, name::String, n::Int, nmiss::Int, T::String) where {E} = _othersummary(Set{E}(), c, name, n, nmiss, T)\n"
     "function _othersummary(seen::Set{E}, c::Column, name::String, n::Int, nmiss::Int, T::String)::ColSummary where {E}\n   "),
])

# E-931: a value known by its trait, handed to the module's own method at the trait (the function barrier of rule 7):
# as the box, and as the wrapper `compiled_for(c)`; with a concrete result, a result built from the member's cell type
# (TableCore's `take`), and that result declared at the trait.
using TraitWorld
module Open
using TraitWorld
@warn_not_fully_typed @trait_module
export Col, n, cell, count1, take, takedecl, countbox, countwrap, rowsbox, rowswrap, rowsdecl, rowsdeclwrap
@trait Col{T} begin
    T = eltype(Self)
    n(c::Col)::Int
    cell(c::Col{T}, i::Int)::T
end
@implement Col{T} Vector{T} where {T} begin
    n(c) = length(c)
    cell(c, i) = c[i]
end
count1(c::Col)::Int = n(c) + 1
function take(c::Col, idx::Vector{Int})
    v = Vector{eltype(c)}(undef, length(idx))
    for k in eachindex(idx); v[k] = cell(c, idx[k]); end
    return v
end
takedecl(c::Col, idx::Vector{Int})::Col = take(c, idx)
countbox(cols::Vector{Col})::Int = (s = 0; for c in cols; s += count1(c); end; s)
countwrap(cols::Vector{Col})::Int = (s = 0; for c in cols; s += count1(compiled_for(c)); end; s)
rowsbox(cols::Vector{Col}, idx::Vector{Int})::Vector{Col} = (out = Col[]; for c in cols; push!(out, take(c, idx)); end; out)
rowswrap(cols::Vector{Col}, idx::Vector{Int})::Vector{Col} = (out = Col[]; for c in cols; push!(out, take(compiled_for(c), idx)); end; out)
rowsdecl(cols::Vector{Col}, idx::Vector{Int})::Vector{Col} = (out = Col[]; for c in cols; push!(out, takedecl(c, idx)); end; out)
rowsdeclwrap(cols::Vector{Col}, idx::Vector{Int})::Vector{Col} = (out = Col[]; for c in cols; push!(out, takedecl(compiled_for(c), idx)); end; out)
end
r = check_bounds(Open)
for v in r.verdicts
    println(rpad(v.method.name, 14), rpad(v.verdict, 9), v.sig === nothing ? "" : first(string(Base.unwrap_unionall(v.sig).parameters[2:end]), 90))
    for f in unique(f -> (f.kind, string(f.what)), v.faults); println("      ", f.kind, ": ", first(string(f.what), 260)); end
end
cols = Open.Col[[1.5, 2.5], [1, 2]]
println("session: ", Open.countbox(cols), " ", Open.countwrap(cols), " ", typeof.(Open.rowsbox(cols, [2])), " ", typeof.(Open.rowswrap(cols, [2])))

# census-tuples.jl (E-993): who defines a method of a function of Julia's at a tuple of its own types, and names its own types nowhere else.
#   julia --project=<env> census-tuples.jl Pkg1,Pkg2,...
# These are the methods that would become pirates if a tuple counted as Julia's own whatever it holds (Rust's orphan rule counts it so).
# The readings of owners and functions are the review's (../big/census.jl, its first part).
src = read(joinpath(@__DIR__, "../big/census.jl"), String)
include_string(Main, src[1:prevind(src, findfirst("const HAS_SETS", src)[1])], "census.jl")
own(@nospecialize(t), d) = any(n -> owner(n.module) === d, names!(Core.TypeName[], t))
istup(@nospecialize(t)) = (u = Base.unwrap_unionall(t); u isa Core.TypeofVararg && isdefined(u, :T) ? istup(u.T) : u isa DataType && u <: Tuple)
n = 0; onjulia = 0; rows = Method[]; reads = Method[]
Base.visit(Core.methodtable) do m
    m isa Method || return
    d = owner(m.module); d === :Julia && return
    global n += 1
    tn, fown, pub, first_arg = fn_of(m)
    (tn === nothing || fown !== :Julia) && return
    global onjulia += 1
    ps = Any[Base.unwrap_unionall(m.sig).parameters[first_arg:end]...]
    ps = Any[p isa TypeVar ? p.ub : p for p in ps]
    any(p -> !istup(p) && own(p, d), ps) && return
    any(p -> istup(p) && own(p, d), ps) || return
    push!(rows, m)
    tn.singletonname in (:getindex, :indexed_iterate, :iterate, :length, :first, :last) && istup(ps[1]) && push!(reads, m)
end
println("SUM methods of packages ", n, ", of a function of Julia's ", onjulia, ", with the definer's types only inside a tuple ", length(rows), ", of these a function that reads a tuple ", length(reads))
for m in rows; println("ROW ", m.module, "\t", m.sig); end

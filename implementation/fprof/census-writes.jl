# census-writes.jl (E-1002): who defines a method that writes into a container or an object of another owner because of the VALUE's type.
#   julia --project=<env> census-writes.jl Pkg1,Pkg2,...
# These are the methods that would be refused, or would end code compiled before them, if a write belonged to the type written into.
# A method whose index or name has the definer's type is counted apart: the rule would not touch it (the call's index is known).
src = read(joinpath(@__DIR__, "../big/census.jl"), String)
include_string(Main, src[1:prevind(src, findfirst("const HAS_SETS", src)[1])], "census.jl")
own(@nospecialize(t), d) = any(n -> owner(n.module) === d, names!(Core.TypeName[], t))
# the control: three methods as a package would write them, which the count must find (one by its value, one by its value, one by its index)
struct Planted end; const PLANT = get(ENV, "PLANT", "") == "1"
if PLANT; Base.setindex!(a::Vector{Any}, v::Planted, i::Int) = nothing; Base.setproperty!(p::Base.RefValue, n::Symbol, v::Planted) = nothing; Base.setindex!(a::Vector{Any}, v, i::Planted) = nothing; end
foreign = Method[]
n = 0; writes = Dict(:setproperty! => 0, :setindex! => 0); rows = Method[]; byindex = 0
Base.visit(Core.methodtable) do m
    m isa Method || return
    d = owner(m.module); d === :Julia && return
    global n += 1
    tn, fown, pub, first_arg = fn_of(m); (tn === nothing || fown !== :Julia) && return
    f = tn.singletonname; f in (:setproperty!, :setindex!) || return; writes[f] += 1
    ps = Any[Base.unwrap_unionall(m.sig).parameters[first_arg:end]...]; ps = Any[p isa TypeVar ? p.ub : p for p in ps]
    (isempty(ps) || own(ps[1], d)) && return; push!(foreign, m)
    v, ix = f === :setproperty! ? (3, 2:2) : (2, 3:length(ps))
    any(i -> i <= length(ps) && own(ps[i], d), ix) && (global byindex += 1; return)
    v <= length(ps) && own(ps[v], d) && push!(rows, m)
end
println("SUM methods of packages ", n, "; that write: setproperty! ", writes[:setproperty!], ", setindex! ", writes[:setindex!], "; into another owner's type because of the value ", length(rows), "; because of the index ", byindex)
for m in rows; println("ROW ", m.module, "\t", m.sig); end
println("SUM of the writes, into a type that is not the definer's: ", length(foreign)); for m in first(foreign, 25); println("FOREIGN ", m.module, "\t", m.sig); end

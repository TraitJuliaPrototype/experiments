# own: which arguments make a method of one of Julia's functions its package's own, over upstream's packages (plain v1.13.2).
#   julia --project=<env> census-args.jl Pkg1,Pkg2,...
# Per function: the methods of packages that own something in their signature (traits 12.2), and for each choice of the arguments
# that count, how many of them would be a pirate's. A tuple type at a counted argument is Julia's alone (`Tuple{Mine}` is not mine).
src = read("/p/projects/coen/julia-trait-bound/experiments/implementation/big/census.jl", String)
include_string(Main, src[1:prevind(src, findfirst("const HAS_SETS", src)[1])], "census.jl")
upper(@nospecialize t) = (while t isa TypeVar; t = t.ub; end; t)
function owners!(s, @nospecialize(T), tup)
    if T isa Union; owners!(s, T.a, tup); owners!(s, T.b, tup)
    elseif T isa UnionAll; owners!(s, T.var.ub, tup); owners!(s, T.body, tup)
    elseif T isa Core.TypeofVararg; isdefined(T, :T) && owners!(s, T.T, tup)
    elseif T isa DataType
        push!(s, owner(T.name.module))
        tup && T <: Tuple && return s
        for p in T.parameters; owners!(s, p isa Type || p isa TypeVar || p isa Core.TypeofVararg ? p : typeof(p), tup); end
    elseif T isa TypeVar; owners!(s, T.ub, tup)
    end
    return s
end
function arms!(o, @nospecialize(p)); u = Base.unwrap_unionall(upper(p)); u isa Union ? (arms!(o, u.a); arms!(o, u.b)) : push!(o, p); o; end
owns(d, @nospecialize(p), tup) = all(q -> d in owners!(Set{Any}(), q, tup), arms!(Any[], p))
fs = Any[setproperty!, setindex!, getproperty, getindex, iterate, Base.indexed_iterate, length, convert, push!, append!,
         propertynames, first, last, pop!, haskey, get, get!, size, axes, isempty, keys, values, pairs, eachindex, lastindex,
         firstindex, similar, copy, sum, any, all, in, map, collect, eltype, hash, isless, isequal, ==, zero, one, promote_rule, show, print, string,
         Base.Generator, copyto!, view, pushfirst!, insert!, popfirst!, delete!, deleteat!, empty!, resize!, fill!, vcat, reverse, sort, sort!, identity, zeros, ones, checkbounds, unsafe_load, Base.IteratorSize, Base.IteratorEltype, Base.broadcastable]
short(x, n) = first(replace(string(x), r"\s+" => " "), n)
# the choices: bit i the (i+1)th argument of the call, the last for it and every later one
choices = ["first" => 0x01, "second" => 0x02, "first two" => 0x03, "all but second" => 0xfd]
counted(mask, i) = (mask >> min(i - 1, 7)) & 0x01 == 0x01
println("FN\tpackage methods\towned now\t", join(first.(choices), "\t"), "\tof these by a tuple alone (first)")
tot = Ref(0)
for f in fs
    ex = Dict(n => String[] for n in first.(choices)); n = 0; own = 0; lost = Dict(n => 0 for n in first.(choices)); tupl = 0
    for m in methods(f)
        d = owner(m.module); d in (:Julia, :Main) && continue
        n += 1; ps = Base.unwrap_unionall(m.sig).parameters
        owns(d, ps[1], false) && (own += 1; continue)
        nonempty(i) = !(ps[i] isa Core.TypeofVararg && !(isdefined(ps[i], :N) && ps[i].N isa Int && ps[i].N > 0))
        any(i -> nonempty(i) && owns(d, ps[i], false), 2:length(ps)) || continue      # a pirate's already
        own += 1
        for (name, mask) in choices
            any(i -> nonempty(i) && counted(mask, i - 1) && owns(d, ps[i], true), 2:length(ps)) && continue
            lost[name] += 1; length(ex[name]) < 400 && push!(ex[name], string(d, ": ", short(m.sig, 170)))
            name == "first" && any(i -> counted(mask, i - 1) && owns(d, ps[i], false), 2:length(ps)) && (tupl += 1)
        end
    end
    tot[] += n
    println("FN\t", f, "\t", n, "\t", own, "\t", join([lost[c] for c in first.(choices)], "\t"), "\t", tupl)
    for (c, _) in choices; for e in ex[c][1:min(end, c == "first" ? 40 : 8)]; println("   ", c, "\t", e); end; end
end
n = Ref(0); Base.visit(Core.methodtable) do m; m isa Method && owner(m.module) !== :Julia && (n[] += 1); end
println("SUM methods of packages ", n[], ", of these functions ", tot[])

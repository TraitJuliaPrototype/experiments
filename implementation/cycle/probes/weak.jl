# weak.jl [module]: the direct calls of the compiler's own kept code at a signature that a package's method can meet (a function of Base at a type that is not the compiler's, not
# concrete), with the number of the compiler's codes that end with the caller. What a load can end, whatever package it is.
const Cm = Base.Compiler
incomp(m::Module) = (while true; m === Cm && return true; p = parentmodule(m); p === m && return false; m = p; end)
function instances()
    out = Core.CodeInstance[]
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m); mi isa Core.MethodInstance && isdefined(mi, :cache) || continue; ci = mi.cache
            while true; ci.owner === nothing && ci.max_world == typemax(UInt) && push!(out, ci); isdefined(ci, :next) || break; ci = ci.next; end; end
    end
    return out
end
const all = instances()
mi(ci) = Cm.get_ci_mi(ci)
# reverse edges, by instance (as the runtime's backedges)
const rev = IdDict{Any,Vector{Any}}()
for c in all, e in c.edges; t = e isa Core.CodeInstance ? mi(e) : e; t isa Core.MethodInstance && push!(get!(() -> Any[], rev, t), (c, e)); end
function up(c0)
    seen = IdDict{Any,Bool}(c0 => true); q = Any[c0]
    while !isempty(q); c = pop!(q); m = mi(c); for (d, e) in get(rev, m, ()); (e === m || e === c) || continue; haskey(seen, d) && continue; seen[d] = true; push!(q, d); end; end
    return count(c -> incomp(mi(c).def.module), keys(seen))
end
open_type(@nospecialize p) = (u = Base.unwrap_unionall(p); !(Base.isdispatchelem(p)) && !(u isa DataType && incomp(u.name.module)) && p !== Any && !(u isa DataType && u.name === Type.body.name) && !(u isa Union) && !Base.isvarargtype(u))
short(x, n = 210) = first(replace(string(x), r"\s+" => " "), n)
rows = Dict{String,Any}()
for c in all; m = mi(c).def; incomp(m.module) || continue
    for e in c.edges; t = e isa Core.CodeInstance ? mi(e) : e; t isa Core.MethodInstance || continue; t.def isa Method || continue
        u = Base.unwrap_unionall(t.specTypes); u isa DataType || continue; any(open_type, u.parameters[2:end]) || continue; incomp(t.def.module) && (f = u.parameters[1]; !(f <: Type)) && continue
        push!(get!(() -> Any[], rows, short(t.specTypes)), c); end; end
memo = IdDict{Any,Int}(); n(c) = get!(() -> up(c), memo, c)
for (s, cs) in sort!(collect(rows); by = r -> maximum(n, r[2]), rev = true); m = argmax(n, cs); println("WEAK\t", n(m), "\t", s, "\t<- ", length(cs), " callers, ", short(mi(m).specTypes, 160)); end
println("SUM the compiler's codes ", count(c -> incomp(mi(c).def.module), all), ", open calls ", length(rows))

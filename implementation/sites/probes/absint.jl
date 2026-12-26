# absint.jl: the image's code of the compiler that is made for an interpreter of unknown type (`::AbstractInterpreter`), and the entries: the calls that lead into it
# from code that does not have one. SHOW=<n> entries.
const Cm = Base.Compiler
inside(m) = (while true; m === Cm && return true; p = parentmodule(m); p === m && return false; m = p; end)
const all_ = Core.CodeInstance[]
Base.visit(Core.methodtable) do m; m isa Method && inside(m.module) || return
    for mi in Base.specializations(m); mi isa Core.MethodInstance && isdefined(mi, :cache) || continue; c = mi.cache
        while true; c.owner === nothing && push!(all_, c); isdefined(c, :next) || break; c = c.next; end; end; end
sig(x) = x isa Core.CodeInstance ? Cm.get_ci_mi(x).specTypes : x isa Core.MethodInstance ? x.specTypes : nothing
isabs(@nospecialize s) = s isa DataType && any(p -> p isa Type && p !== Any && (p === Cm.AbstractInterpreter || (p isa DataType && p.name.name === :InliningState) || (p isa UnionAll)), s.parameters) && occursin("AbstractInterpreter", string(s)) 
short(x, n = 170) = first(replace(string(x), r"\s+" => " ", "Compiler." => ""), n)
ab = [c for c in all_ if isabs(sig(c))]
sz(c) = (i = c.inferred; i isa String ? sizeof(i) : 0)
println("COMPILER ", length(all_), " pieces, ", count(c -> c.invoke != C_NULL, all_), " run; at an unknown interpreter ", length(ab), ", ", count(c -> c.invoke != C_NULL, ab), " run")
d = Dict{String,Set{String}}()
for c in all_; s = sig(c); isabs(s) && continue; isdefined(c, :edges) || continue
    for e in c.edges; t = sig(e); t !== nothing && isabs(t) && push!(get!(d, short(t), Set{String}()), short(s)); end; end
println("ENTRIES ", length(d))
for (t, ss) in first(sort!(collect(d); by = x -> -length(x[2])), parse(Int, get(ENV, "SHOW", "60"))); println("INTO ", t); for s in first(sort!(collect(ss)), 4); println("      from ", s); end; end

# scc.jl ports|comp [entries at most] : half 2's other count. After a check that starts from nothing: in the code an entry reaches, is there a method that reaches another instance of
# itself, at types that hold every definition of the first (so a recursion by the rule), and more complex (`grown`) or only other (`other`)? There a kept result can hide a limit.
using TraitWorld
const TW = TraitWorld; ARGS_ = copy(ARGS); const SET = ARGS_[1]; const CC = Base.Compiler
src = read(joinpath(@__DIR__, "orders.jl"), String); empty!(ARGS); append!(ARGS, [SET, "check", "1", get(ARGS_, 2, "300")])
include_string(Main, replace(src, r"\nmain\(\)\s*$" => "\n", "const TW = let" => "const TW_ = let", "TW === nothing ? nothing : TW." => "TraitWorld.", "@__DIR__" => repr(@__DIR__), "const CC = Base.Compiler" => ""))
callees(ci) = (isdefined(ci, :edges) ? (e isa Core.CodeInstance ? CC.get_ci_mi(e) : e for e in ci.edges if e isa Core.CodeInstance || e isa Core.MethodInstance) : ())
function sccs(g)           # Tarjan's, over methods; the component of each
    index = IdDict{Any,Int}(); low = IdDict{Any,Int}(); on = IdSet{Any}(); st = Any[]; comp = IdDict{Any,Int}(); n = Ref(0); nc = Ref(0)
    function go(v)
        index[v] = low[v] = (n[] += 1); push!(st, v); push!(on, v)
        for w in g[v]; if !haskey(index, w); go(w); low[v] = min(low[v], low[w]); elseif w in on; low[v] = min(low[v], index[w]); end; end
        if low[v] == index[v]; nc[] += 1; while true; w = pop!(st); delete!(on, w); comp[w] = nc[]; w === v && break; end; end
    end
    for v in keys(g); haskey(index, v) || go(v); end; comp
end
function pairs_(codes)
    mis = unique(Any[CC.get_ci_mi(ci) for ci in codes]); g = IdDict{Any,IdSet{Any}}(); ig = IdDict{Any,Vector{Any}}()
    for ci in codes; a = CC.get_ci_mi(ci); s = get!(IdSet{Any}, g, a.def); l = get!(() -> Any[], ig, a); for b in callees(ci); b.def isa Method || continue; push!(s, b.def); get!(IdSet{Any}, g, b.def); push!(l, b); end; end
    comp = sccs(g); size_ = IdDict{Any,Int}(); for (m, c) in comp; size_[c] = get(size_, c, 0) + 1; end
    by = IdDict{Any,Vector{Any}}(); for mi in mis; push!(get!(() -> Any[], by, mi.def), mi); end
    grown = Any[]; other = Any[]
    for (m, l) in by
        length(l) > 1 && (size_[comp[m]] > 1 || m in g[m]) || continue
        for a in l
            seen = IdSet{Any}(); w = Any[a]; reach = Any[]           # (what `a` reaches inside its component)
            while !isempty(w); x = pop!(w); for y in get(ig, x, ()); comp[y.def] == comp[m] && !(y in seen) && (push!(seen, y); push!(w, y); y.def === m && y !== a && push!(reach, y)); end; end
            for d in reach
                CC.lacks_definition(d.specTypes, a.specTypes) && continue
                n = length(Base.unwrap_unionall(a.specTypes).parameters) + 1
                push!(CC.limit_type_size(d.specTypes, a.specTypes, a.specTypes, 3, n) !== d.specTypes ? grown : other, (a, d))
            end
        end
    end
    grown, other
end
es = entries(); world = Base.get_world_counter(); ng = no = nl = 0; tt = tl = 0.0; ex = Dict{String,Int}(); lim = sz = 0
for mi in es
    k = get(TW._CHECKS_KEPT, TW._build_base(), nothing); k === nothing || (CC.closed_drop!(k, Base.get_world_counter()); delete!(TW._CHECKS_KEPT, TW._build_base()))
    TW.fully_typed_by_type(mi.specTypes); keep = get(TW._CHECKS_KEPT, TW._build_base(), nothing); keep === nothing && continue
    codes = TW._reached_codes(keep, mi, Base.get_world_counter()); t = @elapsed (g, o) = pairs_(codes); global tt += t; global lim += keep.limited; global tl += @elapsed(global nl += TW._recursion_grows(codes)); global sz = max(sz, length(codes))
    global ng += !isempty(g); global no += !isempty(o)
    for (a, d) in g; s = string("GROWN ", a.def.module, ".", a.def.name, "  ", first(string(a.specTypes), 200), "  ->  ", first(string(d.specTypes), 200)); ex[s] = get(ex, s, 0) + 1; end
    for (a, d) in o; s = string("other ", a.def.module, ".", a.def.name, "  ", first(string(a.specTypes), 200), "  ->  ", first(string(d.specTypes), 200)); ex[s] = get(ex, s, 0) + 1; end
end
println("SCC ", SET, " entries ", length(es), " with a grown pair ", ng, ", with another pair ", no, "; limited ", lim, "; by the library's test ", nl, ", ", round(1000tl / length(es); digits = 2), " ms an entry, the largest of ", sz, " codes")
for (s, n) in sort!(collect(ex); by = x -> -x[2]); println(n, "x ", s); end

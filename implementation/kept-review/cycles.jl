# cycles.jl: how much of the kept code lies in cycles of methods. The builder's program over Keeps, and one of Base's printing, sorting and dictionaries
include(joinpath(ENV["K"], "cases.jl"))
wide(args::Vector{String}) = (d = Dict{String,Vector{Float64}}(); for a in args; push!(get!(() -> Float64[], d, a), parse(Float64, a)); end; for k in sort!(collect(keys(d))); println(Core.stdout, k, " ", sum(d[k]), " ", string(d[k]), " ", join(map(string, d[k]), ",")); end; println(repr(1.5), split("a b"), (1, "a")); 0)
function count_cycles()
    kept = Core.CodeInstance[]; each_code(ci -> ci.owner === TW._BUILD_BASE && ci.max_world == typemax(UInt) && push!(kept, ci))
    ms = unique(Method[CC.get_ci_mi(c).def for c in kept]); id = IdDict{Any,Int}(m => i for (i, m) in enumerate(ms)); g = [Set{Int}() for _ in ms]
    edges(c) = Method[(e isa Core.CodeInstance ? CC.get_ci_mi(e) : e).def for e in c.edges if e isa Core.CodeInstance || e isa Core.MethodInstance]
    for c in kept, m in edges(c); haskey(id, m) && push!(g[id[CC.get_ci_mi(c).def]], id[m]); end
    # Tarjan
    n = length(ms); idx = zeros(Int, n); low = zeros(Int, n); on = falses(n); st = Int[]; comp = zeros(Int, n); k = Ref(0); nc = Ref(0)
    function go(v); k[] += 1; idx[v] = low[v] = k[]; push!(st, v); on[v] = true
        for w in g[v]; idx[w] == 0 ? (go(w); low[v] = min(low[v], low[w])) : on[w] && (low[v] = min(low[v], idx[w])); end
        if low[v] == idx[v]; nc[] += 1; while true; w = pop!(st); on[w] = false; comp[w] = nc[]; w == v && break; end; end; end
    foreach(v -> idx[v] == 0 && go(v), 1:n)
    size_ = Dict{Int,Int}(); foreach(c -> size_[c] = get(size_, c, 0) + 1, comp)
    cyc(v) = size_[comp[v]] > 1 || v in g[v]
    above = [cyc(v) for v in 1:n]; changed = true
    while changed; changed = false; for v in 1:n; above[v] || any(w -> above[w], g[v]) && (above[v] = changed = true); end; end
    # a cycle with a call at a constant of one of its own methods: an answer that is given or not by where the cycle is entered
    uncached(e) = e isa Core.CodeInstance && ccall(:jl_mi_cache_has_ci, Cint, (Any, Any), CC.get_ci_mi(e), e) == 0
    bad = Set{Int}(); for c in kept; v = id[CC.get_ci_mi(c).def]; cyc(v) || continue; for e in c.edges; uncached(e) && haskey(id, CC.get_ci_mi(e).def) && comp[id[CC.get_ci_mi(e).def]] == comp[v] && push!(bad, comp[v]); end; end
    aboveb = [comp[v] in bad for v in 1:n]; changed = true
    while changed; changed = false; for v in 1:n; aboveb[v] || any(w -> aboveb[w], g[v]) && (aboveb[v] = changed = true); end; end
    num(p) = count(c -> p(id[CC.get_ci_mi(c).def]), kept)
    println("kept ", length(kept), " instances of ", n, " methods; in a cycle ", num(cyc), "; in or above one ", num(v -> above[v]), "; largest cycle ", maximum(values(size_)), " methods; in a cycle with a call of its own at a constant ", num(v -> comp[v] in bad), ", in or above ", num(v -> aboveb[v]))
end
for f in (main, wide); TW._drop_kept_checks!(); println(f, " ", verdict(f)[1]); Base.invokelatest(count_cycles); end
flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)

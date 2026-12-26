# the pairs "no member" that kept code rests on: how many, on how many pieces of code, and on how many of these an insertion or a load recorded one (their own edges do not name it as compiled).
# Direction A (an insertion ends each call that a membership could make its method's) ends every piece that direction B records a pair on.
const N0 = Ref(0)
function pairs_held()
    be = Core.methodtable.backedges; tn = typeof(Core.implements).name; l = nothing
    for i in 1:2:length(be); isassigned(be, i) && be[i] === tn && (l = be[i+1]); end
    l === nothing && return Dict{Any,Vector{Any}}()
    d = IdDict{Any,Vector{Any}}(); for i in 1:2:length(l); push!(get!(() -> Any[], d, l[i+1]), l[i]); end; d
end
bytes(d) = 16 * sum(length, values(d); init = 0)
function show_pairs(tag)
    d = pairs_held(); live = count(ci -> ci.max_world == typemax(UInt), keys(d)); late = 0; lateci = 0; own = Dict{Symbol,Int}()
    for (ci, sigs) in d; e = ci.edges; k = count(s -> !any(i -> e[i] === Core.methodtable && e[i-1] == s, 2:length(e)), sigs); late += k; if k > 0; lateci += 1; m = nameof(Base.moduleroot(ci.def isa Core.ABIOverride ? ci.def.def.def.module : ci.def.def.module)); own[m] = get(own, m, 0) + 1; end; end
    println("PAIRS\t$tag\tpairs $(sum(length, values(d); init = 0)) on $(length(d)) pieces ($live in force), $(bytes(d)) bytes\trecorded by an insertion: $late on $lateci pieces\t", join(["$k $v" for (k, v) in sort(collect(own); by = x -> -x[2])[1:min(end, 8)]], ", "))
end

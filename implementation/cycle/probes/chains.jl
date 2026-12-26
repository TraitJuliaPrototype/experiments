# how many entries the two table lookups of a dispatch pass over, for the two calls that `map` over a Vector{Any} looks up by type under `all` (`getindex` of a tuple), and the mean over the types that are in Tuple's table.
# Both tables use open addressing: a chain is as long as the entries that lie before the place found (a type) or before the first empty place (the leaf cache, where these calls miss).
include(ARGS[1]); w_map_any()
const T = [Tuple{typeof(getindex), Tuple{X, Int}, Int} for X in (Int, Float64)]
function chain_type(t)
    c = Core.typename(Tuple).cache; n = length(c); i = Int(t.hash % UInt32) & (n - 1); k = 1
    while c[i + 1] !== t; c[i + 1] === nothing && return -k; i = (i + 1) & (n - 1); k += 1; k > n && return 0; end
    return k
end
function chain_leaf(t)
    m = getfield(Core.methodtable.cache, :leafcache)::Memory{Any}; n = length(m) ÷ 2; i = Int(objectid(t) % UInt32) & (n - 1); k = 1
    while isassigned(m, 2i + 1); m[2i + 1] === t && return k; i = (i + 1) & (n - 1); k += 1; k > n && return 0; end
    return -k      # not in it: the entries passed over, with the empty one
end
c = Core.typename(Tuple).cache; m = getfield(Core.methodtable.cache, :leafcache)
in_ = Any[x for x in c if x !== nothing]; l = [chain_type(t) for t in in_]
println("Tuple's table: ", length(c), " places, ", length(in_), " used, mean chain ", round(sum(abs, l) / length(l); digits = 1), "; the leaf cache: ", length(m) ÷ 2, " places, ", count(i -> isassigned(m, i), 1:2:length(m)), " used")
for t in T; println(t, ": in Tuple's table after ", chain_type(t), ", in the leaf cache after ", chain_leaf(t), " (negative: not there)"); end

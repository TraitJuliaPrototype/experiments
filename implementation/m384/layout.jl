# The debug walk of the instances' lists: every method's list (`specializations`) against the layout Julia's own
# insertion relies on (gf.c, `jl_specializations_get_linfo_`) and against its index (`speckeyset`).
#   - a list is: the instances whose type has a hash, at the front; at least one empty place; those whose type has
#     none, at the back. No other empty places inside the two parts;
#   - the index names exactly the front;
#   - each instance is found by a lookup at its own type, and the lookup gives that instance.
#     include("layout.jl"); Layout.walk("a label")
module Layout
hashof(mi) = (Base.unwrap_unionall(mi.specTypes)::DataType).hash
lookup(m, T) = ccall(:jl_specializations_lookup, Any, (Any, Any), m, T)
isbuiltin(m) = isdefined(m, :unspecialized) && !isdefined(m, :source) && !isdefined(m, :generator)
# the faults of one method's list (`list` and `index` are read once, before the lookups)
function faults(m::Method; lookups = true)
    out = String[]
    isdefined(m, :specializations) || return out
    s = m.specializations
    if s isa Core.MethodInstance
        lookups && !isbuiltin(m) && lookup(m, s.specTypes) !== s && push!(out, "the single instance is not found")
        return out
    end
    s === Core.svec() && return out
    n = length(s)
    n == 0 && return ["an empty list that is not Julia's own"]
    k = something(findfirst(i -> s[i] === nothing, 1:n), n + 1) - 1          # the front
    b = something(findlast(i -> s[i] === nothing, 1:n), 0) + 1               # where the back begins
    k == n && push!(out, "no empty place")
    k == n || any(i -> s[i] !== nothing, k+1:b-1) && push!(out, "an instance between empty places")
    front = 1:k; back = k == n ? (1:0) : (b:n)
    any(i -> hashof(s[i]) == 0, front) && push!(out, "an instance with no hash at the front")
    any(i -> hashof(s[i]) != 0, back) && push!(out, "an instance with a hash at the back")
    idx = sort!(Int[Int(x) for x in m.speckeyset if x != 0])
    any(i -> i > n || s[i] === nothing, idx) && push!(out, "the index names an empty place")
    issubset(front, idx) || push!(out, "the index misses an instance at the front")
    any(i -> i <= n && s[i] !== nothing && hashof(s[i]) == 0, idx) && push!(out, "the index names an instance with no hash")
    allunique(idx) || push!(out, "the index names a place twice")
    if lookups && !isbuiltin(m)
        miss = count(i -> s[i] !== nothing && lookup(m, s[i].specTypes) !== s[i], 1:n)
        miss == 0 || push!(out, "an instance that a lookup does not find")
    end
    return out
end
function walk(label; lookups = true, show = 8, io = stdout)
    n = 0; nl = 0; bad = Pair{Method,Vector{String}}[]
    Base.visit(Core.methodtable) do m
        m isa Method || return
        n += 1
        isdefined(m, :specializations) && m.specializations isa Core.SimpleVector && (nl += 1)
        f = faults(m; lookups); isempty(f) || push!(bad, m => f)
    end
    kinds = Dict{String,Int}()
    for (_, f) in bad, x in f; kinds[x] = get(kinds, x, 0) + 1; end
    println(io, label, ": ", n, " methods, ", nl, " with a list, ", length(bad), " with a fault")
    for k in sort!(collect(keys(kinds))); println(io, "    ", k, ": ", kinds[k]); end
    for (m, f) in first(bad, show); println(io, "      ", m.module, ".", m.name, " ", basename(string(m.file)), ":", m.line, ": ", join(f, "; ")); end
    return bad
end
end

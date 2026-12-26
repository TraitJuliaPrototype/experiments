# the method cache's entries of the callees that miss the call site's cache: signature, simple signature, guards, flags
function walk(f, x, seen = Base.IdSet{Any}())
    (x === nothing || x in seen) && return; 
    if x isa Core.TypeMapEntry
        while x isa Core.TypeMapEntry; f(x); x = isdefined(x, :next) ? x.next : nothing; end
    elseif x isa Core.TypeMapLevel
        push!(seen, x)
        for k in (:arg1, :targ, :name1, :tname, :list, :any); isdefined(x, k) && walk(f, getfield(x, k), seen); end
    elseif x isa Memory
        push!(seen, x)
        for i in eachindex(x); isassigned(x, i) && walk(f, x[i], seen); end
    end
end
xs = Any[1, 2.0, "a", (1, 2), (1.0, "b"), [1]]
g(xs) = (s = 0; for x in xs; y = (s, x); s += length(string(Base.inferencebarrier(getindex)(y, 1))); end; s)
g(xs); h(x) = Base.inferencebarrier(getproperty)(x, :a); h((; a = 1)); k = Base.inferencebarrier; k(hasfield)(Pair{Int, Int}, :first); k(Base.fieldindex)(Pair{Int, Int}, :first, false); k(Base.fieldindex)(Pair{Int, Int}, :first)
k(===)(1, 2); k(getfield)((1, 2), 1); k(Pair)(1, "a"); k(maximum)([1, 2]); k(==)("a", 1); k(Base.vect)(1, 2)
want = (getindex, getproperty, hasfield, Base.fieldindex, ===, getfield, ==, any, maximum, mapreduce, length, iterate, Base.vect, Core.Compiler.widenconst)
walk(Core.methodtable.cache.cache) do e
    s = Base.unwrap_unionall(e.sig).parameters
    (isempty(s) || !(any(f -> s[1] === Core.Typeof(f), want) || (length(s) > 1 && s[1] <: Type{<:Pair}))) && return
    e.isleafsig && e.simplesig === nothing && isempty(e.guardsigs) && return
    println(e.va ? "va " : "   ", e.issimplesig ? "simple " : "       ", "guards ", length(e.guardsigs), "\t", e.sig, "\tsimplesig ", e.simplesig, isempty(e.guardsigs) ? "" : "\t e.g. $(e.guardsigs[1])")
end

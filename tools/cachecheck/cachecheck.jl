# cachecheck: the dispatch cache entries that answer a method which is no longer the one dispatch selects at the entry's
# signature (the pattern of compiler C-186: an entry at a set, made before a type joins the set with a method of its
# own, keeps answering the set's method). For each live entry of Julia's method cache (`Core.methodtable.cache`), the
# methods matching its signature in the latest world, most specific first: an entry is stale where the first is not the
# entry's method and no guard signature of the entry excludes it.
#     include("cachecheck.jl"); cachecheck(; io = stdout, verbose = true)  ->  (entries = n, stale = k)
function _cc_visit(f, x)
    x === nothing && return
    if x isa Core.TypeMapEntry
        while x !== nothing
            f(x); x = x.next
        end
    elseif x isa Core.TypeMapLevel
        for fld in (:targ, :arg1, :tname, :name1)
            m = getfield(x, fld)
            m === nothing && continue
            for i in 2:2:length(m)
                isassigned(m, i) || continue
                e = m[i]
                if e isa Memory{Any}
                    for j in 2:2:length(e)
                        isassigned(e, j) && _cc_visit(f, e[j])
                    end
                else
                    _cc_visit(f, e)
                end
            end
        end
        _cc_visit(f, x.list); _cc_visit(f, x.any)
    end
    nothing
end
# the lookup's fast stop off while the check asks (a fast path left set would answer for itself in the check's own
# lookup); a build without the switch (`jl_set_dispatch_fast_stop`) is asked as it is: -1
_cc_fast_stop(on::Integer) = try
    Int(ccall(:jl_set_dispatch_fast_stop, Cint, (Cint,), on))
catch
    -1
end
function cachecheck(; io = stdout, verbose = true)
    last = _cc_fast_stop(0)
    try
        return _cachecheck(io, verbose)
    finally
        last >= 0 && _cc_fast_stop(last)
    end
end
function _cachecheck(io, verbose)
    w = Base.get_world_counter()
    n = Ref(0); bad = Ref(0)
    _cc_visit(Core.methodtable.cache.cache) do e
        e.max_world == typemax(UInt) || return
        mi = e.func
        mi isa Core.MethodInstance || return
        mi.def isa Method || return
        ms = Base._methods_by_ftype(e.sig, -1, w)
        (ms === nothing || isempty(ms)) && return
        n[] += 1
        top = ms[1].method
        top === mi.def && return
        # a guard signature that holds the meeting of the entry's signature with the more specific method excludes it
        meet = typeintersect(e.sig, top.sig)
        any(g -> meet <: g, e.guardsigs) && return
        bad[] += 1
        verbose && println(io, "  stale: ", e.sig, " answers ", mi.def, "; the latest world selects ", top)
    end
    return (entries = n[], stale = bad[])
end

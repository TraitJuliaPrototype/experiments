using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct Place; g::Grow; end
function entries(tag)
    out = String[]
    vis(e::Core.TypeMapEntry) = (while e !== nothing; occursin("Place", string(e.sig)) && push!(out, string(e.sig, " [", e.min_world, ":", e.max_world == typemax(UInt) ? "∞" : string(e.max_world), "]")); e = e.next; end)
    function vis(m::Core.TypeMapLevel)
        for fld in (:targ, :arg1, :tname, :name1)
            mm = getfield(m, fld); mm === nothing && continue
            for i in 2:2:length(mm); isassigned(mm, i) || continue; x = mm[i]
                if x isa Memory{Any}; for j in 2:2:length(x); isassigned(x, j) && vis(x[j]); end; else vis(x); end
            end
        end
        m.list !== nothing && vis(m.list); m.any !== nothing && vis(m.any)
    end
    vis(::Any) = nothing
    mc = Core.methodtable.cache
    vis(mc.cache)
    lc = mc.leafcache
    for i in 2:2:length(lc); isassigned(lc, i) && vis(lc[i]); end
    println(tag, ": world ", Base.get_world_counter(), " entries ", out)
end
entries("start")
pl(n) = Place(FW(n))
code_typed(pl, (Int,))   # the check runs and fails
entries("after code_typed")
pl2(n) = Place(FW(n))
Base.return_types(pl2, (Int,))
entries("after return_types(pl2)")
r = try repr(pl2(3)) catch e; "raised " * first(sprint(showerror, e), 120) end
println("pl2(3): ", r)
entries("after pl2(3)")

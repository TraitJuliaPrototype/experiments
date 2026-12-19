# fc1, E-611 (F4): n113's outer entry in two orders: does inference make a constant's frame for outer's call of c1?
const CC = Base.Compiler
module G113
function c1(n::Int, v::Vector{Any}, flag::Bool)
    n <= 0 && return 0
    x = flag ? 1 : (abs(v[1])::Int)
    return c2(n - 1, v, true) + x
end
function c2(n::Int, v::Vector{Any}, flag::Bool)
    n <= 0 && return 1
    y = flag ? 2 : (abs(v[1])::Int)
    return c1(n - 1, v, true) + y
end
outer(v::Vector{Any}) = c1(3, v, true)
end
inst(f, T...) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, Base.get_world_counter()))::Core.MethodMatch)
T = (Int, Vector{Any}, Bool)
b, o = inst(G113.c2, T...), inst(G113.outer, Vector{Any})
for (label, mis) in (("[o, b]: b inferred first", [o, b]), ("[b, o]: o inferred first", [b, o]))
    world = Base.get_world_counter()
    keep = CC.ClosedCheck(nothing)
    CC.closed_check(Any[mis...], world, nothing; keep)
    for ci in keep.codes
        r = CC.call_record(ci); r === nothing && continue
        n = r.mi.def.name
        n in (:outer, :c1, :c2) || continue
        println(label, ": ", r.mi, " rettype ", ci.rettype, " effects ", CC.decode_effects(ci.ipo_purity_bits), " cycle ", r.cycle)
        for row in r.rows
            row.flags & CC.CRF_NESTED == 0 || continue
            (row.kind == 1 || row.frames !== nothing) || continue
            println("    pc ", row.pc, " kind ", row.kind, " flags ", string(row.flags; base = 16), " targets ",
                    [t isa CC.CallRecord ? "frame" : string(CC.target_instance(t)) for t in row.targets],
                    " frames ", row.frames === nothing ? 0 : length(row.frames))
        end
    end
    CC.closed_drop!(keep, world)
end

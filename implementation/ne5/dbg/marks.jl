# ne5 debugging: the tripwire's marks on one module (Q1's shape)
using TraitWorld
const B = TraitWorld.Bounds
B.bounds_engine!(false)
module DM
using TraitWorld
@trait_module
export q1
function q1(f::F, n::Int)::Int where {F}
    return f(n) + 1
end
end
orig = B.mark!
cnt = Ref(0)
@eval B function mark!(st::State, sv, rule::Symbol)
    println(stderr, "mark ", rule, " ", typeof(sv), " ", objectid(sv), " pc ", sv isa CC.InferenceState ? sv.currpc : -1)
    sv isa CC.InferenceState || return nothing
    d = get!(() -> Dict{Int,Symbol}(), st.marks, sv)
    pc = sv.currpc
    (rule === :nostandin && haskey(d, pc)) || (d[pc] = rule)
    return nothing
end
@eval B function tripwire!(me::CC.InferenceState, st::State)
    println(stderr, "tripwire ", objectid(me), " ", haskey(st.marks, me), " ", length(st.marks))
end
r = check_bounds(DM)
println(r.verdicts[1].faults)

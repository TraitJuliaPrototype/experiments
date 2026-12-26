# Gate (stage mem, E-989, findings 943, 946; compiler §7.6): a closed build knows each of Julia's builtins that puts a value somewhere, with the argument
# that is stored. The compiler's table (`Compiler.CLOSED_STORES`) and its list of those that keep nothing (`CLOSED_KEEPS`) name every builtin and every intrinsic that takes a
# pointer; and each builtin is called with a marker at every place of the arguments: where a container holds the marker afterwards, the table has the
# builtin, at that argument.
# project: TraitWorld
#     julia n310_storing_builtins.jl
using Test
const CC = Base.Compiler
builtins = Pair{Symbol,Any}[]
for s in names(Core; all = true)
    f = isdefined(Core, s) ? getglobal(Core, s) : nothing
    f isa Core.Builtin && !(f isa Core.IntrinsicFunction) && !any(p -> p.second === f, builtins) && push!(builtins, s => f)
end
intrinsics = [s => getglobal(Core.Intrinsics, s) for s in names(Core.Intrinsics; all = true) if isdefined(Core.Intrinsics, s) && getglobal(Core.Intrinsics, s) isa Core.IntrinsicFunction]
named(f) = haskey(CC.CLOSED_STORES, f) || f in CC.CLOSED_KEEPS

mutable struct Atom; @atomic x::Any; end
mutable struct Plain; x::Any; Plain() = new(); Plain(x) = new(x); end
global slot::Any = nothing
struct Marker; end
const OP = (old, new) -> new
# the builtins that a call with nonsense harms, by name: they define types and bindings, or change what the runtime reads
const NOT_CALLED = Set([:_abstracttype, :_primitivetype, :_structtype, :_setsuper!, :_typebody!, :_equiv_typedef, :_typevar, :_compute_sparams, :_defaultctors, :_import, :_using,
    :declare_global, :declare_const, :_call_in_world_total, :_call_latest, :invoke_in_world, :finalizer, :_apply_iterate, :invoke, :invokelatest])
"The arguments' places at which `f` stores a marker in a container: called with every short list of arguments"
function stores_at(f)
    at = Set{Int}(); old = "old"
    containers = [() -> (c = Atom(old); (Any[c, :x], () -> getfield(c, :x, :monotonic))), () -> (c = Plain(old); (Any[c, :x], () -> getfield(c, :x))),
                  () -> (c = Plain(); (Any[c, :x], () -> isdefined(c, :x) ? getfield(c, :x) : old)),
                  () -> (m = Memory{Any}(undef, 1); m[1] = old; (Any[memoryref(m)], () -> isassigned(m, 1) ? m[1] : old)),
                  () -> (m = Memory{Any}(undef, 1); (Any[memoryref(m)], () -> isassigned(m, 1) ? m[1] : old)),
                  () -> (m = AtomicMemory{Any}(undef, 1); (@atomic m[1] = old); (Any[memoryref(m)], () -> @atomic m[1])),
                  () -> ((global slot = old); (Any[@__MODULE__, :slot], () -> slot)),
                  () -> (u = gensym(); Core.eval(@__MODULE__, :(global $u::Any)); (Any[@__MODULE__, u], () -> invokelatest(isdefinedglobal, @__MODULE__, u) ? invokelatest(getglobal, @__MODULE__, u) : old))]
    # (`memoryrefreplace!` takes five arguments past its memory's, the last a Bool; a global without a value is made for each call, so three)
    for (i, new) in enumerate(containers), n in 1:(i == 8 ? 3 : 4 <= i <= 6 ? 5 : 4), p in Iterators.product(ntuple(k -> k == 5 ? (true,) : (:marker, :old, :op, :monotonic, :not_atomic, true), n)...)
        :marker in p || continue
        c, held = new(); mark = Marker()
        args = Any[c..., (q === :marker ? mark : q === :old ? old : q === :op ? OP : q for q in p)...]
        try; invokelatest(f, args...); catch; end
        held() === mark || continue
        ks = findall(==(:marker), p)
        length(ks) == 1 && push!(at, length(c) + ks[1])
    end
    return at
end

@testset "n310: the storing builtins" begin
    @test isempty([s for (s, f) in builtins if !named(f)])
    @test isempty([s for (s, f) in intrinsics if occursin("pointer", String(s)) && !occursin("fence", String(s)) && !named(f) && !CC.closed_pointer_intrinsic(f)])
    found = 0
    for (s, f) in builtins
        s in NOT_CALLED && continue
        at = stores_at(f); row = get(CC.CLOSED_STORES, f, nothing)
        isempty(at) && continue
        found += 1
        # (the table counts in the statement: the builtin is its first)
        @test (s, row === nothing ? nothing : row[2] - 1) == (s, only(at))
    end
    @test found == 15        # the five kinds of a store, to a field, an element and a global
end
println("n310_storing_builtins: OK")

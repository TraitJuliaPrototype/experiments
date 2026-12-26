# tup.jl (item 5): `enumerate` over a `Vector{Any}`: what the loop's code leaves to dispatch, by the plain policy and by facts, and what each rule by hand gives.   ARGS[1]: code | time
const CC = Base.Compiler
loop(xs) = (s = 0.0; for (i, x) in enumerate(xs); s += i * x; end; s)
step1(e, st) = iterate(e, st)
callname(src, x) = x isa GlobalRef ? string(x.name) : x isa Core.SSAValue ? string("%", x.id) : string(x)
if ARGS[1] == "code"
    interp = isdefined(CC, :ci_policy_facts) && "facts" in ARGS ? CC.NativeInterpreter(Base.get_world_counter(); facts = true) : CC.NativeInterpreter(Base.get_world_counter())
    E = typeof(enumerate(Any[1]))
    for (f, T) in ((loop, Tuple{Vector{Any}}), (iterate, Tuple{E}), (iterate, Tuple{E, Tuple{Int,Int}}), (iterate, Tuple{E, Tuple{Int,Any}}), (Base.indexed_iterate, Tuple{Tuple{Int,Any}, Int}), (iterate, Tuple{Vector{Any}, Int}))
        println("=== ", f, " ", T); for (src, r) in Base.code_typed(f, T; interp, debuginfo = :none); println(r); println(src); end
    end
    exit()
end
best(g) = (Base.invokelatest(g); b = Inf; t0 = time(); while time() - t0 < 1.0; b = min(b, @elapsed Base.invokelatest(g)); end; round(1e3b; digits = 3))
anys = Any[isodd(i) ? i : Float64(i) for i in 1:10_000]
println("as it is ", best(() -> loop(anys)))
# the loop with a copy of `enumerate` whose tuples are read by `getfield`, as a rule for tuples would compile them: inside the iterator, at the loop, both
for (name, rd) in ((:Same, :getindex), (:Inside, :getfield)); @eval begin
    struct $name{I}; itr::I; end
    Base.@propagate_inbounds function Base.iterate(e::$name, state = (1,))
        i, rest = $rd(state, 1), Base.tail(state)
        n = iterate(e.itr, rest...)
        n === nothing && return n
        (i, $rd(n, 1)), (i + 1, $rd(n, 2))
    end end; end
byfield(it) = (s = 0.0; n = iterate(it); while n !== nothing; y = getfield(n, 1); s += getfield(y, 1) * getfield(y, 2); n = iterate(it, getfield(n, 2)); end; s)
asis(it) = (s = 0.0; for (i, x) in it; s += i * x; end; s)
println("the copy as Base has it ", best(() -> asis(Same(anys)))); println("read by field inside ", best(() -> asis(Inside(anys)))); println("read by field at the loop ", best(() -> byfield(Same(anys)))); println("both ", best(() -> byfield(Inside(anys))))
# is Base's `iterate` for this iterator in the image, compiled by facts?  Then a proxy switched on in the session does not reach it.
for m in methods(iterate), mi in Base.specializations(m); occursin("Enumerate{Vector{Any}}", string(mi.specTypes)) && isdefined(mi, :cache) || continue; ci = mi.cache
    while true; println("cached: ", ci.flags & 0x20 != 0 ? "facts " : "plain ", ccall(:jl_object_in_image, Cint, (Any,), ci) != 0 ? "in the image " : "made here ", mi.specTypes, " -> ", ci.rettype); isdefined(ci, :next) || break; ci = ci.next; end; end

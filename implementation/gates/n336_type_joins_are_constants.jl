# n336 (finding 1041; compiler §1.5): Base's type joins are evaluated at compile time by facts too, so keyword arguments of mixed types keep their types.
# An asserted effect does not count in a function that holds a dispatched call: one such call in `typejoin` (or in what it calls) and this fails.
include(joinpath(@__DIR__, "util.jl"))
const CC = Base.Compiler
kws(; k...) = values(k)
mixed(a, b) = kws(; x = a, y = b)
prs(a, b) = pairs((; x = a, y = b))
elt() = eltype(Tuple{Int,Float64})
const I = CC.NativeInterpreter(Base.get_world_counter(); facts = true)
bad = String[]
ok(c, what) = (println(c ? "ok    " : "WRONG ", what); c || push!(bad, what))
ret(f, t) = last(only(Base.code_typed(f, t; interp = I)))
for f in (Base.typejoin, Base.promote_typejoin); ok(CC.is_foldable(Base.infer_effects(f, (Any, Any); interp = I), true), "$f can be evaluated at compile time"); end
ok(CC.is_foldable(Base.infer_effects(Base.typejoin_union_tuple, (DataType,); interp = I), true), "typejoin_union_tuple can be evaluated at compile time")
ok(ret(mixed, (Int, Float64)) === @NamedTuple{x::Int, y::Float64}, "keywords of mixed types keep their types: $(ret(mixed, (Int, Float64)))")
ok(ret(prs, (Int, Float64)) === typeof(prs(1, 2.0)), "their pairs too: $(ret(prs, (Int, Float64)))")
ok(ret(elt, ()) == Type{Real}, "the element type of a mixed tuple is a constant: $(ret(elt, ()))")
# keywords lose their types only where Base's own code is reached by facts: the same rows under the setting `all`
if ccall(:jl_compile_by_facts_all, Cint, ()) == 0
    println("under --compile-by-facts=all:")
    success(pipeline(`$(joinpath(Sys.BINDIR, "julia")) --startup-file=no --compile-by-facts=all $(@__FILE__)`; stdout, stderr)) || push!(bad, "the rows under `all`")
end
isempty(bad) ? println("PASS") : (println("FAIL: ", length(bad)); exit(1))

# w316-review (E-680): typical constant-propagation cases in plain code, inferred on one build: the result type, the
# exception type, the effects and the optimized code's length of each. Run on vanilla, `next` and the fix: a line that
# differs between `next` and the fix is the const-result change's doing.
#     julia --startup-file=no constprop.jl
fib(n) = n < 2 ? n : fib(n - 1) + fib(n - 2)
tsum(t::Tuple{}) = 0
tsum(t::Tuple) = first(t) + tsum(Base.tail(t))
rec(n, x) = n == 0 ? x : rec(n - 1, 2x)
even(n) = n == 0 ? true : odd(n - 1)
odd(n) = n == 0 ? false : even(n - 1)
kw(x; scale = 2) = x * scale
pick(t, i) = t[i]
sel(x, flag) = flag ? x : string(x)
cyc(x, n) = n > 0 ? cyc(x, n - 1) : (n == 0 ? x : nothing)
@noinline thrower(x) = x > 0 ? x : throw(ArgumentError("neg"))

const CASES = [
    ("sin", () -> sin(1.0)),
    ("tuple index", () -> pick((1, 2.0, "a"), 2)),
    ("ntuple", () -> ntuple(i -> i^2, 4)),
    ("Val", () -> Val(3)),
    ("fib", () -> fib(10)),
    ("tsum", () -> tsum((1, 2, 3, 4))),
    ("rec", () -> rec(5, 1.0)),
    ("even/odd", () -> even(10)),
    ("kwarg", () -> kw(3; scale = 4)),
    ("round digits", () -> round(2.567; digits = 1)),
    ("parse", () -> parse(Int, "12")),
    ("string", () -> string(1, "a")),
    ("power", () -> 2^10),
    ("literal_pow", () -> (x = 3.0; x^3)),
    ("sel true", () -> sel(1, true)),
    ("sel false", () -> sel(1, false)),
    ("cyc", () -> cyc(1, 3)),
    ("thrower", () -> thrower(1)),
    ("findfirst", () -> findfirst(==(3), (1, 2, 3))),
    ("getproperty", () -> (a = 1, b = 2.0).b),
    ("sum range", () -> sum(1:10)),
    ("Dict get", () -> get(Dict(:a => 1), :a, 0)),
    ("convert", () -> convert(Float64, 3)),
    ("isa fold", () -> (x = Base.inferencebarrier(1)::Int; x isa Integer ? 1 : 2.0)),
]
for (name, f) in CASES
    rt = Base.return_types(f, ())[1]
    et = Base.infer_exception_type(f, ())
    ef = Base.infer_effects(f, ())
    ci = code_typed(f, (); optimize = true)[1][1]
    println("constprop: ", rpad(name, 14), " | ", rt, " | ", et, " | ", sprint(show, ef), " | ", length(ci.code), " stmts | ", f())
end
println("constprop: ", Base.GIT_VERSION_INFO.commit_short)

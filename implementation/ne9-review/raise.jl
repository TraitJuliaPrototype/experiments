# point 4: why a call raises, at constants. `(1, "a") < (1, 2)` raises a MethodError (`<("a", 2)`), `(0, "a") < (1, 2)` returns: Julia evaluates both.
A[] = raw"""
export lt, lt2, ltd, lte, ltk, neg, both, lts
const TS = Tuple{Int,String}; const TI = Tuple{Int,Int}
lt(a::TS, b::TI) = <(a, b)
lt2(a::TS, b::TI) = lt(a, b)
@noinline ltn(a::TS, b::TI) = <(a, b)
ltd(a::TS, b::TI) = ltn(a, b)
lte(n::Int, a::TS, b::TI) = n < 0 ? factorial(n) : (<(a, b); n)
ltk(a::TS, b::TI; neg::Bool) = neg ? throw(DomainError(a, string("x", b))) : <(a, b)
neg(n::Int) = (n < 0 && throw(DomainError(n, string("n ", n))); n)
both(b::Bool, a::TS, c::TI) = (b ? neg(-1) : 0; <(a, c))
lts(a::Union{TS,TI}, b::TI) = <(a, b)
"""
E1(ex) = "function e(x::Int)::Int\n    $ex\n    return 0\nend"
raising(n, ex; pre = "", call = "e(1)") = c(n, :refuse, pre * "\n" * E1(ex), call)
fine(n, ex; pre = "", call = "e(1)") = c(n, :pass, pre * "\n" * E1(ex), call)
X = "(1, \"a\"), (1, 2)"; Y = "(0, \"a\"), (1, 2)"
for (n, f) in (("direct", "isless"), ("decl", "Base.isless"), ("less", "<"), ("max", "max"), ("min", "min"), ("minmax", "minmax"), ("cmp", "cmp"), ("greater", ">="), ("dep", "lt"), ("dep2", "lt2"), ("depnoinline", "ltd"))
    raising("ev-" * n, "$f($X)"); fine("ev-$n-ok", "$f($Y)")
end
raising("ev-tuple", "maximum((((1, 2)), (1, \"a\")))"); raising("ev-nested", "<((1, (1, \"a\")), (1, (1, 2)))")
raising("ev-own", "o($X)"; pre = "o(a, b) = <(a, b)"); raising("ev-ownasm", "o($X)"; pre = "Base.@assume_effects :foldable o(a::Tuple{Int,String}, b::Tuple{Int,Int}) = <(a, b)")
raising("ev-kw", "ltk($X; neg = false)"); fine("ev-kw-purpose", "x < 0 && ltk($X; neg = true)")
raising("ev-second", "lte(2, $X)"); fine("ev-second-purpose", "x < 0 && lte(-1, $X)")
raising("ev-purposefirst", "x < 0 || both(false, $X)"); fine("ev-purposefirst-ok", "x < 0 && both(true, $X)")
raising("ev-split", "y = x > 0 ? (1, \"a\") : (1, 3); lts(y, (1, 2))"); raising("ev-splitbase", "y = x > 0 ? (1, \"a\") : (1, 3); <(y, (1, 2))")
raising("ev-splitconst", "y = x > 0 ? \"a\" : 3; <((1, y), (1, 2))")
raising("ev-partial", "<((1, string(x)), (1, x))"); fine("ev-partial-ok", "<((0, string(x)), (1, x))"); raising("ev-partialdep", "ltd((1, string(x)), (1, x))")
fine("fact", "x < 0 && factorial(-1)"); fine("neg", "x < 0 && neg(-1)"); fine("sqrt", "x < 0 && sqrt(-1.0)"); fine("div", "x < 0 && div(1, 0)"); fine("parse", "x < 0 && parse(Int, \"a\")"); fine("ratio", "x < 0 && 0 // 0")
fine("inexact", "x < 0 && Int(1.5)"); fine("inexactc", "x < 0 && convert(UInt8, 300)"); fine("only", "x < 0 && only((1, 2))"); fine("firstempty", "x < 0 && first(())"); fine("pow", "x < 0 && 2^(-1)"); fine("error", "x < 0 && error(\"a\", 1)")
raising("sumempty", "sum(())"); raising("maxempty", "maximum(())"); raising("convsym", "convert(Int, (1, \"a\")[2])")
# constants that select a type: the conversion at a field, a keyword's
raising("typed", "convert((Int, String)[1], \"a\")"); fine("typed-ok", "convert((Int, String)[2], \"a\")")
raising("fieldtype", "convert(fieldtype(Tuple{Int,String}, 1), \"a\")"); raising("invoke-ownconst", "invoke(<, Tuple{Tuple,Tuple}, $X)"); raising("invokelatest", "invokelatest(<, $X)")
raising("apply", "<($X...)"[1:0] * "<(($X)...)"); raising("broadcast", "broadcast(<, ((1, \"a\"),), ((1, 2),))"); raising("compose", "(!(<))($X)"); raising("fix", "Base.Fix2(<, (1, 2))((1, \"a\"))")
# a declared function of Julia's at concrete types: the declaration's result, and no raise rule (no constant needed)
raising("declared-types", "isless((string(x),), (x,))"); raising("declared-own", "o(string(x), x)"; pre = "o(a::String, b::Int) = isless((a,), (b,))"); raising("undeclared-types", "(string(x),) < (x,)")

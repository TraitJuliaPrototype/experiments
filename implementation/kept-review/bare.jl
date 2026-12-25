# bare.jl: a cycle whose calls have several matches names its callees by their methods alone (no backedge). An edit under a callee: does what the caller inferred end?
using TraitWorld
const TW = TraitWorld; const STAGE = isdefined(TW, :_KEEP_CHECKS)
const SLOT = Ref{Union{Int,String,Float64}}(1)
low(x) = 1
one(n::Int) = n == 0 ? 0 : two(n - 1, SLOT[]) + 1
two(n::Int, x::Int) = one(n) + low(x)
two(n::Int, x::String) = one(n) + low(x)
two(n::Int, x::Float64) = low(x)
struct Any2; x::Any; end
three(n::Int, x) = n == 0 ? 0 : four(n - 1, x.x) + 1
four(n::Int, x::Int) = three(n, Any2(x)) + low(x)
four(n::Int, x::String) = low(x)
main1(args::Vector{String}) = (println(Core.stdout, one(length(args))); 0)
main2(args::Vector{String}) = (println(Core.stdout, three(length(args), Any2(SLOT[]))); 0)
says(f) = Base.invokelatest() do; r = fully_typed(f, (Vector{String},)); (isfullytyped(r) ? "yes" : "no", length(r.refusals), length(r.raising)); end
none(f) = (TW._drop_kept_checks!(); STAGE && (TW._KEEP_CHECKS[] = false); s = says(f); TW._drop_kept_checks!(); STAGE && (TW._KEEP_CHECKS[] = true); s)
types() = Base.invokelatest(() -> (Base.return_types(one, (Int,)), Base.return_types(three, (Int, Any2))))
for (what, e, back) in (("low at a String refuses", :(low(x::String) = Base.inferencebarrier(1)), :(Base.delete_method(which(low, (String,))))),
                  ("low at a Float64 gives a String", :(low(x::Float64) = "a"), :(Base.delete_method(which(low, (Float64,))))),
                  ("low gives a Float64", :(low(x) = 1.5), :(low(x) = 1)),
                  ("low refuses", :(low(x) = Base.inferencebarrier(1)), :(low(x) = 1)))
    for f in (main1, main2)
        says(f); types(); Core.eval(Main, e); k = says(f); n = none(f); println(k == n ? "same " : "DIFFERENT ", what, " ", f, ": kept ", k, ", from nothing ", n, "; a session's types ", types())
        says(f); Core.eval(Main, back); k = says(f); n = none(f); println("   ", k == n ? "same " : "DIFFERENT ", "undone: kept ", k, ", from nothing ", n)
    end
end
flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)

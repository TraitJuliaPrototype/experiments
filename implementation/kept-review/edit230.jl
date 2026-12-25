# edit230.jl <order>: can a question's order or an edit alone make finding 954's state? x2 … x9 of order230.jl, each with a helper of its own (h2 … h9).
# An order: digits ask at the entry of x<digit>; "h4" defines h4 again, the same; "H4" makes it another (h4(n) = n + 0 with a Float64 branch never taken), "-2" asks as the
# reviews' probes ask "from nothing" (the test switch off): the control. After each question: the kept code that is valid and names an instance of the cycle without valid kept code.
using TraitWorld
const TW = TraitWorld; const CC = Core.Compiler
get(ENV, "ENDS", "") == "1" && Core.eval(TW, :(_reached_codes(keep::CC.ClosedCheck, mi::Core.MethodInstance, world::UInt, interp::CC.AbstractInterpreter) = _reached_codes(keep, mi, world, nothing)))
for k in (1, 2, 3, 4, 7, 9); @eval @noinline $(Symbol(:h, k))(n::Int) = n; end
x1(t, n::Int) = h1(n) == 0 ? string(n) : @noinline x3(t, n - 1)
x2(t, n::Int) = h2(n) == 0 ? 1.0 : x4(t, 0)
x3(t, n::Int) = h3(n) == 0 ? n : length(string(x4(t, n - 1)))
x4(t, n::Int) = n == 0 ? 1 : (h4(n); v = Vector{CC.return_type(x9, Tuple{Tuple{Int}, Int})}(undef, n); isempty(v) ? x7(t, n - 1) : v[1])
x7(t, n::Int) = h7(n) == 0 ? string(n) : @inline x2(1, n - 1)
x9(t, n::Int) = h9(n) == 0 ? 1 : x3(t, n - 1)
take(x) = 1; take(x::String) = Base.inferencebarrier(1) + 1
fs = Dict("1"=>x1, "2"=>x2, "3"=>x3, "4"=>x4, "7"=>x7, "9"=>x9); es = Dict{String,Any}()
for (k, f) in fs; es[k] = @eval $(Symbol(:e, k))(args::Vector{String}) = (n = length(args); $f(n, n); println(Core.stdout, take(x2(length(args), length(args)))); 0); end
const STAGE = isdefined(TW, :_KEEP_CHECKS)
ask(e) = Base.invokelatest(() -> isfullytyped(fully_typed(e, (Vector{String},))) ? "yes" : "no")
none(e) = (TW._drop_kept_checks!(); STAGE && (TW._KEEP_CHECKS[] = false); s = ask(e); TW._drop_kept_checks!(); STAGE && (TW._KEEP_CHECKS[] = true); s)
chain(mi) = (out = Any[]; ci = isdefined(mi, :cache) ? mi.cache : nothing; while ci !== nothing; push!(out, ci); ci = isdefined(ci, :next) ? ci.next : nothing; end; out)
kept(ci) = STAGE && ci.owner === TW._BUILD_BASE; live(ci) = ci.max_world == typemax(UInt)
function rests()
    ms = Set{Any}(m for f in values(fs) for m in methods(f)); out = String[]
    for m in ms, mi in Base.specializations(m), ci in chain(mi)
        kept(ci) && live(ci) || continue
        for e in ci.edges
            t = e isa Core.CodeInstance ? CC.get_ci_mi(e) : e
            t isa Core.MethodInstance && t.def in ms || continue
            any(c -> kept(c) && live(c), chain(t)) && continue
            push!(out, string(m.name, " -> ", t.def.name, e isa Core.CodeInstance ? (e in chain(t) ? (live(e) ? "" : " (ended code)") : " (at constants)") : " (instance)"))
        end
    end
    sort!(unique!(out))
end
TW._drop_kept_checks!(); print("[", join(ARGS, " "), "]")
for a in ARGS
    if a[1] == 'h'; Core.eval(Main, :(@noinline $(Symbol(a))(n::Int) = n))
    elseif a[1] == 'H'; Core.eval(Main, :(@noinline $(Symbol(lowercase(a)))(n::Int) = n + 0))
    else; r = a[1] == '-' ? none(es[a[2:end]]) : ask(es[a]); print(" ", a, "=", r); x = Base.invokelatest(rests); isempty(x) || print(" {", join(x, ", "), "}"); end
end
println(); flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)

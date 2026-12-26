# finding 1009 can crash: the caller's stale code returns where a new caller, inferred anew, knows that the call raises. Wanted: "MethodError"; `next`: "Unreachable reached", signal 4
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Error)
include("../rows.jl"); ev(s) = Core.eval(Main, Meta.parseall(s))
ev(DECLS); ev("gs2(w::FX{Int}, y) = 1"); ev(MEMBERS); ev("warm(FX(3)); @noinline c(h::H) = gs2(h.x, 2); c(H(FX(3)))"); ev("gs2(w::FX, y::Int) = 3")
ev("a() = c(H(FX(3)))"); println(try Base.invokelatest(a) catch e; nameof(typeof(e)) end)

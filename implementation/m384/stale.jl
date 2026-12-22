# A wrong value: a user's function calls `callee` with a tuple that may hold `nothing`, then `callee` is defined again. Its
# loaded instance is the one the caller's code in the image rests on; a list that lost it does not tell the caller.
#     julia --project=env stale.jl [no]      (no: without the user's function)
using Pm384
println("caller(1) = ", Pm384.caller(1))
user(v) = Pm384.callee(v[1])
get(ARGS, 1, "") == "no" || user(Tuple{Union{Int,Nothing},Int}[(nothing, 1)])
@eval Pm384 @noinline callee(x) = 2
v = Base.invokelatest(Pm384.caller, 1)
println("callee defined again: caller(1) = ", v, v == 2 ? "  right" : "  WRONG (2 expected)")

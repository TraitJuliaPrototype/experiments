# Gate for compiler §10.4 (the member hook): a member of a pattern is checked at its first use, also where the code
# that uses it reaches the method at the set through a type that is not concrete. A function whose argument's type is
# hidden from inference (`Base.inferencebarrier`) calls `use88(w)` at the family `W88`; inference resolves `use88`'s
# call of `twice88(::Sized88)` at `W88`, every member of the pattern `W88{P}`, and may fold the result. The first use of
# `W88{Float64}` must still run its check, whose failure the call raises. Found by FT-6b's probe of C-179 (the closures
# case of gate n70 with the argument hidden: `RESULT false false 2`, 8 of 8, on julia f1552a5d90): no check ran.
# The gate installs its own hook. Each case in a child process, one thread.
const SRC = raw"""
using Traits
struct CheckFailed88 <: Exception; T; end
const CALLS = Threads.Atomic{Int}(0)
function hook88(@nospecialize(T), @nospecialize(X))
    if T === W88{Float64}
        Threads.atomic_add!(CALLS, 1)
        throw(CheckFailed88(T))
    end
    return nothing
end
ccall(:jl_set_member_hook, Cvoid, (Any,), hook88)
@trait Sized88
struct W88{P}; x::P; end
sz88(w::W88) = 1
twice88(x::Sized88) = 2 * sz88(x)
@implement Sized88 W88{P} where {P}
use88(w) = twice88(w)
f88() = try use88(W88(Base.inferencebarrier(1.0))) catch e; e end
r = f88()
print("RESULT ", r isa CheckFailed88, " ", repr(r), " hook calls ", CALLS[])
"""
proj = joinpath(dirname(@__DIR__), "..")
out = read(ignorestatus(`$(Base.julia_cmd()) --startup-file=no -t 1 --project=$proj -e $SRC`), String)
m = match(r"RESULT (\w+) (.*)", out)
@assert m !== nothing "the child ran: $out"
@assert m[1] == "true" "the first use of W88{Float64}, reached at the family W88, runs its check and raises its failure: $(m.match)"
println("n88_member_family_check: OK")

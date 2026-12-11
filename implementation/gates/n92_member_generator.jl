# Gate for compiler §10.4, where the hook runs (the review of 2026-12-11, item 2 (c); the review of FT-6c's choices, item
# 1): the hook runs where the task holds no runtime lock, outside a pure callback's restriction on reflection. A generated
# function's generator dispatches at a member of a pattern that no check has seen, and inside it compiles code that rests
# on another such member. The expansion runs inside inference, under its lock: there dispatch notes the member for the
# queue, with the instance whose expansion runs, and the outermost inference drains the queue outside its lock, before
# the code runs. The hook reads the method table (`methods`, reflection a generator may not use itself): both checks
# pass, and their answers are the members' own afterwards. Where the hook ran with reflection refused, the check failed
# for that alone and the failure was kept: the generator raised, and the member's later use raised `ErrorException`.
# A hook that switches tasks there: gate n92b. The gate installs its own hook. (A call at a value typed `Any` is no
# dispatch at the member: the inliner splits it by `isa` at the set and invokes the set's instance, with no check:
# compiler C-190.)
using Traits
const CHECKED92 = Any[]
function hook92(@nospecialize(T), @nospecialize(X))
    isempty(methods(sz92)) && error("no method of sz92")      # reflection, refused inside a generator's expansion
    push!(CHECKED92, T)
    return nothing
end
ccall(:jl_set_member_hook, Cvoid, (Any,), hook92)
@trait Sized92
struct W92{P}; x::P; end
sz92(w::W92) = 1
twice92(x::Sized92) = 2 * sz92(x)
@implement Sized92 W92{P} where {P}
@generated function gen92(::Type{T}) where {T}
    n = Base.invokelatest(twice92, W92(1))          # dispatch at an unchecked member, in the expansion
    m = twice92(W92(1.0))                           # compiled in the expansion: a member noted for the queue
    return :($(n + m))
end
r = try gen92(Int) catch e; e end
@assert r == 4 "the generator's checks pass where they run: $(repr(r))"
@assert W92{Int} in CHECKED92 "the check at dispatch ran: $(CHECKED92)"
r2 = try twice92(W92(1)) catch e; e end
@assert r2 == 2 "the member's answer is its own, not a failure kept from the expansion: $(repr(r2))"
r3 = try twice92(W92(1.0)) catch e; e end
@assert r3 == 2 "the member noted in the expansion: $(repr(r3))"
@assert W92{Float64} in CHECKED92 "its check ran: $(CHECKED92)"
println("n92_member_generator: OK")

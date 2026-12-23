# Gate n203 (finding 391; compiler §10.4): an interrupt that arrives while the runtime infers is thrown when inference is over,
# and leaves the task as it was. The interrupt arrives inside a generated function's generator, which inference runs.
# (a) A failing member's use raises on the interrupted task: its next inference is outermost again and drains the queue.
# (b) After three such interrupts the task still infers (no member needed: plain Julia's order of release).
using Traits
include(joinpath(@__DIR__, "util.jl")); Base.exit_on_sigint(false)
struct Failed203 <: Exception; end
hook203(@nospecialize(T), @nospecialize(X)) = (T === W203{Float64} && throw(Failed203()); nothing)
ccall(:jl_set_member_hook, Cvoid, (Any,), hook203)
@trait Sized203
struct W203{P}; x::P; end
@noinline twice203(x::Sized203) = 2
@implement Sized203 W203{P} where {P}
@noinline use203(p) = twice203(W203(p))
@noinline use203b(p) = twice203(W203(p)) + 1
@generated slow203(::Val{n}) where {n} = (sigint!(); n)
plain203(x) = (s = 0; for i in 1:x; s += i; end; s)
interrupted(() -> slow203(Val(1))) || fails("n203: the interrupt does not reach the call")
r = try; Base.invokelatest(use203, 1.0); catch e; e; end
r isa Failed203 || fails("n203: (a) after an interrupt, a failing member's use gives ", r)
Base.invokelatest(use203b, 1) === 3 || fails("n203: (a) a passing member's use")
for n in 2:3
    interrupted(() -> slow203(Val(n))) || fails("n203: the interrupt ", n, " does not reach the call")
end
Base.invokelatest(plain203, 3) === 6 || fails("n203: (b) a plain call")
rt = [ci.rettype for mi in Base.specializations(only(methods(plain203))) for ci in (isdefined(mi, :cache) ? (mi.cache,) : ())]
Int in rt || fails("n203: (b) after three interrupts the task infers nothing: ", rt)
println("n203_interrupt_in_inference: OK")

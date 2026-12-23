# project: TraitWorld
# Gate (finding 573; stage t561; compiler §4.8): two facts about one value met, `Union{A,B}` and a set that has only `A` today: what a predicate proves of its
# argument, a condition at `ifelse`, a condition passed on, two traits' declared results of one operation. The meet left `B` out and recorded nothing:
# after `@implement Q B` old code read a `B`'s bits as an `A`'s, or raised a TypeError.
#     julia --project=<TraitWorld tree> n243_two_facts_met.jl
using TraitWorld, Test
struct A; v::Int; end; struct B; v::Float64; end; @trait Q; @implement Q A; struct HU; u::Union{A,B}; end
Base.@nospecializeinfer @noinline isq(@nospecialize(x)) = x isa Q
Base.@nospecializeinfer @noinline notq(@nospecialize(x)) = !(x isa Q)
Base.@nospecializeinfer @noinline isq2(@nospecialize(x), @nospecialize(z)) = x isa Q
Base.@nospecializeinfer @noinline notq2(@nospecialize(x), @nospecialize(z)) = !(x isa Q)
Base.@constprop :aggressive @noinline on(c, y) = c ? y.v : 0
const FS = [h -> (y = h.u; Core.ifelse(isq(y), y, A(0)).v), h -> (y = h.u; Core.ifelse(notq(y), A(0), y).v), h -> (y = h.u; isq2(y, y) ? y.v : 0),
            h -> (y = h.u; notq2(y, y) ? 0 : y.v), h -> (y = h.u; on(isq(y), y))]
module Fns; function pk end; end
@trait T1 begin; Fns.pk(x::Self)::Q; end
@trait T2 begin; Fns.pk(x::Self)::Union{A,B}; end
struct S; u::Any; end; struct S0; end; struct Hx; x::Core.All{T1,T2}; end
Fns.pk(::S0) = A(1); @implement T1 S0; @implement T2 S0
op(h) = Fns.pk(h.x).v; @test op(Hx(S0())) === 1
for f in FS; @test Base.invokelatest(f, HU(A(1))) === 1; @test Base.invokelatest(f, HU(B(2.5))) === 0; end
@implement Q B
for f in FS; @test Base.invokelatest(f, HU(B(2.5))) === 2.5; end
Fns.pk(s::S) = (s.u::Union{A,B})::Q; @implement T1 S; @implement T2 S
@test Base.invokelatest(op, Hx(S(B(2.5)))) === 2.5
println("n243: OK")

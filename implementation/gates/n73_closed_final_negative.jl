# Gate (open issue 268; compiler §4.8, §7.6): in a closed build every set's members are final, so `hasmethod`'s
# "no method" at types that name a set folds there. In a session it does not fold (a membership can make a method
# cover the types; gate n44): the closed check (`fully_typed`, the build's rules in a session) must not leave the
# call to `hasmethod` at arguments typed `Any`, which a trimmed build refuses. The case is the box's signature check
# at a member that fails it: a callable box whose signature holds a box of a set (`Dynamic{X}`), given a function
# with no method there (the ODE program with callbacks, its affect function at the condition's signature).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n73_closed_final_negative.jl
using TraitWorld, Test

module N70
using TraitWorld
@trait View begin
    pos(v::View)::Float64
end
struct P; x::Float64; end
pos(p::P) = p.x
@implement View P
const Sig = Tuple{Float64, Dynamic{View}}
cond(t::Float64, v::Dynamic{View}) = t - pos(v)
affect(v::Dynamic{View}) = nothing                   # one argument: no method at `Sig`
met(f) = TraitWorld._callable_met(Callable{Sig, Float64}, f)
neg() = met(affect)                                  # the negative: types that name a set
posi() = met(cond)                                   # the positive
end

# the session: the answers, and the negative left to the run (gate n44 holds why)
@test N70.neg() === false
@test N70.posi() === true
# the closed check: both are decided, no call of `hasmethod` is left
for f in (N70.neg, N70.posi)
    r = TraitWorld.fully_typed(f, ())
    TraitWorld.isfullytyped(r) || foreach(x -> println("REFUSAL ", first(replace(x, "\n" => " "), 300)), r.refusals)
    @test TraitWorld.isfullytyped(r)
    @test isempty(r.refusals)
end
println("n73_closed_final_negative: OK")

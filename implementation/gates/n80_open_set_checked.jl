# Gate (W-192 FT-1, rule 16; traits §14, compiler §2.7, §7.6): a trait with no member yet does not pass code vacuously.
# In a package's check (`fully_typed(…; package = true)`) an operation's call at a set with no member is typed by its
# declared result, and the code after it is checked: the review's P1, `use1(x::X1) = hole(val1(x))` with `hole` a call
# at `Any`, is refused at the box with no member, naming `+(::Any, ::Int)`, and not the operation's call. In a
# program's check (the build's) a set with no member is a "no method" fact, the call raises and the code after it is
# dead: the same entry is fully typed there, in a program with no member. A package's code with no such call is
# fully typed in both modes. Once a member joins, both modes refuse `+`.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n80_open_set_checked.jl
using Test, TraitWorld
module P1
using TraitWorld
@trait_module
export X1, val1, use1, ok1, cb1
@trait X1 begin
    val1(x::X1)::Float64
end
hole(v) = Base.inferencebarrier(v) + 1          # a call at Any: no build resolves it
use1(x::X1) = hole(val1(x))
ok1(x::X1) = val1(x) + 1.0                      # fully typed: the operation's declared result, then a Float64 sum
cb1(f::Callable{Tuple{Float64}, Float64}) = hole(f(1.0))   # a `Callable` with no member: the same rule
end
calls(r) = [s.call for s in r.sites]
names(r, w) = any(c -> occursin(w, c), calls(r))

# a package's check: the code after the operation's call is checked
r = fully_typed(P1.use1, (Dynamic{P1.X1},); package = true)
println("package, use1 at the box, no member: ", isfullytyped(r), " ", calls(r))
@test !isfullytyped(r)
@test names(r, "+") && names(r, "Any")
@test !names(r, "val1")                         # the operation's call is resolved: a build branches over the members
@test isempty(r.nomethods)
r = fully_typed(P1.use1, (P1.X1,); package = true)
println("package, use1 at the set type, no member: ", isfullytyped(r), " ", calls(r))
@test !isfullytyped(r) && names(r, "+") && !names(r, "val1")
r = fully_typed(P1.ok1, (Dynamic{P1.X1},); package = true)
println("package, ok1 at the box, no member: ", isfullytyped(r), " ", calls(r), " result ", r.result)
@test isfullytyped(r)
r = fully_typed(P1.cb1, (Dynamic{Callable{Tuple{Float64}, Float64}},); package = true)
println("package, cb1 at a Callable's box: ", isfullytyped(r), " ", calls(r))
@test !isfullytyped(r) && names(r, "+")

# a program's check, in a program with no member: the operation raises, the code after it is dead (traits §16)
r = fully_typed(P1.use1, (Dynamic{P1.X1},))
println("program, use1 at the box, no member: ", isfullytyped(r), " ", calls(r), " ", [s.call for s in r.nomethods])
@test isfullytyped(r)
@test isempty(r.nomethods)                      # the raise at a set with no member is no "no method": no value reaches it
r = fully_typed(P1.ok1, (Dynamic{P1.X1},))
@test isfullytyped(r)

# one member: both modes refuse `+`
module P1Prog
using TraitWorld
import ..P1
struct M1; v::Float64; end
P1.val1(m::M1) = m.v
@implement P1.X1 M1
end
for package in (false, true)
    r = fully_typed(P1.use1, (Dynamic{P1.X1},); package)
    println("package = $package, use1 at the box, one member: ", isfullytyped(r), " ", calls(r))
    @test !isfullytyped(r) && names(r, "+")
end
println("n80_open_set_checked: OK")

# Gate (W-192 FT-1, rule 16; traits §14, compiler §2.7, §7.6): a trait with no member yet does not pass code vacuously.
# In a package's check (`check_fully_typed(M)`) an operation's call at a set with no member is typed by its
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
r = check_fully_typed(P1)
entry(name) = only(v for v in r.check.verdicts if v.method.name === name)
text(name) = join((string(x.kind, ": ", x.what) for x in entry(name).faults), "; ")
for n in (:use1, :ok1, :cb1); println("package, ", n, ": ", entry(n).verdict, " ", text(n)); end
@test entry(:use1).verdict === :refused && occursin("no method for some type of the call: Tuple{typeof(+)", text(:use1))
@test !occursin("val1", text(:use1))            # the operation's call is resolved, by its declared result
@test entry(:ok1).verdict === :pass
@test entry(:cb1).verdict === :refused && occursin("+", text(:cb1))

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
r = fully_typed(P1.use1, (Dynamic{P1.X1},))
println("program, use1 at the box, one member: ", isfullytyped(r), " ", calls(r))
@test !isfullytyped(r) && names(r, "+")
@test only(v for v in check_fully_typed(P1).check.verdicts if v.method.name === :use1).verdict === :refused
println("n80_open_set_checked: OK")

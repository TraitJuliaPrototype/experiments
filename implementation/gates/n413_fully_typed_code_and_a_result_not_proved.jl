# project: TraitWorld
# Gate (compiler §7.1, traits §14; E-1020): a declared result that is not proved, in fully typed packages and in a program compiled ahead.
#   - a fully typed package's own method that it cannot prove: a fault at the module's end, which names the method and both results;
#   - a fully typed package that calls the operation at the trait, where a member's method is not proved: no fault of the caller, the call is tested.
#     At the member's own type the call is refused as any call of another package's code that no check has read;
#   - a trait module compiled ahead that calls it at the member's own type: it builds (the test is asserted, no call is refused), gives what the session
#     gives, and a wrong value ends it.
using TraitWorld
fails = 0; ok(c, what) = (c || (global fails += 1; println("WRONG ", what)); c)
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const PR = dirname(Base.active_project())
load(s) = try Base.with_logger(() -> include_string(Main, s), Base.CoreLogging.NullLogger()); nothing catch e; while e isa LoadError; e = e.error; end; sprint(showerror, e) end
const SRC = """
module Grown
using TraitWorld
@trait_module
export Grow, gsz, Held
@trait Grow begin
    gsz(x::Grow)::Int
end
struct Held; x::Any; end
gsz(h::Held) = h.x
@implement Grow Held
end
module User
using TraitWorld, ..Grown
@enforce_fully_typed @trait_module
public all2
all2(v::Vector{Grow})::Int = (s = 0; for x in v; s += gsz(x); end; s)
end
module Direct
using TraitWorld, ..Grown
@trait_module
public twice
twice(h::Held) = 2 * gsz(h)
end
"""
ok(load(SRC) === nothing, "the three packages")
run1(f, xs...) = try Base.invokelatest(f, xs...) catch e; e end
ok(run1(Direct.twice, Grown.Held(3)) === 6 && run1(Direct.twice, Grown.Held("a")) isa TypeError, "at the member's own type")
ok(run1(User.all2, Grown.Grow[Grown.Held(3), Grown.Held(4)]) === 7 && run1(User.all2, Grown.Grow[Grown.Held("a")]) isa TypeError, "at the trait, from fully typed code")
ok(Base.infer_return_type(Direct.twice, (Grown.Held,)) === Int, "the call's value is typed by the contract")
e = load("module Near\nusing TraitWorld, ..Grown\n@enforce_fully_typed @trait_module\npublic near\nnear(h::Held)::Int = gsz(h)\nend")
ok(e !== nothing && occursin("another package's code", e), "fully typed code at another package's unchecked method: $e")
e = load("module Own\nusing TraitWorld\n@enforce_fully_typed @trait_module\npublic Pt\n@trait Gr begin\n    gs(x::Gr)::Int\nend\nstruct Pt; x::Any; end\ngs(h::Pt) = h.x\n@implement Gr Pt\nend")
ok(e !== nothing && occursin("returns Any, outside the contract's Int64", e) && occursin("gs", e), "a fully typed package's own method: $e")
const F = tempname() * ".jl"; const X = tempname()
write(F, "using TraitWorld\n$SRC\n@noinline made(s::String) = Grown.Held(s == \"3\" ? 3 : s)\n" *
         "main(a::Vector{String}) = (println(Core.stdout, Direct.twice(made(a[1])), \" \", User.all2(Grown.Grow[made(a[1])])); 0)\nisempty(ARGS) ? main([\"3\"]) : make_executable(main, ARGS[1])\n")
out(c) = (b = IOBuffer(); p = run(pipeline(ignorestatus(c); stdout = b, stderr = b)); (p.exitcode, String(take!(b))))
b = out(`$J --startup-file=no --project=$PR $F $X`)
ok(b[1] == 0 && isfile(X), "the build: $(b[2])")
ok(!occursin("refused", b[2]), "the build refuses a call: $(b[2])")
if isfile(X)
    ok(out(`$X 3`) == (0, "6 3\n"), "the program: $(out(`$X 3`))")
    r = out(`$X a`); ok(r[1] != 0 && occursin("TypeError", r[2]), "the program at a wrong value: $r")
end
println(fails == 0 ? "n413_fully_typed_code_and_a_result_not_proved: OK" : "n413_fully_typed_code_and_a_result_not_proved: FAILED: $fails"); fails == 0 || exit(1)

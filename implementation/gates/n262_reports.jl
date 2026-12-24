# Gate (finding 665, stage rep): the reports behind the warnings of fully typed mode.
# 1. A report says the same whatever reports were made before it: the check's code that reads no member is shared by the entries, what reads the members is each
#    entry's own, by the types it uses of a family that is a member (compiler §7.6). `ea` puts only `A`s in the shared `total`, `eb` a `B`, whose operation leaves a call to run time: `ea` is fully typed after `eb` too.
# 2. A check that raised leaves nothing to the next report.
# 3. A session's first report compiles nothing of Julia's compiler again: a package's method of a compiler function ends no code a report runs.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n262_reports.jl
using TraitWorld
const TW = TraitWorld
module Shapes
using TraitWorld
@trait Shape begin
    area(x::Self)::Float64
end
const K = Ref{Any}(1.0)
struct A{T}; r::Float64; n::T; end
struct B{T}; r::Float64; n::T; end
area(x::A)::Float64 = 2x.r
area(x::B)::Float64 = x.r * K[]
@implement Shape A{T} where {T}
@implement Shape B{T} where {T}
total(v::Vector{Dynamic{Shape}}) = (s = 0.0; for x in v; s += area(x); end; s)
ea(r::Float64) = total(Dynamic{Shape}[Dynamic{Shape}(A(r, 1))])
eb(r::Float64) = total(Dynamic{Shape}[Dynamic{Shape}(B(r, 1))])
eab(r::Float64) = total(Dynamic{Shape}[Dynamic{Shape}(A(r, 1)), Dynamic{Shape}(B(r, 1))])
end
bad = String[]; must(what, ok) = ok || push!(bad, what)
text(f) = sprint(show, MIME"text/plain"(), fully_typed(f, (Float64,))); alone(f) = (TW._drop_kept_checks!(); text(f))
const FS = (Shapes.ea, Shapes.eb, Shapes.eab)
# (the first report finds the session's cause at a family's member; the session's own part of a report grows with the members the session has seen, finding
# 721, so the texts are compared after a first round)
text(Shapes.ea); must("the first report names the session's cause", any(s -> any(contains("`getindex` returns Any"), s.cause), fully_typed(Shapes.eb, (Float64,)).sites)); foreach(text, FS)
const ALONE = map(alone, FS)
must("ea alone is fully typed", startswith(ALONE[1], "fully typed")); must("eb alone is not", startswith(ALONE[2], "not fully typed")); must("eab alone is not", startswith(ALONE[3], "not fully typed"))
for p in ((1, 2, 3), (3, 2, 1), (2, 1, 3, 1), (3, 1, 2, 2, 1))
    TW._drop_kept_checks!()
    for i in p; must("the report of $(FS[i]) in the order $p", text(FS[i]) == ALONE[i]); end
end
# 2.
TW._drop_kept_checks!(); text(Shapes.eb)
base = TW._build_base(); w = Base.get_world_counter(); keep = TW._take_program_check!(Tuple{typeof(Shapes.ea),Float64}, w, base)
must("the check in use is no one else's", !haskey(TW._CHECKS_KEPT, base)); must("a report asked for meanwhile", text(Shapes.ea) == ALONE[1])
TW._keep_program_check!(keep, Tuple{typeof(Shapes.eb),Float64}, w, base, false); must("a check that raised is dropped", isempty(keep.codes)); must("the report after it", text(Shapes.eb) == ALONE[2])
# 3.
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = Base.active_project()
prog = """using TraitWorld; const K = Ref{Any}(1); struct W <: Base.Compiler.AbstractInterpreter end
Base.Compiler.InferenceParams(::W) = Base.Compiler.InferenceParams(); Base.Compiler.may_optimize(::W) = true; Base.Compiler.get_inference_world(::W) = UInt(1); Base.Compiler.code_policy(::W) = Cint(1)
@warn_not_fully_typed f(n::Int) = K[] + n
f(1)"""
b = IOBuffer(); run(pipeline(ignorestatus(`$J --startup-file=no --project=$P --trace-compile=stderr -e $prog`); stdout = b, stderr = b)); s = String(take!(b))
must("the warning comes", count("@warn_not_fully_typed: NotFullyTypedError: not fully typed: f(::Int64)", s) == 1)
again = filter(l -> contains(l, "# recompile") && contains(l, "typeof(Base.Compiler."), split(s, '\n'))
must("a report compiles the compiler again:\n" * join(again, '\n'), isempty(again))
isempty(bad) || (foreach(println, bad); println("n262: FAILED"); exit(1))
println("n262: OK")

# Gate n257's program (../gates/n257_nothing_unsaid.jl): the packages CLack, CBad and CNever come from their images.
using TraitWorld, CLack, CBad, CNever
const TW = TraitWorld; const B = TW.Bounds
right(ok, what) = println(ok ? "right " : "WRONG ", what)
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
# a module's end: its error's text, or "", and what it prints when it passes
function ended(name, body, pkgs = "")
    text = "module $name\nusing TraitWorld$pkgs\n@enforce_fully_typed @trait_module\n$body\nend"
    log = Test.TestLogger()
    e = try Base.with_logger(() -> include_string(Main, text), log); "" catch e; sprint(showerror, unwrap(e)) end
    return e, join((string(l.message) for l in log.logs), "\n")
end
import Test
report(name) = Base.invokelatest(() -> sprint(show, MIME"text/plain"(), check_bounds(getglobal(Main, name))))
# (1) the first trait of a session: no verdict depends on what the session checked before (the first module of this process)
e, _ = ended(:First, "@trait Va begin\n    va(x::Va)::Va = nothing\nend\n@implement Va Int64 begin end\nexport Va, va")
right(occursin("Main.First refused 1 of 1 methods", e), "the first trait's default body is held to its declared trait: $e")
e, _ = ended(:Second, "@trait Vb begin\n    vb(x::Vb)::Vb = nothing\nend\n@implement Vb Int64 begin end\nexport Vb, vb")
right(occursin("Main.Second refused 1 of 1 methods", e), "and the second's")
e, _ = ended(:Refused, "struct No\n    x::Int\nend\nexport No, g\nfunction g(v::Vector{T})::Vector{T} where {T}\n    return sort(v; by = x -> No(1))\nend")
e2, _ = ended(:After, "struct Av{T} <: AbstractVector{T}\n    x::Vector{T}\nend\nexport Av, g\nBase.size(a::Av)::Tuple{Int} = size(a.x)\nfunction Base.getindex(a::Av{T}, i::Int)::T where {T}\n    return a.x[i]\nend\nfunction g(a::Av{T})::Vector{T} where {T}\n    return collect(a)\nend")
right(e != "" && e2 == "", "a module after one that was refused is not blamed for its faults: $e2")
# (2) what undeclared code calls that the bound does not state, named; counted at a passing module's end, its own and what its packages carry
e, l = ended(:Sorts, "export g\nfunction g(v::Vector{T})::Vector{T} where {T}\n    return sort(v)\nend")
right(e == "" && occursin("Main.Sorts: fully typed, given 1 call read from Julia's code, 1 of them with no method at some type", l), "said at the module's end: $e$l")
right(occursin(r"lacks: `sort` calls .*`isless\(::_S1, ::_S1\)` where \{_S1\}", report(:Sorts)), "and named in the report: $(report(:Sorts))")
e, l = ended(:Uses, "export g\nfunction g(v::Vector{T})::Vector{T} where {T}\n    return so(v)\nend", ", CLack")
right(e == "" && occursin("given 1 assumption (1 of the packages it uses) and 1 call read from Julia's code (1 of the packages it uses), 1 of them with no method at some type (1 of the packages it uses)", l), "a calling package carries them from the image: $e$l")
e, l = ended(:Quiet, "export g\ng(x::Int)::Int = x + 1")
right(e == "" && isempty(l), "a module that rests on nothing prints nothing: $e$l")
NO = "struct No\n    x::Int\nend\nexport No, g\n"
e, _ = ended(:Own, NO * "g(v::Vector{No})::Vector{No} = so(v)", ", CLack")
right(occursin("no method: `so` calls `isless(::Main.Own.No, ::Main.Own.No)`", e), "at the module's own type it is a fault, through the other package: $e")
e, _ = ended(:OwnLess, NO * "Base.isless(a::No, b::No)::Bool = a.x < b.x\ng(v::Vector{No})::Vector{No} = so(v)", ", CLack")
right(e == "", "and none where the type has the method: $e")
e, l = ended(:Assumes, "export g\nfunction g(v::Vector{T})::Vector{T} where {T}\n    return @assume sort(v)::Vector{T}\nend")
right(e == "" && !occursin("not needed", report(:Assumes)), "an assumption about such a call is needed: $e$(report(:Assumes))")
# (3) a declaration settles a call only where its owner's check passed, by the image's mark
right(B.checked(CLack) === true && B.checked(CBad) === false && B.checked(CNever) === nothing, "the marks: $((B.checked(CLack), B.checked(CBad), B.checked(CNever)))")
e, _ = ended(:CallsBad, "export g\nfunction g(x::T)::T where {T}\n    return fine(x)\nend", ", CBad")
right(occursin("a declaration of a package whose check refused it", e), "a declared function: $e")
e, _ = ended(:OpBad, "export g\nfunction g(x::T)::Int where {T <: Vb}\n    return vb(x)\nend", ", CBad")
right(occursin("a declaration of a package whose check refused it", e), "an operation of its trait: $e")
e, _ = ended(:CallsNever, "export g\nfunction g(x::T)::Int where {T <: Vc}\n    return vc(x)\nend", ", CNever")
right(e == "" && any(f -> occursin("rests on a declaration that no check read", string(f.what)), check_bounds(Main.CallsNever).verdicts[1].residuals), "one that no check read is a residual that says so: $e")
e, _ = ended(:CallsPlain, "export g\nfunction g(x::T)::T where {T}\n    return some(x)\nend", ", CNever")
right(occursin("another package's undeclared function", e), "and its function under no trait's bound declares nothing that a check could hold: $e")
# (4) an assumed function comes in the box that holds each call to the signature
Core.eval(Main, :(module Pl; mk(x) = y -> x isa Int ? "a" : y; end))
e, _ = ended(:Boxes, "using ..Pl\nexport g\ng(x::Int, y::Int)::Int = (@assume Pl.mk(x)::Callable{Tuple{Int}, Int})(y)")
r = try Base.invokelatest(() -> Main.Boxes.g(1, 2)); "returns" catch x; sprint(showerror, x) end
right(e == "" && occursin("expected Int64, got a value of type String", r), "a call that breaks it raises there: $e$r")

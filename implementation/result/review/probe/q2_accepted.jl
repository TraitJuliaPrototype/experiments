# Question 2: what is accepted now and was refused, in a package in no fully typed mode: what the author reads at `@implement`, at the module's end, from `check_declared`, and at the call.
using TraitWorld, Logging
say(e) = (while e isa LoadError; e = e.error; end; first(replace(sprint(showerror, e), "\n" => " / "), 420))
function try1(f) io = IOBuffer(); r = try with_logger(f, ConsoleLogger(io, Logging.Info)) catch e; say(e) end; (r, String(take!(io))) end
module Lib; using TraitWorld; @trait_module; export Idx, pos, use, Named, label, show2, Area, area, total
@trait Idx begin; pos(x::Idx, i::Int)::Int; end
use(x::Idx, i) = pos(x, i) + 1
@trait Named begin; label(x::Named)::String; end
show2(x::Named) = string("<", label(x), ">")
@trait Area begin; area(x::Area)::Float64; end
total(xs::Vector{Area}) = (s = 0.0; for x in xs; s += area(x); end; s)
end
const CASES = [
"a search that may find nothing (Union{Nothing,Int})" => ("struct T; v::Vector{Int}; end; pos(t::T, i::Int) = findfirst(==(i), t.v)", "Idx T", "use(T([5, 6]), 7)"),
"an Int in one branch, a Float64 in the other" => ("struct T; r::Float64; end; area(t::T) = t.r > 0 ? t.r^2 : 0", "Area T", "total(Area[T(-1.0)])"),
"a String or missing" => ("struct T; n::Any; end; label(t::T) = t.n === nothing ? missing : \"x\"", "Named T", "show2(T(nothing))"),
"a field typed Any" => ("struct T; n::Any; end; label(t::T) = t.n", "Named T", "show2(T(:a))"),
"a non-const global" => ("struct T; end; scale = 2; area(t::T) = scale * 1", "Area T", "total(Area[T()])"),
"a type that is not the module's, another's function" => ("", "Base.HasTLength{Int} Vector{Any}", "1"),
"always an Int, declared Float64" => ("struct T; end; area(t::T) = 0", "Area T", "total(Area[T()])"),
]
for (k, (n, (decl, impl, use))) in enumerate(CASES)
    M = Module(Symbol(:C, k)); Core.eval(M, :(using TraitWorld, ..Lib; import ..Lib: pos, label, area))
    println("* ", n)
    for s in (decl, "@implement " * impl)
        r, w = try1(() -> (include_string(M, s); "accepted")); r == "accepted" || println("    at the declaration: ", r); isempty(w) || println("    it prints: ", first(w, 300))
        s == decl || r != "accepted" || println("    `@implement`: accepted, nothing said")
    end
    r = try1(() -> sprint(show, MIME"text/plain"(), check_declared(M)))[1]; println("    check_declared: ", replace(first(r, 300), "\n" => " / "))
    r = try1(() -> sprint(show, MIME"text/plain"(), check_fully_typed(M)))[1]; println("    check_fully_typed: ", replace(first(r, 420), "\n" => " / "))
    r = try1(() -> repr(include_string(M, use)))[1]; println("    the call: ", r)
end

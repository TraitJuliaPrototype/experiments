# project: TraitWorld
# Gate (traits §12, §14.1; E-1034, finding 1348): two methods of one module that both take a type, neither narrower, are refused at the module's end, at the
# later one's line, where no third settles them: whosever function it is (the module's own, Julia's, a trait's), and whether or not a call reaches it.
# So are one of the module's and one of Julia's.
#   - what settles a tie: one narrower method, or one at each part of the unions where the two meet;
#   - Julia's untyped default constructor is asked at its callers, and a call of no arguments where it is written;
#   - at a type that two traits would share and none does there is no tie; the membership that makes one is told;
#   - a method defined after the module's end is asked beside the others, and refused alone.
using TraitWorld
fails = 0; ok(c, what) = (c || (global fails += 1; println("WRONG ", what)); c)
const P = "struct M end\nstruct S end\nstruct Vec{T}; a::T; b::T; end\n"
# what the check says of a module of the lines: `nothing`, or its words
# (`f(x::T)::R where {T} = e` is no method in Julia's syntax: such a line is written out)
long(l) = occursin(r"^[a-z]\w*\(.*where.* = ", l) ? (i = findfirst(" = ", l); "function $(l[1:first(i)-1]); $(l[last(i)+1:end]); end") : l
n = 0
function load(body; pre = P)
    global n += 1; body = join(map(long, split(body, '\n')), '\n')
    try Core.eval(Main, Meta.parse("module P$n\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport f, g, h, M, S, Vec\n$pre$body\nend")); nothing
    catch e; while e isa LoadError; e = e.error; end; sprint(showerror, e) end
end
passes(body, what; kw...) = (e = load(body; kw...); ok(e === nothing, "$what is refused: $(something(e, ""))"))
refused(body, words, what; kw...) = (e = load(body; kw...); ok(e !== nothing && occursin(words, e), "$what: $(something(e, "passes"))"))
const X = P * "struct N end\n@trait X begin\n    op(x::X)::M\nend\nop(x::M)::M = x\nop(x::S)::M = M()\n@implement X M\n@implement X S\nexport X, op, N\n"
const W = "neither is narrower, and no method settles it"
refused("Base.:+(x::M, y::X)::M = M()\nBase.:+(x::X, y::M)::M = M()\nf(x::M, y::X)::M = x + y", W, "two methods of Julia's `+`"; pre = X)
refused("Base.isless(x::M, y::X)::Bool = true\nBase.isless(x::X, y::M)::Bool = false\nf(x::X, y::M)::Bool = isless(x, y)", W, "two methods of a function with many"; pre = X)
refused("g(x::M, y::X)::M = M()\ng(x::X, y::M)::M = M()", W, "the module's own function, which nothing calls"; pre = X)
refused("struct C; a::M; end\nexport C\nC(x::M, y::X)::C = C(M())\nC(x::X, y::M)::C = C(M())", W, "a constructor"; pre = X)
e = something(load("g(x::M, y::X)::M = M()\n\n\ng(x::X, y::M)::M = M()"; pre = X), "")
ok(occursin(r"g\(::X, ::M\) \(none:\d+\): ambiguous with g\(::M, ::X\) \(none:\d+\) at g\(::M, ::M\)", e), "the later method, the other, and the tie are named: $e")
passes("Base.:+(x::M, y::X)::M = M()\nBase.:+(x::X, y::M)::M = M()\nBase.:+(x::M, y::M)::M = M()\nf(x::M, y::X)::M = x + y", "the third that settles it"; pre = X)
passes("g(x::M, y, z::Union{M,S})::M = M()\ng(x, y::M, z::Union{M,S})::M = M()\ng(x::M, y::M, z::M)::M = M()\ng(x::M, y::M, z::S)::M = M()", "two that settle it, one at each part"; pre = X)
passes("g(x::M, y::X)::M = M()\ng(x::S, y::M)::M = M()\ng(x::X, y::X, z::Int)::M = M()", "no type in common"; pre = X)
refused("Base.isless(x::M, y)::Bool = true", W, "one of Julia's: `isless(M(), missing)`"; pre = X)
passes("Base.isless(x::M, y)::Bool = true\nBase.isless(x::M, y::Missing)::Bool = true\nBase.isless(x::X, y::S)::Bool = true\nBase.isless(x::M, y::S)::Bool = true", "a third that settles it"; pre = X)
refused("g(x::X, ys::Int...)::M = M()\ng(x::X, ys::String...)::M = M()", W, "two with a tail each, where neither has one"; pre = X)
# what nobody wrote, and a call that is the same at every caller
passes("struct R <: Real; v::Int; end\nexport R\nf(x::Int)::R = R(x)", "Julia's own constructor of a number type beside its `T(x::T)`"; pre = X)
passes("g(ys::Int...)::M = M()\ng(ys::String...)::M = M()\nf(x::Int)::M = g(x)", "a call of no arguments"; pre = X)
refused("g(ys::Int...)::M = M()\ng(ys::String...)::M = M()\nf()::M = g()", "no method takes the call", "that call, where it is written"; pre = X)
# two traits: a type of both, and none
const Y = "struct O end\n@trait Y begin\n    oy(y::Y)::M\nend\noy(y::O)::M = M()\n@implement Y O\nexport Y, oy, O\ng(x::X)::M = M()\ng(y::Y)::M = M()\n"
refused(Y * "oy(y::M)::M = M()\n@implement Y M", W, "two traits with a member in common"; pre = X)
passes(Y, "two traits with none"; pre = X)
# (a family is a member too: one in both, a family and one type of it, two families with no type in common)
const F = Y * "function op(x::Vec{T})::M where {T}; M(); end\n@implement X Vec{T} where {T}\n"
refused(F * "function oy(x::Vec{T})::M where {T<:X}; M(); end\n@implement Y Vec{T} where {T<:X}", W, "two traits with a family in common"; pre = X)
refused(F * "oy(x::Vec{M})::M = M()\n@implement Y Vec{M}", W, "two traits with a family in the one and a type of it in the other"; pre = X)
passes(F * "struct One{T}; a::T; end\nfunction oy(x::One{T})::M where {T}; M(); end\n@implement Y One{T} where {T}", "two traits with a family each"; pre = X)
# (nor at a type built from one that nobody has: a list, a struct's family, a type, a tuple, a tail)
two(l, r) = Y * "struct One{T}; a::T; end\nexport One\nfunction h(x::$(l("T")))::M where {T<:X}; M(); end\nfunction h(x::$(r("T")))::M where {T<:Y}; M(); end"
for (w, t) in ("lists" => t -> "Vector{$t}", "a struct's family" => t -> "One{$t}", "types" => t -> "Type{$t}", "tuples" => t -> "Tuple{$t,Int}", "lists of lists" => t -> "Vector{Vector{$t}}")
    passes(two(t, t), "$w of two traits"; pre = X)
    refused(two(t, t) * "\noy(y::M)::M = M()\n@implement Y M", W, "$w of two traits with a member in common"; pre = X)
end
passes(Y * "h(xs::X...)::M = M()\nh(ys::Y...)::M = M()", "tails of two traits, at no argument"; pre = X)
refused(Y * "h(n::Int, xs::X...)::M = M()\nh(n::Int, ys::Y...)::M = M()", "at h(::Int64)", "tails of two traits after one argument"; pre = X)
# after the module's end
load("g(x::M, y::X)::M = M()\nBase.:+(x::M, y::X)::M = M()"; pre = X); const E = getfield(Main, Symbol("P", n))
edit(s) = try Core.eval(E, Meta.parse(s)); "taken" catch e; sprint(showerror, e) end
ok(occursin(W, edit("g(x::X, y::M)::M = M()")), "a later method of the module's own function that ties"); ok(Base.invokelatest(() -> E.g(E.M(), E.M())) isa E.M, "the method refused is gone")
ok(occursin(W, edit("Base.:+(x::X, y::M)::M = M()")), "a later method of Julia's that ties")
ok(edit("g(x::M, y::M)::M = M()") == "taken" && edit("g(x::X, y::M)::M = M()") == "taken", "a later one where a third settles it")
println(fails == 0 ? "n457_two_methods_of_a_module_do_not_tie: OK" : "n457_two_methods_of_a_module_do_not_tie: FAILED: $fails"); fails == 0 || exit(1)

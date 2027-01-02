# project: TraitWorld
# Gate (traits §14.1; E-1034, finding 1319): a call at an open value is refused where two methods tie for some type under the value's bound, though one
# method takes the call at the value's own stand-in.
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
const F = "f(x::M, y::T)::M where {T} = M()\nf(x::T, y::M)::M where {T} = M()\ng(x::T, y::M)::M where {T} = f(x, y)"
refused(F, "ambig", "two methods that tie at (M, M)")
passes(F * "\nf(x::M, y::M)::M = M()", "the third method that settles it")
passes("f(x::M, y::T)::M where {T} = M()\nf(x::T, y::S)::M where {T} = M()\nf(x::M, y::S)::M = M()\ng(x::T, y::S)::M where {T} = f(x, y)", "no tie")
println(fails == 0 ? "n453_a_tie_below_the_bound_is_refused: OK" : "n453_a_tie_below_the_bound_is_refused: FAILED: $fails"); fails == 0 || exit(1)

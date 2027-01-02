# project: TraitWorld
# Gate (traits §14.1; E-1034, finding 1311): a value written `x::X` is read as a value of a type of its own under the trait, not as the trait's box.
#   - two such values are not known to be of one type, and a method for the box does not take one that is no box;
#   - what the trait states, a method bounded by the trait, and the box made on purpose pass as before.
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
const X = P * "@trait X begin\n    op(x::X)::M\nend\nop(x::M)::M = M()\nop(x::S)::M = M()\n@implement X M\n@implement X S\nexport X, op\n"
refused("g(x::Dynamic{X})::M = M()\nf(x::X)::M = g(x)", "no method", "a method for the box, called with the value"; pre = X)
refused("g(x::T, y::T)::M where {T} = M()\nf(x::X, y::X)::M = g(x, y)", "no method", "two values of one trait"; pre = X)
refused("f(x::X, y::X)::Vec = Vec(x, y)", "no method", "a struct of two values of one trait"; pre = X)
refused("struct C; a::X; b::X; end\ng(x::T, y::T)::M where {T} = M()\nf(c::C)::M = g(c.a, c.b)", "no method", "two fields of one trait"; pre = X)
passes("""
g(x::X)::M = op(x)
h(x::T)::M where {T<:X} = op(x)
function one(x::T, y::T)::M where {T}; M(); end
boxed(x::Dynamic{X})::M = op(x)
f(x::X)::M = (g(x); h(x); one(x, x); boxed(Dynamic{X}(x)))
struct C; a::X; end
made(x::X)::C = C(x)
pushed(x::X, v::Vector{X})::Vector{X} = push!(v, x)
chosen(x::X, y::X)::X = (z = x; for i in 1:3; z = z isa M ? y : x; end; z)
maybe(x::Union{Nothing,X})::M = x === nothing ? M() : op(x)
counted(xs::X...)::Int = (n = 0; for x in xs; op(x); n += 1; end; n)
""", "what the trait states, and the box on purpose"; pre = X * "export one, boxed, C, made, pushed, chosen, maybe, counted\n")
# the module's own method of another's function at its own trait answers there, at a named variable too, by the result it states: a member's own method is held to that
passes("Base.copy(x::X)::Int = 1\nBase.:&(x::X, y::Int)::Int = y\nf(x::X)::Int = copy(x)\ng(x::T)::Int where {T<:X} = copy(x) + (x & 1)", "Julia's function with a method at the trait"; pre = X)
refused("Base.copy(x::X)::X = x\ng(x::T)::T where {T<:X} = copy(x)", "convert", "more than that method states"; pre = X)
# the three at members, as a caller calls them: the refused ones raise there
RUN = Core.eval(Main, Meta.parse("module Run\nusing TraitWorld\n$(X)g(x::T, y::T) where {T} = M()\nf(x::X, y::X) = g(x, y)\nend"))
r = try Base.invokelatest(RUN.f, RUN.M(), RUN.S()) catch e; e end
ok(r isa MethodError, "the program of two values, run unchecked at two members: $r")
println(fails == 0 ? "n451_a_value_known_by_its_trait_is_of_its_own_type: OK" : "n451_a_value_known_by_its_trait_is_of_its_own_type: FAILED: $fails"); fails == 0 || exit(1)

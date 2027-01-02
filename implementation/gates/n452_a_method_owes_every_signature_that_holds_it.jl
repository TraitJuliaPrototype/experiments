# project: TraitWorld
# Gate (traits §5.5, §14.1; E-1034, finding 1314): a caller reads the result of the widest signature that holds its call. So a narrower method's result
# is asked of every declared signature of the module's that holds it, at each part of that signature's unions; and, where the function is another's, of
# the module's wider methods, which its callers read (finding 1349).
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
const T2 = "function g(x::T)::T where {T}; x; end\nfunction f(x::T)::T where {T}; g(x); end\n"
refused(T2 * "g(x::Union{M,S})::Union{M,S} = M()", "outside", "a union's method that gives the other part")
passes(T2 * "g(x::Union{M,S})::Union{M,S} = x", "a union's method that gives its argument")
const X = P * "@trait X begin\n    op(x::X)::M\nend\nexport X, op\n"
const IN = "\nop(x::M)::M = M()\n@implement X M"
refused("f(x::M)::S = S()\nf(x::X)::X = x\ng(x::X)::X = f(x)" * IN, "outside", "a member's method that leaves the trait"; pre = X)
passes("struct N end\nop(x::N)::M = M()\n@implement X N\nf(x::M)::N = N()\nf(x::X)::X = x\ng(x::X)::X = f(x)" * IN, "a member's method that stays in the trait"; pre = X * "export N\n")
# the module's methods of Julia's function
const TWO = X * "op(x::M)::M = M()\nop(x::S)::M = M()\n@implement X M\n@implement X S\n"
refused("Base.length(x::X)::Int = 1\nBase.length(x::M) = \"a\"\nf(x::X)::Int = length(x)", "outside", "a member's method of `length`"; pre = TWO)
refused("Base.length(x::M)::String = \"a\"\nBase.length(x::X)::Int = 1", "outside", "the narrower one first, and no caller"; pre = TWO)
refused("Base.:+(x::X, y::X)::M = M()\nBase.:+(x::S, y::S)::Int = 1\nf(x::X, y::X)::M = x + y", "outside", "a member's `+`"; pre = TWO)
refused("Base.length(v::Vec)::Int = 2\nBase.length(v::Vec{Int})::String = \"a\"\nf(v::Vec{T})::Int where {T} = length(v)", "outside", "a struct's method at one parameter"; pre = TWO)
passes("Base.length(x::X)::Int = 1\nBase.length(x::M)::Int = 2\nBase.:+(x::X, y::X)::X = x\nBase.:+(x::S, y::S)::S = y\nBase.length(v::Vec)::Int = 2\nBase.length(v::Vec{Int})::Int = 3\nf(x::X)::Int = length(x + x)", "narrower methods within the wider"; pre = TWO)
println(fails == 0 ? "n452_a_method_owes_every_signature_that_holds_it: OK" : "n452_a_method_owes_every_signature_that_holds_it: FAILED: $fails"); fails == 0 || exit(1)

# project: TraitWorld
# Gate (traits §14.1; E-1034, finding 1350): a call at a type that names no open one is settled by a method, as at any known type, also where a value in it
# is of an open type: `op(Vec{X}(x, x))`, `Vec{X}` no member, raises at every value.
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
refused("f(x::X)::M = op(Vec{X}(x, x))", "no method", "an operation at a struct that is no member"; pre = X)
refused("g(x::M)::M = x\nf(x::X)::M = g(Vec{X}(x, x))", "no method", "a function of the module"; pre = X)
refused("f(x::T)::Int where {T<:X} = length(Vec{X}(x, x))", "no method", "a function of Julia's"; pre = X)
passes("g(v::Vec{X})::M = op(v.a)\nf(x::X)::M = g(Vec{X}(x, x))\nh(x::T)::M where {T<:X} = g(Vec{X}(x, x))", "a method at the struct"; pre = X)
passes("struct W; v::Vector{X}; end\nexport W\ng(w::W, i::Int)::M = op(w.v[i])\nf(x::X)::M = g(W(X[x, x]), 1)", "values of a trait in a struct with no parameter"; pre = X)
println(fails == 0 ? "n459_a_call_at_a_closed_type_is_settled: OK" : "n459_a_call_at_a_closed_type_is_settled: FAILED: $fails"); fails == 0 || exit(1)

# project: TraitWorld
# Gate (traits §7.1, §14.1; E-1034, finding 1312): a box of `X` is made of a value known to be in `X`; of any other the check says so. Before, the
# conversion was answered by its own declaration, and the program ended in a `TypeError`. A package's own conversion to the box counts (traits §8.1; finding 1352).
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
const X = P * "struct N end\n@trait X begin\n    op(x::X)::M\nend\nop(x::N)::M = M()\n@implement X N\nexport X, op, N\n"
const W = "made of a value that is not known to be one"
refused("f(x::M)::Dynamic{X} = x", W, "a declared result"; pre = X)
refused("f(x::M)::Dynamic{X} = Dynamic{X}(x)", W, "the box made"; pre = X)
refused("function f(x::T)::Dynamic{X} where {T}; Dynamic{X}(x); end", W, "the box of an open value"; pre = X)
refused("struct C; d::Dynamic{X}; end\nexport C\nf(x::M)::C = C(x)", W, "a field"; pre = X)
passes("""
f(x::N)::Dynamic{X} = x
g(x::X)::Dynamic{X} = Dynamic{X}(x)
h(x::Union{N,M})::Dynamic{X} = x isa N ? Dynamic{X}(x) : Dynamic{X}(N())
struct C; d::Dynamic{X}; end
made(x::X)::C = C(x)
function asked(x::T)::Dynamic{X} where {T}; x isa X ? Dynamic{X}(x) : Dynamic{X}(N()); end
""", "members, and a value tested"; pre = X * "export C, made, asked\n")
const C = X * "struct Num; n::Int; end\nop(x::Num)::M = M()\n@implement X Num\nexport Num\n"
const OWN = "Base.convert(::Type{Dynamic{X}}, n::Int)::Dynamic{X} = Dynamic{X}(Num(n))\n"
passes(OWN * "f(n::Int)::Dynamic{X} = n\nstruct D; d::Dynamic{X}; end\nexport D\ng(n::Int)::D = D(n)\nh(n::Union{Int,N})::Dynamic{X} = n", "the package's own conversion"; pre = C)
refused(OWN * "f(s::String)::Dynamic{X} = s", W, "a type it does not take"; pre = C)
refused(OWN * "f(s::Union{Int,String})::Dynamic{X} = s", W, "a union with a part it does not take"; pre = C)
println(fails == 0 ? "n454_a_box_holds_a_member: OK" : "n454_a_box_holds_a_member: FAILED: $fails"); fails == 0 || exit(1)

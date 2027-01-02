# project: TraitWorld
# Gate (traits §14.1; E-1034, finding 1351): a part of a variable's bound that is another variable, `T <: Union{Nothing, U}`, is read as `T <: U` is: a type
# of its own under `U`. Read as `U` itself, two values are of one type that need not be; and the check ended in a stack overflow.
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
passes("function f(x::T, d::Vector{U})::U where {U,T<:Union{Nothing,U}}; x === nothing ? d[1] : x; end", "a value or nothing"; pre = X)
passes("function f(x::T, d::Vector{U})::U where {U<:X,T<:Union{Nothing,Missing,U}}; x === nothing ? d[1] : x === missing ? d[1] : x; end", "three parts, under a trait"; pre = X)
passes("function f(d::Dict{K,V}, k::K, z::D)::Union{V,D} where {K,V,D<:Union{Nothing,V}}; get(d, k, z); end", "a default of the value's type or nothing"; pre = X)
passes("function f(v::Vector{T}, w::Vector{U})::Vector{U} where {U<:X,T<:Union{Missing,U}}; for x in v; x === missing || push!(w, x); end; w; end", "a column with `missing`"; pre = X)
refused("g(x::T, y::T)::M where {T} = M()\nfunction f(x::T, d::Vector{U})::M where {U<:X,T<:Union{Nothing,U}}; x === nothing ? M() : g(x, d[1]); end", "no method", "two values of two types under one"; pre = X)
refused("g(v::Vector{T}, w::Vector{T})::M where {T} = M()\nfunction f(v::Vector{T}, w::Vector{U})::M where {U<:X,T<:Union{Missing,U}}; g(v, w); end", "no method", "two vectors"; pre = X)
refused("struct N2{T,Q<:Union{Nothing,T}}; a::T; b::Q; end\nexport N2\nfunction f(x::N2{T,Q})::Int where {T,Q}; x.b === nothing ? 1 : 2; end", "not yet", "within a struct's parameters: not yet, and no stack overflow"; pre = X)
println(fails == 0 ? "n458_a_bound_that_names_another_variable: OK" : "n458_a_bound_that_names_another_variable: FAILED: $fails"); fails == 0 || exit(1)

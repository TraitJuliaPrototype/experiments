# the programs of findings 1338, 1339, 1341, 1342, 1345, 1346 and, after the repairs, 1358 to 1363: what the check says, and where it passes, the run.   A=open tools-local/onnode.sh -c 8 -m 40G -- bash one.sh findings.jl > logs/findings.log
using TraitWorld
const N = Ref(0)
function load(what, body)
    n = (N[] += 1)
    try
        M = Core.eval(Main, Meta.parse("module P$n\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport f, M, S, Vec, X, Y, op, oy\nstruct M end\nstruct S end\nstruct Vec{T}; a::T; b::T; end\n" *
            "@trait X begin\n op(x::X)::M\nend\n@trait Y begin\n oy(x::Y)::M\nend\nop(x::M)::M = x\nop(x::S)::M = M()\noy(x::M)::M = x\noy(x::S)::M = M()\n" *
            "@implement X M\n@implement X S\n@implement Y M\n@implement Y S\n$body\nend"))
        println(what, ": passes"); return M
    catch e
        while e isa LoadError; e = e.error; end
        println(what, ": ", first(replace(sprint(showerror, e), r"\s+" => " "), 420)); return nothing
    end
end
run(M, call) = M === nothing || println("   run: ", try string(Base.invokelatest(() -> Core.eval(M, Meta.parse(call)))) catch e; "RAISES " * first(replace(sprint(showerror, e), r"\s+" => " "), 200) end)
const SAME = "function same(x::T, y::T)::M where {T}; M(); end\n"
run(load("1338 two functions", SAME * "f(g::Callable{Tuple{Int},Int}, h::Callable{Tuple{Int},Int})::M = same(g, h)"), "f(x -> x, x -> x + 1)")
run(load("1338 a method for the box", "g(h::Dynamic{Callable{Tuple{Int},Int}})::M = M()\nf(h::Callable{Tuple{Int},Int})::M = g(h)"), "f(x -> x)")
run(load("1339 one value under two traits", SAME * "f(x::All{X,Y})::M = same(x, x)"), "f(M())")
run(load("1339 two values", SAME * "f(x::All{X,Y}, y::All{X,Y})::M = same(x, y)"), "f(M(), S())")
run(load("1339 a named variable", SAME * "function f(x::T, y::T)::M where {T<:All{X,Y}}; same(x, y); end"), "f(M(), M())")
run(load("1341 isempty(::Iterable)", "f(x::Iterable{Int})::Bool = isempty(x)"), "f([1])")
run(load("1341 isempty(::Reiterable)", "f(x::Reiterable{Int})::Bool = isempty(x)"), "f([1])")
run(load("1341 last(::Indexable)", "f(x::Indexable{Int})::Int = last(x)"), "f([1])")
run(load("1341 x[end]", "f(x::Indexable{Int})::Int = x[end]"), "f([1])")
run(load("1341 a vector of boxes", "f(x::X)::Vector{Dynamic{X}} = Dynamic{X}[x]"), "f(M())")
run(load("1342 a box tested for a member", "f(x::Dynamic{X})::Dynamic{X} = x isa M ? Vec{Any}(x, x) : x"), "f(Dynamic{X}(M()))")
run(load("1345 [x]", "function f(x::T, y::T)::Vector{T} where {T}; push!([x], y); end"), "f(M(), M())")
run(load("1345 T[x]", "function f(x::T, y::T)::Vector{T} where {T}; push!(T[x], y); end"), "f(M(), M())")
run(load("1346 a family with no method", "function f(x::T)::M where {T<:X}; op(x); end\n@implement X Vec{T} where {T}"), "f(Vec(M(), M()))")
# (X and Y have the members M and S both; U and V below have none in common)
later(M, def) = M === nothing || println("   later: ", def, ": ", try Core.eval(M, Meta.parse(def)); "taken" catch e; "REFUSED " * first(replace(sprint(showerror, e), r"\s+" => " "), 200) end)
m = load("1358 a wider method after the module's end", "Base.length(x::M)::String = \"a\"")
later(m, "Base.length(x::X)::Int = 1"); later(m, "f(x::X)::Int = length(x)"); run(m, "f(M())")
run(load("1358 the same in the module", "Base.length(x::M)::String = \"a\"\nBase.length(x::X)::Int = 1"), "1")
run(load("1359 a parameter under another one", "struct N2{T,S<:Union{Nothing,T}}; a::T; b::S; end\nexport N2\nfunction f(x::N2{T,S})::M where {T,S<:Union{Nothing,T}}; M(); end"), "f(N2(1, nothing))")
const UV = "struct O end\n@trait U begin\n ou(x::U)::M\nend\n@trait V begin\n ov(x::V)::M\nend\nexport O, U, V, ou, ov\nou(x::M)::M = x\n@implement U M\nov(x::O)::M = M()\n@implement V O\n"
run(load("1360 a family in two traits", UV * "function ou(x::Vec{T})::M where {T}; M(); end\n@implement U Vec{T} where {T}\nfunction ov(x::Vec{T})::M where {T}; M(); end\n@implement V Vec{T} where {T}\nf(x::U)::M = M()\nf(x::V)::M = M()"), "f(Vec(1, 2))")
run(load("1361 a variable that no argument fixes", "function f(x::T, z::U)::U where {U, T<:Union{Nothing,U}}; x === nothing ? z : x; end"), "f(2.0, 1)")
run(load("1361 written at the argument", "function f(x::Union{Nothing,U}, z::U)::U where {U}; x === nothing ? z : x; end"), "f(nothing, 1)")
run(load("1362 `==` at any second value", "Base.:(==)(x::M, y)::Bool = y isa M"), "M() == missing")
run(load("1362 a conversion of any value", "Base.convert(::Type{M}, x)::M = M()"), "convert(M, M())")
m = load("1363 two traits with no type in common", UV * "f(x::U)::M = M()\nf(x::V)::M = M()"); run(m, "f(M())")
later(m, "begin; ov(x::M)::M = x; @implement V M; end"); run(m, "f(M())")

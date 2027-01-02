# the programs of findings 1338, 1339, 1341, 1342, 1345 and 1346: what the check says, and where it passes, the run.   A=open tools-local/onnode.sh -c 8 -m 40G -- bash one.sh findings.jl > logs/findings.log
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

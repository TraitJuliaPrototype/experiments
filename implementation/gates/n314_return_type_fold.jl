# Gate (stage price, E-993, finding 985; compiler §1.4, C-47): in code compiled by facts, `return_type` is folded to plain inference's answer where that
# answer rests on facts, and is asked at run time where it does not. One row per condition, where it holds and where it nfail:
#   the signature is a fact (a dispatch tuple, or concrete splits within Julia's cost of splitting), and the code plain inference finds there rests on facts at any depth.
# The answer is plain code's in every row, before and after a definition that changes it, in a session and in a package's image.
# On c6ebde54d0 every row but c7 and c8 asks at run time.
include("util.jl")
const box = Ref{Any}(1)
pick(x::Int) = x > 0 ? 1 : 1.0
pick(x::Float64) = x > 0 ? 1 : nothing
speculates(x::Int) = pick(box[])                              # plain inference takes the methods there are at `Any`
module FM
Base.Experimental.@compiler_options facts=true
rt(f, T) = Core.Compiler.return_type(f, T)
p(x::Int) = 1; p(x::Float64) = 2.0; p(x::Bool) = 'c'; p(x::Nothing) = nothing; p(x::String) = "s"
q(x, y) = x isa Int ? y : x
inner(x::Int) = x > 0 ? x : nothing
outer(x::Int) = inner(x)
c1() = rt(iterate, Tuple{String})
c2() = rt(outer, Tuple{Int})
c3() = rt(p, Tuple{Union{Int, Float64}})
c4() = rt(q, Tuple{Union{Int, Float64, Bool}, Union{Char, String, Nothing}})
c5() = rt(p, Tuple{Real})
c6() = rt(Main.speculates, Tuple{Int})
c7() = rt(p, Tuple{Symbol})
c8() = Base.promote_op(iterate, String)
end
module PM                                                     # the same calls in plain code
import ..FM
rt(f, T) = Core.Compiler.return_type(f, T)
c1() = rt(iterate, Tuple{String}); c2() = rt(FM.outer, Tuple{Int}); c3() = rt(FM.p, Tuple{Union{Int, Float64}})
c4() = rt(FM.q, Tuple{Union{Int, Float64, Bool}, Union{Char, String, Nothing}}); c5() = rt(FM.p, Tuple{Real}); c6() = rt(Main.speculates, Tuple{Int})
c7() = rt(FM.p, Tuple{Symbol}); c8() = Base.promote_op(iterate, String)
end
nfail = 0
check(ok, what) = (println(ok ? "PASS " : "FAIL ", what); ok || (global nfail += 1); ok)
# folded: the code that ran is a constant
folded(f) = (ci = first(filter(c -> c.owner === nothing && c.max_world == typemax(UInt), all_cis(f))); isdefined(ci, :rettype_const))
for (c, fold, what) in ((:c1, true, "iterate at String: a dispatch tuple, facts at any depth"), (:c2, true, "a callee's callee"),
        (:c3, true, "two concrete splits"), (:c4, false, "two unions of three, past Julia's cost of splitting"), (:c5, false, "an abstract argument"),
        (:c6, false, "plain inference speculates below"), (:c7, true, "no method: `Union{}`"), (:c8, true, "through promote_op"))
    f, g = getfield(FM, c), getfield(PM, c)
    a, b = Base.invokelatest(f), Base.invokelatest(g)
    check(a == b, "$c gives plain code's answer: $a" * (a == b ? "" : ", plain $b"))
    check(folded(f) == fold, "$c, $what: " * (fold ? "folded" : "asked at run time"))
end
# a definition that changes plain inference's answer ends the code that folded it: at the call, below it, and where there was no method
@eval FM inner(x::Int) = x > 0 ? x : "none"
check(FM.c2() == PM.c2() == Union{Int, String}, "a callee's callee redefined: $(FM.c2())")
@eval FM p(x::Int) = "one"
check(FM.c3() == PM.c3() == Union{String, Float64}, "a split's method redefined: $(FM.c3())")
@eval FM p(x::Symbol) = x
check(FM.c7() == PM.c7() == Symbol, "a method added where there was none: $(FM.c7())")
# in an image: the folded answer is kept, and ends where a later package changes what it rests on
mktempdir() do dir
    w(n, s) = (mkpath(joinpath(dir, n, "src")); write(joinpath(dir, n, "src", "$n.jl"), s))
    w("RtA", """module RtA
        Base.Experimental.@compiler_options facts=true
        struct S; n::Int; end
        Base.iterate(s::S, i = 1) = i > s.n ? nothing : (i, i + 1)
        next(s::S) = Core.Compiler.return_type(iterate, Tuple{S})
        next(S(1)); precompile(next, (S,))
        end""")
    w("RtB", "module RtB; using RtA; const n = 1; end")
    w("RtC", "module RtC; using RtA; Base.iterate(s::RtA.S, i::Int) = i > s.n ? nothing : (1.0i, i + 1); Base.iterate(s::RtA.S) = s.n == 0 ? nothing : (1.0, 2); end")
    prog = """
        using RtA; f = RtA.next; mi = only(collect(Base.specializations(only(methods(f)))))
        kept() = (n = 0; c = mi.cache; while true; n += c.owner === nothing && c.max_world == typemax(UInt); isdefined(c, :next) || break; c = c.next; end; n)
        a = (kept(), f(RtA.S(1))); @eval using RtB; b = (kept(), Base.invokelatest(f, RtA.S(1))); @eval using RtC; c = (kept(), Base.invokelatest(f, RtA.S(1)))
        print(join((a..., b..., c...), "; "))"""
    env = addenv(`$(Base.julia_cmd()) --startup-file=no -e $prog`, "JULIA_LOAD_PATH" => "$dir:@stdlib", "JULIA_DEPOT_PATH" => joinpath(dir, "depot") * ":")
    out = readchomp(pipeline(env; stderr = devnull)); out = readchomp(pipeline(env; stderr = devnull))   # (the second reads the images)
    I, F = Union{Nothing, Tuple{Int, Int}}, Union{Nothing, Tuple{Float64, Int}}
    check(out == "1; $I; 1; $I; 0; $F", "an image keeps the answer through an unrelated load and follows a related one: $out")
end
nfail == 0 || (println("n314_return_type_fold: FAILED: ", nfail); exit(1))
println("n314_return_type_fold: OK")

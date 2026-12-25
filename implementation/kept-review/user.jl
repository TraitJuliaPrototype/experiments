# user.jl <mode> <edit>: a program over KrA and KrB, asked with what is kept, and from nothing. Modes: write (leaves its image); across (the edit before the first check);
# within (between two); undone (within, taken back where that can be); writeedited (writes the image under the edit)
mode, edit = ARGS
edit == "D before" && @eval(using KrD)
edit == "C before A" && @eval(using KrC)
edit == "B before A" && @eval(using KrB)
using TraitWorld, KrA, KrB
const TW = TraitWorld; const STAGE = isdefined(TW, :_KEEP_CHECKS)
main(args::Vector{String}) = (n = length(args); println(Core.stdout, KrB.start(n)); println(Core.stdout, KrB.text(n)); 0)
const BAD = "(Base.inferencebarrier(1) + 1)"
del(f, T) = Base.delete_method(which(f, T))
const edits = Dict{String,Any}(     # name => (the edit, how it is taken back, whether it refuses the program)
    "nothing" => ("nothing", "nothing", false),
    "a method replaced" => ("KrA.bump(x::Int) = $BAD", "KrA.bump(x::Int) = x + KrA.K", true),
    "a method replaced, in its module" => ("Core.eval(KrA, :(bump(x::Int) = $BAD))", "Core.eval(KrA, :(bump(x::Int) = x + K))", true),
    "a more specific method" => ("KrA.helper(x::Int) = $BAD", "del(KrA.helper, (Int,))", true),
    "a more specific method, of B's" => ("KrB.measure(x::KrA.Lone) = $BAD", "del(KrB.measure, (KrA.Lone,))", true),
    "a deleted method" => ("Core.eval(KrA, :(bump(x) = $BAD)); del(KrA.bump, (Int,))", "Core.eval(KrA, :(bump(x::Int) = x + K))", true),
    "a method by a union" => ("KrA.wide(x::Union{Int,String}) = $BAD", "del(KrA.wide, (Int,))", true),
    "a vararg method" => ("KrA.spare(xs::Int...) = $BAD; del(KrA.spare, ())", "Core.eval(KrA, :(spare() = 1))", true),
    "a method where none was" => ("KrA.extra(x::Int) = $BAD", "del(KrA.extra, (Int,))", true),
    "a method by a macro's evaluation" => ("Core.eval(KrA, :(told(e::DomainError) = $BAD))", "Core.eval(KrA, :(told(e::DomainError) = 2))", true),
    "a membership" => ("@implement KrA.Shape KrA.Lone", "nothing", true),
    "a member's method" => ("KrA.area(s::Square)::Int = $BAD", "KrA.area(s::Square)::Int = s.n * s.n", true),
    "a const" => ("Core.eval(KrA, :(const K = Any[1][1] isa Int ? Ref{Any}(1) : 1)); Core.eval(KrA, :(Base.:+(x::Int, y::Ref{Any}) = $BAD))", "Core.eval(KrA, :(const K = 3))", true),
    "a const's type" => ("Core.eval(KrA, :(const K = \"3\"))", "Core.eval(KrA, :(const K = 3))", missing),
    "a type's redefinition" => ("Core.eval(KrA, :(struct Pair2; a::Any; b::Float64; end))", "Core.eval(KrA, :(struct Pair2; a::Int; b::Float64; end))", true),
    "a type outside a set" => ("Core.eval(KrA, :(struct Lone; n::String; end)); Core.eval(KrA, :(area(s::Lone)::Int = 1))", "nothing", missing),
    "a method of Base's" => ("Base.string(x::Int) = string(Base.inferencebarrier(x))", "del(string, (Int,))", true),
    "a method of Base's, by a tuple" => ("Base.getindex(d::Vector{Int}, i::Int) = $BAD", "del(getindex, (Vector{Int}, Int))", true),
    "a method of Base's, inlined" => ("Base.iterate(r::UnitRange{Int}) = (Base.inferencebarrier(1), 1)", "del(iterate, (UnitRange{Int},))", true),
    "a name of B's own" => ("Core.eval(KrB, :(helper(x) = $BAD))", "nothing", missing),
    "a name of B's own, a const" => ("Core.eval(KrB, :(const spare = () -> $BAD))", "nothing", missing),
    "a generated method" => ("Core.eval(KrA, :(@generated made(x) = :(wide(x) + \$(string(:x)))))", "Core.eval(KrA, :(@generated made(x) = :(wide(x) + 1)))", missing),
    "what a generated method calls" => ("KrA.wide(x::Int) = $BAD", "del(KrA.wide, (Int,))", true),
    "package C" => ("using KrC", "nothing", true), "package D" => ("using KrD", "nothing", true),
    "C before A" => ("nothing", "nothing", true), "B before A" => ("nothing", "nothing", false), "D before" => ("nothing", "nothing", true),
    "an ambiguity" => ("KrA.wide(x::Union{Int8,Int}) = 5; KrA.wide(x::Union{Int16,Int}) = 6", "nothing", missing),
    "an exception's type" => ("Core.eval(KrA, :(check(n::Int) = n > 10 ? throw(Any[1][1]) : n)); Core.eval(KrA, :(told(e) = $BAD))", "Core.eval(KrA, :(told(e) = 3))", true),
    "module settings" => ("Core.eval(KrA, :(Base.Experimental.@optlevel 0))", "nothing", missing),
)
call_of(s) = replace(s, r"%\d+" => "%", r"φ \([^)]*\)+" => "φ", r"\s+" => " ")
verdict() = (r = Base.invokelatest(fully_typed, main, (Vector{String},)); (isfullytyped(r), sort!(call_of.(r.refusals)), length(r.raising), length(r.nomethods)))
nothing_kept() = (TW._drop_kept_checks!(); STAGE && (TW._KEEP_CHECKS[] = false); r = verdict(); TW._drop_kept_checks!(); STAGE && (TW._KEEP_CHECKS[] = true); r)
kept_codes() = STAGE ? sum(c -> length(c.calls), TW._KEPT_CALLS; init = 0) : 0
if mode == "ask"; println(verdict()); exit(); end
if mode == "write" || mode == "writeedited"
    mode == "writeedited" && include_string(Main, edits[edit][1]); println(verdict()[1]); exit()
end
function compared(when)
    k = verdict(); n = nothing_kept(); loaded = STAGE && TW._LIST_LOADED[] !== nothing; expected = edits[edit][3]
    println(k == n ? "same" : k[1] == n[1] ? "TEXT" : "DIFFERENT", " ", mode, " ", when, " [", edit, "]: ", k[1] ? "accepted" : "refused", " (", length(k[2]), ")", mode == "across" && !loaded ? " not loaded" : "",
        when == "after" && expected !== missing && n[1] == expected ? " UNEXPECTED" : "")
    k == n || println("  kept ", first(string(k), 700), "\n  from nothing ", first(string(n), 700))
end
mode == "within" && verdict()
include_string(Main, edits[edit][1]); compared("after")
if mode == "within"
    verdict(); include_string(Main, edits[edit][2]); compared("undone")
end
flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)

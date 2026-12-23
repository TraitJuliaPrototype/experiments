# ne9 (E-803): attacks on the rule "another owner's call is typed at the constants its caller knows": each a small package, what
# the check says of it, and what a run does. One line per case; the time of its definition is the check's first time on it.
#     julia --project=<TraitWorld> attack.jl [names…]     (attack.sh runs it with this stage's library and with f09d0c3's)
using TraitWorld
const A = raw"""
export Rec, put, vput, nput, ninf, deep, deepq, sel, noc, two
mutable struct Rec; n::Int; s::String; end
put(r::Rec, s::Symbol, v::String) = (setproperty!(r, s, v); nothing)
vput(r::Rec, a::Symbol...) = (setproperty!(r, a[1], "one"); nothing)
nput(@nospecialize(r::Rec), s::Symbol, @nospecialize(v::String)) = (setproperty!(r, s, v); nothing)
Base.@nospecializeinfer ninf(@nospecialize(r::Rec), s::Symbol, @nospecialize(v::String)) = (setproperty!(r, s, v); nothing)
@noinline function lower(r::Rec, s::Symbol, v::String)
    s === :zz && throw(ArgumentError(string("no ", s, r.n)))
    println(devnull, r.n)
    setproperty!(r, s, v)
    return nothing
end
function deep(r::Rec, s::Symbol, v::String)
    s === :yy && throw(ArgumentError(string("no ", s, r.n)))
    println(devnull, r.n)
    return lower(r, s, v)
end
@noinline lowerq(r::Rec, s::Symbol) = (println(devnull, r.n); s === :zz ? r.n : throw(ArgumentError(string("no ", s, r.n))))
deepq(r::Rec, s::Symbol) = (println(devnull, r.n); lowerq(r, s))
sel(b::Bool, r::Rec, v::String) = (setproperty!(r, b ? :s : :n, v); nothing)
Base.@constprop :none noc(r::Rec, s::Symbol, v::String) = (setproperty!(r, s, v); nothing)
two(r::Rec, s::Symbol, t::Symbol, v::String) = (put(r, s, v); put(r, t, v))
"""
const C = Pair{String,Tuple{Symbol,String,String}}[]
c(n, want, body, call) = push!(C, n => (want, body, call))
R(ex; T = "Int") = "function e(x::$T)::Int\n    r = Rec(1, \"a\")\n    $ex\n    return 0\nend"
raising(n, ex) = c(n, :refuse, R(ex), "e(1)")
fine(n, ex) = c(n, :pass, R(ex), "e(1)")
raising("plain", "put(r, :n, \"one\")"); fine("plain-ok", "put(r, :s, \"one\")")
raising("vararg", "vput(r, :n, :one)"); fine("vararg-ok", "vput(r, :s, :one)")
raising("splat", "t = (:n, :one); vput(r, t...)"); fine("splat-ok", "t = (:s, :one); vput(r, t...)")
raising("nospecialize", "nput(r, :n, \"one\")"); fine("nospecialize-ok", "nput(r, :s, \"one\")")
raising("nospecializeinfer", "ninf(r, :n, \"one\")"); fine("nospecializeinfer-ok", "ninf(r, :s, \"one\")")
raising("constprop-none", "noc(r, :n, \"one\")"); fine("constprop-none-ok", "noc(r, :s, \"one\")")
raising("deep-decoys", "deep(r, :n, \"one\")"); fine("deep-ok", "deep(r, :s, \"one\")")
fine("deep-purpose", "x < 0 && deepq(r, :n)")
raising("two-second", "two(r, :s, :n, \"one\")"); fine("two-ok", "two(r, :s, :s, \"one\")")
# a call Julia runs at its constants (an evaluation that raises)
fine("evaluated-ok", "x < 0 && factorial(-1)")
# a condition is about the caller's slots: its value in the callee is a Bool
raising("cond-true", "y = x > 5 ? x : \"a\"; b = y isa Float64; sel(b, r, \"one\")"); fine("cond-ok", "y = x > 5 ? x : \"a\"; b = y isa Union{Int,String}; sel(b, r, \"one\")")
c("cond-slot", :pass, "function e(x::Int)::Int\n    y = x > 5 ? x : \"a\"\n    r = Rec(1, \"a\")\n    b = y isa String\n    b ? setproperty!(r, :s, y) : setproperty!(r, :n, y)\n    return 0\nend", "e(1)")
# a constant at one point and not at another
raising("loop", "s = :s; for i in 1:3; put(r, s, \"one\"); s = i == 2 ? :n : :s; end")
raising("branch-join", "s = x > 5 ? :s : :n; put(r, s, \"one\")")
# (a point first read at one constant and then at more: what was found at the first does not stand)
fine("corr-ok", "s = :n; c = x > 5; if c; s = :s; end; c && put(r, s, \"one\")")
fine("loop-ok", "s = :n; for i in 1:3; i > 1 && put(r, s, \"one\"); s = :s; end")
fine("while-ok", "s = :n; i = 0; while i < 3; i > 0 && put(r, s, \"one\"); s = :s; i += 1; end")
fine("own-loop-ok", "s = :n; f = (q, k) -> (k > 1 && put(r, q, \"one\"); nothing); for i in 1:3; f(s, i); s = :s; end")
fine("try-ok", "s = :n; try; s = :s; x > 5 && error(\"x\"); catch; s = :s; end; put(r, s, \"one\")")
raising("try", "s = :s; try; s = :n; error(\"x\"); catch; end; put(r, s, \"one\")")
raising("goto", "s = :s; i = 0; @label again; i > 0 && put(r, s, \"one\"); s = :n; i += 1; i < 2 && @goto again")
raising("closure", "s = :n; f = () -> put(r, s, \"one\"); f()"); fine("closure-ok", "s = :s; f = () -> put(r, s, \"one\"); f()")
raising("box", "s = :s; f = () -> (s = :n; nothing); f(); put(r, s, \"one\")")
fine("box-ok", "s = :n; f = () -> (s = :s; nothing); f(); put(r, s, \"one\")")
# a value that changes: a field that is assigned, a constant global's content
c("mutfield-ok", :pass, "mutable struct M; k::Symbol; end\n" * R("m = M(:n); m.k = :s; put(r, m.k, \"one\")"), "e(1)")
c("mutglobal-ok", :pass, "mutable struct M; k::Symbol; end\nconst G = M(:n)\n" * R("G.k = :s; put(r, G.k, \"one\")"), "e(1)")
c("ref-ok", :pass, "const G = Ref(:n)\n" * R("G[] = :s; put(r, G[], \"one\")"), "e(1)")
c("constfield", :refuse, "mutable struct M; const k::Symbol; n::Int; end\n" * R("m = M(:n, x); put(r, m.k, \"one\")"), "e(1)")
c("constfield-ok", :pass, "mutable struct M; const k::Symbol; n::Int; end\n" * R("m = M(:s, x); m.n = 3; put(r, m.k, \"one\")"), "e(1)")
c("undef-ok", :pass, "mutable struct M; k::Symbol; n::Int; M() = new(); end\n" * R("m = M(); m.k = :s; m.n = x; put(r, m.k, \"one\")"), "e(1)")
# the module's own functions between
c("own", :refuse, "o(r::Rec, s::Symbol) = put(r, s, \"one\")\n" * R("o(r, :n)"), "e(1)"); c("own-ok", :pass, "o(r::Rec, s::Symbol) = put(r, s, \"one\")\n" * R("o(r, :s)"), "e(1)")
c("own-two", :refuse, "o2(r::Rec, s::Symbol) = put(r, s, \"one\")\no(r::Rec, s::Symbol) = o2(r, s)\n" * R("o(r, :n)"), "e(1)")
c("own-both", :refuse, "o(r::Rec, s::Symbol) = put(r, s, \"one\")\nexport f\nf(x::Int)::Int = (o(Rec(x, \"a\"), :s); 1)\n" * R("o(r, :n)"), "e(1)")
c("own-recursive", :refuse, "o(r::Rec, s::Symbol, n::Int) = n == 0 ? put(r, s, \"one\") : o(r, s, n - 1)\n" * R("o(r, :n, 3)"), "e(1)")
c("own-open", :refuse, "o(r::Rec, s::Symbol, x::T) where {T} = put(r, s, \"one\")\nfunction e(x::T)::Int where {T}\n    o(Rec(1, \"a\"), :n, x)\n    return 0\nend", "e(1)")
raising("invoke", "invoke(setproperty!, Tuple{Any,Symbol,Any}, r, :n, \"one\")")
raising("setindex", "t = Base.setindex((1, \"a\"), \"b\", 1); push!(Int[], t[1])"); fine("setindex-ok", "t = Base.setindex((1, \"a\"), 5, 2); push!(Int[], t[2])")
raising("namedtuple", "n = (a = 1, b = \"b\"); push!(Int[], n[2])"); fine("namedtuple-ok", "n = (a = 1, b = \"b\"); push!(Int[], n[:a]); push!(String[], n.b)")
raising("tuple-end", "t = (1, \"a\"); push!(Int[], t[end])"); fine("tuple-end-ok", "t = (1, \"a\"); push!(Int[], t[begin]); push!(String[], last(t))")
# an entry of any number of arguments, read at one: what holds at that number only
const BAD = "only(s::String) = 1\n"
V(n, body, call) = c(n, :refuse, BAD * body, call)
V("n-prefix", "e(a::Int...)::Int = (t = (1, a...); length(t) > 2 ? push!(Int[], \"x\")[1] : 1)", "e(1, 2)")
V("n-own", "o(t::Tuple) = length(t) > 2 ? push!(Int[], \"x\")[1] : 1\ne(a::Int...)::Int = o((1, a...))", "e(1, 2)")
V("n-own-shared", "o(t::Tuple{Int,Int}) = length((1, t...)) > 3 ? push!(Int[], \"x\")[1] : 1\no(t::Tuple) = push!(Int[], \"x\")[1]\nexport b\nb(x::Int)::Int = o((x, 2))\ne(a::Int...)::Int = o((1, a...))", "e(1, 2)")
V("n-get", "e(a::Int...)::Int = get(a, 2, nothing) === nothing ? 1 : push!(Int[], \"x\")[1]", "e(1, 2)")
V("n-ntuple", "e(a::NTuple{N,Int}) where {N} = (t = (1, a...); length(t) > 2 ? push!(Int[], \"x\")[1] : 1)", "e((1, 2))")
V("n-param", "e(a::NTuple{N,Int}) where {N} = N > 1 ? push!(Int[], \"x\")[1] : 1", "e((1, 2))")
V("n-nfields", "e(a::Int...)::Int = nfields(a) > 1 ? push!(Int[], \"x\")[1] : 1", "e(1, 2)")
c("n-second-ok", :pass, "e(a::Int...)::Int = length(a) > 1 ? a[2] : 1", "e(1, 2)")
# a kind of raise in each branch the constant selects from
fine("bounds-error", "x < 0 && (t = (1, \"a\"); t[3]; nothing)")
# what may run long: a loop, recursion, long constants
const FORMATS = "using Printf, Dates\n"
fine("t-loop", "s = 0; for i in 1:10^9; s = i; i > 3 && break; end")
c("t-recursion", :pass, "o(n::Int) = n == 0 ? 0 : o(n - 1)\ne(x::Int)::Int = o(100000 * 0 + 1000)", "e(1)")
c("t-tree", :pass, join(["o$k(a::Int)::Int = o$(k-1)(2a) + o$(k-1)(2a + 1)\n" for k in 10:-1:1]) * "o0(a::Int)::Int = a\ne(x::Int)::Int = o10(1)", "e(1)")
c("t-long-tuple", :pass, "const T = ntuple(i -> isodd(i) ? i : 0.5i, 400)\ne(x::Int)::Int = length(string(T[5], maximum(T)))", "e(1)")
c("t-sprintf", :pass, FORMATS * "e(x::Int)::Int = length(@sprintf(\"%5d %s\", x, \"a\"))", "e(1)")
c("t-dates", :any, FORMATS * "e(x::Int)::Int = length(Dates.format(DateTime(2020, x), \"yyyy-mm-dd\"))", "e(1)")
c("t-regex", :any, "e(x::Int)::Int = length(replace(string(x), r\"[0-9]+\" => \"n\"))", "e(1)")
c("t-parse", :pass, "e(x::Int)::Int = parse(Int, \"12\") + parse(Int, string(x); base = 10)", "e(1)")
want = ARGS
nbad = 0
for (n, (exp, body, call)) in C
    isempty(want) || n in want || continue
    M = "X_" * replace(n, "-" => "_")
    t0 = time()
    verdict, msg = try
        include_string(Main, "module $(M)A\nusing TraitWorld\n@enforce_fully_typed @trait_module\n$A\nend\nmodule $M\nusing TraitWorld, ..$(M)A\n@enforce_fully_typed @trait_module\nexport e\n$body\nend")
        "pass", ""
    catch err
        err isa LoadError && (err = err.error)
        s = sprint(showerror, err)
        (err isa TraitWorld.BoundsCheckError ? "refused" : "ERROR"), replace(join(split(s, '\n')[(err isa TraitWorld.BoundsCheckError ? 2 : 1):end], " / "), r"\s+" => " ")
    end
    dt = time() - t0
    run = verdict == "pass" ? (try Base.invokelatest(include_string, Main, "$M.$call"); "returns" catch err; err isa LoadError && (err = err.error); string("raises ", nameof(typeof(err))) end) : "-"
    ok = exp === :any || (exp === :pass ? verdict == "pass" : verdict == "refused")
    ok || (global nbad += 1)
    wrong = verdict == "pass" && run == "raises MethodError"
    println(rpad(n, 22), rpad(exp, 8), rpad(verdict, 9), rpad(run, 20), ok ? "ok  " : wrong ? "WRONG ACCEPTANCE" : "not as wanted", "  ", round(dt; digits = 2), " s  ", first(msg, 330))
end
println("attack: ", nbad, " not as wanted")

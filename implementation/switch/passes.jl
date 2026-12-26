# a package's pass is asked again where it is used (findings 370, 415, 427): V is checked in this session and passes; something behind its
# entry changes in another module or in Base; then D, which uses V's entry, is checked. Truth: whether D's entry raises MethodError now.
# julia --project=<TraitWorld> passes.jl
using TraitWorld
include(joinpath(@__DIR__, "..", "turn", "stated.jl"))
one(e) = (while e isa LoadError; e = e.error; end; e)
# a way to reach what changes: (name, Q's lines, V's entry's right side at `x`, the change that breaks, a change that does not)
const WAYS = Any[
 ("behind", "h(x) = k(x)\nk(x) = 1", "Q.h(x)", "Q.k(x) = \"s\"", "Q.k(x) = 2"),
 ("narrower", "h(x) = k(1)\nk(x) = 1", "Q.h(x)", "Q.k(x::Int) = \"s\"", "Q.k(x::Int) = 2"),
 ("deeper", "h(x) = k(1)\nk(x) = l(x)\nl(x) = 1", "Q.h(x)", "Q.l(x::Int) = \"s\"", "Q.l(x::Int) = 3"),
 ("constant", "const C = 1\nh(x) = C", "Q.h(x)", "Core.eval(Q, :(const C = \"s\"))", "Core.eval(Q, :(const C = 5))"),
]
# what V's entry is, and how D calls it: at a concrete type, at an open value; with a stated result (a declaration) and without
const ENTRIES = Any[
 ("conc", "e(x::Int)::Int = isempty(ARGS) ? push!(Int[], RHS)[1] : 1", "d(x::Int)::Int = V.e(x)", "d(1)"),
 ("open", "function e(x::T)::Int where {T<:Base.Equatable}\n return isempty(ARGS) ? push!(Int[], RHS)[1] : 1\nend", "function d(x::T)::Int where {T<:Base.Equatable}\n return V.e(x)\nend", "d(1)"),
 ("open-undecl", "function e(x::T) where {T<:Base.Equatable}\n return isempty(ARGS) ? push!(Int[], RHS)[1] : 1\nend", "function d(x::T) where {T<:Base.Equatable}\n return V.e(x)\nend", "d(1)"),
 ("open-conc", "function e(x::T)::Int where {T<:Base.Equatable}\n return isempty(ARGS) ? push!(Int[], RHS)[1] : 1\nend", "d(x::Int)::Int = V.e(x)", "d(1)"),
]
let bad = 0, n = 0
for (wn, q, rhs, breaks, fine) in WAYS, (en, e, d, call) in ENTRIES, (cn, change) in (("breaks", breaks), ("fine", fine))
    name = "$wn/$en/$cn"
    i = (n += 1)
    Q, V, D = "Q$i", "V$i", "D$i"
    sub(s) = replace(s, r"\bQ\b" => Q, r"\bV\b" => V)
    include_stated(Main, "module $Q\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport h\n$q\nend")
    v = try include_stated(Main, sub("module $V\nusing TraitWorld\nimport Main: $Q\n@enforce_fully_typed @trait_module\nexport e\n$(replace(e, "RHS" => rhs))\nend")); "pass"
    catch err; "V refused: " * first(replace(sprint(showerror, one(err)), r"\s+" => " "), 200); end
    before = v == "pass" ? (try include_stated(Main, sub("module B$i\nusing TraitWorld\nimport Main: $V\n@enforce_fully_typed @trait_module\nexport d\n$d\nend")); "pass" catch err; "refused: " * first(sprint(showerror, one(err)), 300) end) : "-"
    ch = try include_string(Main, sub(change)); "" catch err; "THE CHANGE IS REFUSED: " * first(replace(sprint(showerror, one(err)), r"\s+" => " "), 200) end
    if v == "pass"
        d_, why = try include_stated(Main, sub("module $D\nusing TraitWorld\nimport Main: $V\n@enforce_fully_typed @trait_module\nexport d\n$d\nend")); "pass", "" catch err; "refuse", replace(sprint(showerror, one(err)), r"\s+" => " ") end
        run = try Base.invokelatest(include_string, Main, "$V.e(1)"); "ok" catch err; string(nameof(typeof(one(err)))) end
        s = (d_ == "pass") == (run == "ok") ? "right" : d_ == "pass" ? "WRONG ACCEPTANCE" : "WRONG REFUSAL"
    else d_, why, run, s = "-", v, "-", "no case" end
    bad += s != "right"
    isempty(ch) || (why = ch * why)
    println(rpad(name, 28), rpad(s, 18), rpad("before " * before, 14), " after ", rpad(d_, 8), rpad(run, 12), first(replace(why, r".*refused \d+ of \d+ methods" => ""), 330)); flush(stdout)
end
println("passes: $n cases, $bad not right")
end

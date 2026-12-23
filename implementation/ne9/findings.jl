# ne9 (E-803): the cases of findings 450 to 454: what the check says, what a run does.   findings.sh runs it with both libraries.
using TraitWorld

ck(n, src, call, want) = begin
    M = Symbol("Z_", replace(n, "-" => "_"))
    r = try Core.eval(Main, Meta.parse("module $M\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport e\n$src\nend")); "pass" catch e; replace(first(sprint(showerror, e isa LoadError ? e.error : e), 700), "\n" => " ") end
    run = r == "pass" ? (try Core.eval(Base.invokelatest(getglobal, Main, M), Meta.parse(call)); "returns" catch e; string("raises ", nameof(typeof(e))) end) : "-"
    println(rpad(n, 22), rpad(want, 8), rpad(run, 20), r == "pass" ? r : r[max(1,something(findfirst("  e: ", r), 1:1)[1]):end])
end
R2 = "mutable struct Rec; n::Int; s::String; end\n"
# a known index into a tuple that also holds an open value
ck("tuple-open", "function e(x::T)::Int where {T}\n t = (1, \"a\", x)\n v = Int[]\n push!(v, t[1])\n return length(v)\nend", "e(1)", "pass")
ck("tuple-open-bad", "function e(x::T)::Int where {T}\n t = (1, \"a\", x)\n v = Int[]\n push!(v, t[2])\n return length(v)\nend", "e(1)", "refuse")
# the length of the sample is a type parameter: 450
ck("param-length", "e(a::NTuple{N,Int}) where {N} = N > 1 ? push!(Int[], \"x\")[1] : 1", "e((1, 2))", "refuse")
ck("nfields", "e(a::Int...)::Int = nfields(a) > 1 ? push!(Int[], \"x\")[1] : 1", "e(1, 2)", "refuse")

# invoke of another owner's method: 451
ck("invoke", R2 * "e(x::Int)::Int = (r = Rec(x, \"a\"); invoke(setproperty!, Tuple{Any,Symbol,Any}, r, :n, \"one\"); 1)", "e(1)", "refuse")
ck("invoke-types", R2 * "e(x::Int)::Int = (v = Int[]; invoke(push!, Tuple{Vector{Int},Any}, v, \"one\"); 1)", "e(1)", "refuse")
# another checked package's keyword function: 452
Core.eval(Main, Meta.parse("module Z_A\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport kf\nkf(x::Int; by::Int)::Int = x + by\nend"))
ck("kw-package", "using ..Z_A\ne(x::Int)::Int = kf(x; by = 2)", "e(1)", "pass")

# E-565: the session's check of a program (w190/odecb/session_check.jl) with `_hasmethod_tfunc` evaluated into the
# compiler from a source tree (HASMETHOD_SRC: a Compiler/src/tfuncs.jl), to test a change before a build.
app = abspath(ARGS[1]); include(app)
const TW = TraitWorld
if get(ENV, "HASMETHOD_SRC", "") != ""
    L = readlines(ENV["HASMETHOD_SRC"]); a = findfirst(l -> startswith(l, "function _hasmethod_tfunc("), L)
    b = a + findfirst(l -> l == "end", L[a:end]) - 1
    include_string(Base.Compiler, join(L[a:b], "\n"))
    println("patched _hasmethod_tfunc from ", ENV["HASMETHOD_SRC"], " lines ", a, ":", b)
end
r = TW.fully_typed(Main.main, (Vector{String},))
println("fully typed: ", TW.isfullytyped(r), " | refusals ", length(r.refusals))
for x in r.refusals; println("REFUSAL ", first(replace(x, "\n" => " "), 300)); end

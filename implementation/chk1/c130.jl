# finding 670, its second half (gate n130): the code of a box at the session's first trait and at its second, by a library before the repair of 659 and after
using TraitWorld
for k in (:First, :Second)
    include_string(Main, "@trait $k begin\n    op$k(x::$k)::Int\nend\nstruct G$k; x::Int; end\nop$k(w::G$k) = 2\n@implement $k G$k\nbox$k(n) = op$k(Dynamic{$k}(G$k(n)))")
    f = Base.invokelatest(getglobal, Main, Symbol(:box, k)); T = Base.invokelatest(getglobal, Main, k)
    c = Base.invokelatest(code_typed, f, (Int,); optimize = true)[1]
    println(k, ": bit of `Type{", k, "}` ", ccall(:jl_has_open_set, Cint, (Any,), Type{T}), "; ", length(c[1].code), " statements: ", first(replace(string(c[1]), r"\s+" => " "), 200))
end

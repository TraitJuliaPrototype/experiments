# point 5: what forcing the constants may cost: a tree of the module's own calls, each at other constants (2^k frames)
using TraitWorld
const B = TraitWorld.Bounds
function tree(k, up)
    M = Core.eval(Main, :(module $(gensym(:T)) end)); Core.eval(M, :(using TraitWorld)); Core.eval(M, :(@trait_module))
    include_string(M, "o0(a)::Int = $(up == :tuple ? "length(a)" : "a")\n" * join("o$i(a) = o$(i-1)($(up == :tuple ? "(a..., 1)" : "2a")) + o$(i-1)($(up == :tuple ? "(a..., 2)" : "2a + 1"))\n" for i in 1:k) * "e(x::Int)::Int = o$k($(up == :tuple ? "(1,)" : "1"))\nfe(x::Int)::Int = o$k($(up == :tuple ? "(1,)" : "1"))")
    m = Method[only(methods(Base.invokelatest(getglobal, M, :e)))]
    tp = @elapsed Base.invokelatest(code_typed, Base.invokelatest(getglobal, M, :fe), (Int,))
    r = nothing
    t = @elapsed r = Base.invokelatest(B.check_bounds, M; ms = m, root = M)
    println(up, " depth ", k, ": the check ", round(t; digits = 2), " s, plain inference ", round(tp; digits = 2), " s, ", r.verdicts[1].verdict); flush(stdout)
end
for k in (3, 3, 6, 8, 10, 11, 12); tree(k, :int); end
for k in (3, 6, 8, 10, 11); tree(k, :tuple); end

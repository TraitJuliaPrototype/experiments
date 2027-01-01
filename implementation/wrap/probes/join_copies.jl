# `typejoin` compiled anew in one session from the same source, several copies of each of two spellings: how far the time of one source differs from copy to copy.
# `asks`: the wrapper applied as v1.13.2 writes it, `w{p}`. `given`: as the stage does. `image`: the copy in Julia's own image.     ARGS[1]: the arm's name
src = read(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "base", "promotion.jl"), String)
i = first(findfirst("function typejoin(@nospecialize(a), @nospecialize(b))\n    @_foldable_meta", src)); body = src[i:first(findnext("\nend\n", src, i)) + 4]
given = "ccall(:jl_apply_type_given, Any, (Any, Any), aprimary, ai)"; asks = "aprimary{ai}"; body = replace(body, given => asks); @assert occursin(asks, body)
vers = [(n, k) for k in 1:4 for n in (ARGS[1] == "wrap" ? ("asks", "given") : ("asks",))]
for (n, k) in vers; Core.eval(Base, Meta.parse(replace(body, asks => n == "asks" ? asks : given, "typejoin" => "typejoin_$n$k"))); end
nums = Any[Int8, Int16, Int32, Int64, Int128, UInt8, UInt16, UInt32, UInt64, UInt128, Bool, Float16, Float32, Float64, BigInt, BigFloat, Rational{Int}, Complex{Float64}, Real, Integer, AbstractFloat, Number]
@noinline go(f::F, ts, n) where F = (c = 0; for _ in 1:n, a in ts, b in ts; c += f(a, b) === Any; end; c)
ns(f, ts, n) = (go(f, ts, 1); round(minimum(@elapsed(go(f, ts, n)) for _ in 1:30) / (n * length(ts)^2) * 1e9; digits = 1))
for n in unique(first.(vers)); println(rpad(ARGS[1], 6), rpad(n, 7), join((Base.invokelatest(ns, getglobal(Base, Symbol("typejoin_", n, k)), nums, 200) for k in 1:4), "  "), " ns"); end
println(rpad(ARGS[1], 6), "image  ", ns(typejoin, nums, 200), " ns")

# randthree.jl <dir>: where the stage is wider than the base, with the plain twin's type
include_string(Main, read(joinpath(@__DIR__, "compare.jl"), String) |> s -> split(s, "d, a, b = ARGS")[1])
d = ARGS[1]; t(s) = try Core.eval(Main, Meta.parse(s)) catch; nothing end
B = rd(d, "base.mixed"); S = rd(d, "stage.mixed"); T = rd(d, "stage.twin"); n = Dict{String,Int}()
for (k, s) in sort!(collect(S); by = first); haskey(B, k) || continue; b = B[k]; X, Y = t(b), t(s); (X === nothing || Y === nothing || X == Y || !(X <: Y)) && continue
  tw = get(T, replace(k, ", true)" => ", false)"), "-"); Z = t(tw); r = tw == "-" ? "no twin" : Z == Y ? "stage = twin" : Z == X ? "base = twin" : "neither"; n[r] = get(n, r, 0) + 1
  r == "stage = twin" || println(k, "\n    base  ", first(b, 160), "\n    stage ", first(s, 160), "\n    twin  ", first(tw, 160)); end
println(n)

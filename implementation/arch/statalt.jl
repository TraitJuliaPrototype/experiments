# E-935, beside it: Statistics as it is, each public method built (the closed check) at one or more concrete instances.
#     SETTING=off julia statalt.jl
using TraitWorld
const TW = TraitWorld
Base.with_logger(() -> include(joinpath(@__DIR__, "stat/asis.jl")), Base.CoreLogging.NullLogger())
const S = Statistics
V, M, N = Vector, Matrix, typeof(identity)
R = StepRangeLen{Float64, Base.TwicePrecision{Float64}, Base.TwicePrecision{Float64}, Int}
E(T) = Any[
 44 => (S.mean, Tuple{T, T}), 61 => (S.mean, N, Tuple{T, T}), 104 => (S.mean, N, V{T}), 145 => (S.mean!, V{Float64}, M{T}), 179 => (S.mean, V{T}),
 211 => (S.var, Tuple{T, T}), 340 => (S.varm, M{T}, M{Float64}), 345 => (S.varm, V{T}, Float64), 381 => (S.var, V{T}), 397 => (S.varm, Tuple{T, T}, Float64),
 462 => (S.std, V{T}), 476 => (S.std, Tuple{T, T}), 503 => (S.stdm, M{T}, M{Float64}), 506 => (S.stdm, V{T}, Float64),
 588 => (S.cov, V{T}), 597 => (S.cov, M{T}), 608 => (S.cov, V{T}, V{T}), 623 => (S.cov, M{T}, M{T}), 745 => (S.cor, V{T}), 753 => (S.cor, M{T}), 760 => (S.cor, V{T}, V{T}), 773 => (S.cor, M{T}, M{T}),
 791 => (S.middle, T), 799 => (S.middle, T, T), 824 => (S.middle, V{T}), 836 => (S.median!, V{T}), 851 => (S.median!, M{T}), 883 => (S.median, Tuple{T, T}), 899 => (S.median, V{T}), 923 => (S.median, N, V{T}),
 988 => (S.quantile!, V{Float64}, V{T}, V{Float64}), 1005 => (S.quantile!, V{T}, V{Float64}), 1013 => (S.quantile!, M{T}, V{Float64}), 1017 => (S.quantile!, V{Float64}, M{T}, V{Float64}), 1021 => (S.quantile!, V{T}, Float64),
 1133 => (S.quantile, Tuple{T, T}, Float64), 1160 => (S.quantile, N, V{T}, Float64), 1163 => (S.quantile, V{T}, Float64)]
once = Any[106 => (S.mean, Float64, Float64), 200 => (S.mean, R), 401 => (S.varm, R, V{Float64}), 402 => (S.varm, R, Float64), 415 => (S.var, R), 788 => (S.middle, Int), 790 => (S.middle, Float64), 826 => (S.middle, R), 905 => (S.median, R)]
for T in (Float64, Int, Union{Missing, Float64}, Any), (l, c) in (T === Float64 ? vcat(E(T), once) : E(T))
    sig = Tuple{typeof(c[1]), c[2:end]...}
    T === Any && any(p -> p === Any, sig.parameters) && (println("I\t$T\t$l\tskipped"); continue)
    m = try which(sig) catch e; println("I\t$T\t$l\tno method"); continue end
    r = try TW.fully_typed_by_type(sig) catch e; println("I\t$T\t$l\terror ", first(sprint(showerror, e), 200)); continue end
    ns = length(r.sites); nm = length(r.nomethods) + length(r.nomethods_reported)
    println("I\t$T\t$l\t", m.line == l ? "" : "(line $(m.line)) ", ns + nm == 0 ? "clean" : "sites $ns nomethods $nm", "\t", first(string(r.result), 100), "\t", ns > 0 ? first(replace(string(r.sites[1].call, " ", basename(string(r.sites[1].file)), ":", r.sites[1].line), r"\s+" => " "), 220) : nm > 0 ? first(replace(string(vcat(r.nomethods, r.nomethods_reported)[1].call), r"\s+" => " "), 200) : "")
end

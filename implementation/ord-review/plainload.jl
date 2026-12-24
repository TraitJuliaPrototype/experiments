# plainload.jl <out> <package…>: plain packages loaded from source (--compiled-modules=no) and run a little: the time, and every code instance (type, effects, G2) of the methods they brought or caused.
out = popfirst!(ARGS); t0 = time_ns(); c0 = Base.cumulative_compile_time_ns(); Base.cumulative_compile_timing(true)
for p in ARGS; Core.eval(Main, :(using $(Symbol(p)))); end
work() = begin
    if :LinearAlgebra in names(Main; imported = true) || isdefined(Main, :LinearAlgebra); A = [4.0 1 2; 1 5 3; 2 3 6]; L = Main.LinearAlgebra; L.eigen(A); L.svd(A); L.qr(A) \ [1.0, 2, 3]; L.lu(A) \ [1.0, 2, 3]; L.cholesky(A); sum(A * A'); end
    isdefined(Main, :Random) && (D = Main.Random.DSFMT; D.powxmod(big(10), D.GF2X(big(2)^20 + 1)))
    isdefined(Main, :Dates) && string(Main.Dates.now() + Main.Dates.Day(3)); isdefined(Main, :Statistics) && Main.Statistics.quantile(rand(100), 0.3)
    isdefined(Main, :TOML) && Main.TOML.parse("a = 1\n[b]\nc = [1, 2.5]"); isdefined(Main, :SparseArrays) && (S = Main.SparseArrays.sprand(20, 20, 0.2); sum(S * S + S')); nothing
end
Base.invokelatest(work); t = (time_ns() - t0) / 1e9; Base.cumulative_compile_timing(false); c = Base.cumulative_compile_time_ns()
println("wall ", round(t, digits = 2), " s, compile ", round((c[1] - c0[1]) / 1e9, digits = 2), " s"); out == "-" && exit()
ARGS2 = [out]; empty!(ARGS); push!(ARGS, out); include(joinpath(@__DIR__, "dump.jl"))

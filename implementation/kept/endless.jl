# endless.jl <seed> <1-4> check|session: a program of the sweep (../kept-review/sweep.jl), one of its entries, asked by the check or inferred as a session infers it
const SWEEP = joinpath(@__DIR__, "..", "kept-review", "sweep.jl")
get!(ENV, "SIDE", "keep")
include_string(Main, String(first(split(read(SWEEP, String), "\nfirst_, count_"))), SWEEP)
const seed, k, how = parse(Int, ARGS[1]), ARGS[2], ARGS[3]
const m, nf, q = program(seed)
how == "program" && (foreach(println, filter(e -> !(e in HEAD.args), q)); exit())
const f = g(m, Symbol(:main, k)); const t = time()
Base.invokelatest(how == "check" ? (f -> fully_typed(f, (Vector{String},))) : f -> code_typed(f, (Vector{String},)), f)
println("ended in ", round(time() - t; digits = 1), " s"); flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)

# endless.jl <seed> <1-4> check|session|watch|program: a program of the sweep (../kept-review/sweep.jl), one of its entries, asked by the check or inferred as a session
# infers it. `watch` (with -t 2): asked by the check, and every 5 s the number of instances of the program's functions, and one of those with the longest types
const SWEEP = joinpath(@__DIR__, "..", "kept-review", "sweep.jl")
get!(ENV, "SIDE", "keep")
include_string(Main, String(first(split(read(SWEEP, String), "\nfirst_, count_"))), SWEEP)
const seed, k, how = parse(Int, ARGS[1]), ARGS[2], ARGS[3]
const m, nf, q = program(seed)
how == "program" && (foreach(println, filter(e -> !(e in HEAD.args), q)); exit())
if how == "watch"
    f0 = g(m, Symbol(:main, k)); Threads.@spawn Base.invokelatest(fully_typed, f0, (Vector{String},))
    for i in 1:6
        sleep(5); all = String[]
        for s in names(m; all = true); isdefined(m, s) || continue; f = getglobal(m, s); f isa Function || continue
            for me in methods(f), mi in Base.specializations(me); push!(all, replace(string(mi.specTypes), string(m, ".") => "", "Main." => "")); end; end
        long = argmax(length, all); println(5i, " s: ", length(all), " instances; the longest has ", length(long), " characters: ", first(long, 160)); flush(stdout)
    end
    ccall(:_exit, Cvoid, (Cint,), 0)
end
const f = g(m, Symbol(:main, k)); const t = time()
Base.invokelatest(how == "check" ? (f -> fully_typed(f, (Vector{String},))) : f -> code_typed(f, (Vector{String},)), f)
println("ended in ", round(time() - t; digits = 1), " s"); flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)

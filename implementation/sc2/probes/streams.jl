# streams.jl <program> <way> : the first check of a program in a session, with the streams as the session has them (plain), with
# Julia's start beside it (start), and with a function that only stores the types that the start gives them (types)
const program, way = ARGS
const t0 = time_ns()
if program == "target"
    using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
    let text = read(joinpath(@__DIR__, "..", "sessions", "schema.jl"), String), dir = mktempdir()
        cp(joinpath(ENV["ROOT"], "work", "visit1.csv"), joinpath(dir, "visit1.csv")); cd(dir)
        stop = findfirst("#-- 7 the sample file goes", text)[1]
        for (i, s) in enumerate(split(text[1:stop-1], r"^#--.*\n"m; keepempty = false))
            startswith(s, "using") || redirect_stdout(() -> include_string(Main, s, "REPL[$i]"), devnull)
        end
    end
else
    using TraitWorld
    program == "hello" ? (main(args::Vector{String}) = (println("hello"); 0)) :
        (main(args::Vector{String}) = (s = 0; for a in args; s += parse(Int, a); end; s % 7))
end
const _S = Union{Base.TTY, Base.Filesystem.File, Base.PipeEndpoint, IOStream, Base.DevNull}
@noinline a_stream(r::Base.RefValue{Any}) = r[]::Union{typeof.((Base.stdin, Base.stdout))...}

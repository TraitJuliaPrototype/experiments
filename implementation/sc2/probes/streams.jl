# streams.jl <program> <way> : the first check of a program in a session, with the streams as the session has them (plain), with
# Julia's start beside it (start), and with a function that only stores the types that the start gives them (types)
const program, way = ARGS
const t0 = time_ns()
if program == "target"
    using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
    # (the struct in the text, so that a library without `@schema` runs the same program)
    let text = replace(read(joinpath(@__DIR__, "..", "sessions", "schema.jl"), String), "@schema Visit t\n" =>
            "struct Visit\n    group::String\n    hour::Int\n    conc::Union{Missing, Float64}\nend\n"; count = 1), dir = mktempdir()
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
# (each store at the global's place, of a value whose type is one of the start's)
const Out = Union{IOStream, Base.PipeEndpoint, Base.TTY, IOContext{IOStream}, IOContext{Base.PipeEndpoint}}
@noinline function streams(r::Base.RefValue{Any})
    setglobal!(Base, :stdin, r[]::Union{IOStream, Base.PipeEndpoint, Base.TTY})
    setglobal!(Base, :stdout, r[]::Out)
    setglobal!(Base, :stderr, r[]::Out)
    return nothing
end
const T = TraitWorld
const base = @elapsed T._build_base()
const beside = way == "start" ? Any[Tuple{typeof(Base.reinit_stdio)}] : way == "types" ? Any[Tuple{typeof(streams),Base.RefValue{Any}}] : Any[]
const sig = Base.signature_type(main, (Vector{String},))
# (`public`: what a user asks, `fully_typed`; `build`: what `make_executable` asks first)
check() = way == "public" ? fully_typed(main, (Vector{String},)) : way == "build" ? T._check_before_build(main, (Vector{String},); beside = T._beside_main()) :
    T.fully_typed_by_type(sig; beside)
const first_ = @elapsed r = @invokelatest check()
const again = @elapsed @invokelatest check()
const codes = length(T._CHECKS_KEPT[T._build_base()].codes)
println(join(("STREAMS", program, way, isfullytyped(r), round(base; digits = 3), round(first_; digits = 3), round(again; digits = 3), codes), "\t"))

# many.jl <directory> <first seed> <programs a file> <files>: programs of rounds.jl, many in one file, each in a module of its own, for trim.jl
include(joinpath(@__DIR__, "rounds.jl"))
dir, first_, n, files = ARGS[1], parse.(Int, ARGS[2:4])...
for k in 0:files-1
    open(joinpath(dir, "m$(first_ + k * n).jl"), "w") do io
        seeds = first_ + k * n .+ (0:n-1)
        for s in seeds
            println(io, "module G$s")
            for x in program(s); println(io, replace(string(Base.remove_linenums!(x)), "@main()" => "run", r"#=.*?=#" => "")); end
            println(io, "end")
        end
        println(io, "function (@main)(args::Vector{String})")
        for s in seeds; println(io, "    println(Core.stdout, \"G$s\"); try; G$s.run(args); catch; println(Core.stdout, \"RAISED\"); end"); end
        println(io, "    return 0\nend")
    end
end

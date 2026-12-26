# Gate (stage mem, E-989, findings 943 to 947, 955, 970; compiler §7.6): a closed build finds every member a program uses, wherever the program's code forgets its type: in a field,
# an element, a global, a constant at any depth, a tuple, a field of an object known by its family, a task, a scope, an error, by a store of any kind,
# and in code that the optimizer folds, drops or takes apart. The programs of `../mem/probes` (each forgets a type at one place alone and calls at the set), all in one binary built with
# `--trim=safe`, which prints what the session prints.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n308_trimmed_members_by_place.jl
using Test
const mem = joinpath(@__DIR__, "..", "mem")
# (not here: those a build refuses, n309; and `image1`, which raises in its session)
const APART = ["base5", "error2", "hint1", "hint2", "scope1", "made1", "rounds17", "eval1", "task5", "task6", "task7", "image1", "made3", "made4", "nest1", "nest2", "nest3", ("open$i" for i in 1:8)...]
names_ = sort!([f[1:end-3] for f in readdir(joinpath(mem, "probes")) if endswith(f, ".jl") && !(f[1:end-3] in APART)])
said = mktempdir() do dir
    file = joinpath(dir, "all.jl")
    open(file, "w") do io
        for (i, p) in enumerate(names_)
            text = read(joinpath(mem, "probes", p * ".jl"), String)
            println(io, "module G$i\n", replace(text, "function (@main)(args::Vector{String})" => "function run(args::Vector{String})", "Main." => "Main.G$i."), "\nend")
        end
        println(io, "function (@main)(args::Vector{String})")
        for i in eachindex(names_); println(io, "    println(Core.stdout, \"G$i\"); try; G$i.run(args); catch; println(Core.stdout, \"RAISED\"); end"); end
        println(io, "    return 0\nend")
    end
    withenv("BLOCKS" => "1", "MEM" => "built") do
        read(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(joinpath(mem, "trim.jl")) $file`, String)
    end
end
@testset "n308: members by place" begin
    @test contains(said, "build accepted") || (println(said); false)
    runs = collect(eachmatch(r"PROGRAMS (\d+) raised in the session (\d+) DIFFER (\d+) args \d (.*)", said))
    @test length(runs) == 2
    for m in runs
        @test (m[1], m[2]) == (string(length(names_)), "0")
        m[3] == "0" || println("differ: ", join([names_[parse(Int, k[2:end])] for k in split(m[4], ',')], ", "))
        @test m[3] == "0"
    end
end
# an object made at a type that is not concrete is followed from the frame that makes it: 37 ways by which it leaves that frame, each read in 7 ways (`../mem/escape.jl`)
@testset "n308: an object that leaves its frame" begin
    mktempdir() do dir
        out = withenv("BLOCKS" => "1", "MEM" => "built", "FILES" => "4", "HIDE" => "1") do
            run(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(joinpath(mem, "escape.jl")) $dir`)
            read(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(joinpath(mem, "trim.jl")) $(filter(endswith(".jl"), readdir(dir; join = true)))`, String)
        end
        @test count("build accepted", out) == 4 || (println(out); false)
        runs = collect(eachmatch(r"^PROGRAMS (\d+) raised in the session 0 DIFFER 0 "m, out))
        @test length(runs) == 8 && sum(m -> parse(Int, m[1]), runs; init = 0) == 2 * 37 * 7 || (println(out); false)
    end
end
println("n308_trimmed_members_by_place: OK")

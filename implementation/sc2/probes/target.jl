# target.jl: the target session's inputs up to its `main`, in Main (for probes/report.jl)
let text = read(joinpath(@__DIR__, "..", "sessions", "schema.jl"), String), dir = mktempdir()
    cp(joinpath(ENV["ROOT"], "work", "visit1.csv"), joinpath(dir, "visit1.csv"))
    stop = findfirst("#-- 7 the sample file goes", text)[1]
    cd(dir) do
        for (i, s) in enumerate(split(text[1:stop-1], r"^#--.*\n"m; keepempty = false))
            include_string(Main, s, "REPL[$i]")
        end
    end
end

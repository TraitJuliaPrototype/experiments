# split.jl <programs.txt> <directory>: each program of the file, between the head and the tail, a file of its own; `wt` must not be `git add`ed
h, t = read.(joinpath.(@__DIR__, ("head.jl", "tail.jl")), String)
for p in split(read(ARGS[1], String), r"^#= "m; keepempty = false)
    line, body = split(p, '\n'; limit = 2); name, what = split(line, ": "; limit = 2)
    write(joinpath(ARGS[2], name * ".jl"), "# ", what, "\n", h, body, t)
end

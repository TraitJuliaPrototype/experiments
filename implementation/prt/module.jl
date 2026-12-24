# module.jl <outdir>: a module checked in strict mode that prints an array: in a session, in a build that includes it, and in a package's precompilation (finding 784's pattern)
using TraitWorld
out = abspath(ARGS[1]); rm(out; recursive = true, force = true); mkpath(joinpath(out, "Prints", "src"))
body = "using TraitWorld\n@enforce_fully_typed @trait_module\nexport shown\nshown(v::Vector{Float64})::Nothing = (println(v); println(string(\"s \", v)); show(stdout, MIME\"text/plain\"(), v); println(join(v, \"|\")); println(length(readlines(IOBuffer(\"a\\nb\")))); nothing)\nend\n"
file = joinpath(out, "prog.jl"); write(file, "module Prints\n" * body * "main(args::Vector{String}) = (Prints.shown([1.0, 2.5]); 0)\n")
said(e) = replace(first(sprint(showerror, e), 900), r"\s+" => " ")
println("session: ", try include(file); main(String[]); "loads" catch e; said(e) end)
println("build: ", try Base.invokelatest(make_executable, main, joinpath(out, "prog")); read(`$(joinpath(out, "prog"))`, String) catch e; said(e) end)
write(joinpath(out, "Prints", "src", "Prints.jl"), "module Prints\n" * body)
write(joinpath(out, "Prints", "Project.toml"), "name = \"Prints\"\nuuid = \"5a1b7a55-0000-4000-8000-000000000001\"\nversion = \"0.1.0\"\n[deps]\nTraitWorld = \"7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14\"\n")
using Pkg
Pkg.activate(out; io = devnull); Pkg.develop([PackageSpec(path = pkgdir(TraitWorld)), PackageSpec(path = joinpath(out, "Prints"))]; io = devnull)
c = `$(Base.julia_cmd()) --startup-file=no --project=$out -e "using Prints; Prints.shown([1.0, 2.5])"`
b = IOBuffer(); p = run(pipeline(ignorestatus(c); stdout = b, stderr = b)); println("package: exit ", p.exitcode, " ", first(String(take!(b)), 900))

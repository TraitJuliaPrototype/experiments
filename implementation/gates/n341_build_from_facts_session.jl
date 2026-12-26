# project: TraitWorld
# n341 (finding 1039; TraitWorld): a trimmed build from a session under --compile-by-facts=all, on a new depot. The session's system image is `sysfacts`, which fits no image without the setting; and a
# process that writes a whole image makes no package images and does not initialize what it loads from source, so a package that calls LAPACK while it loads ended the build with signal 11 (v1.13.2's
# process does the same, ../cycle/logs/noinit-plain.log). The build starts from the default image and makes the images first.
using TraitWorld
lib = pkgdir(TraitWorld)
r = mktempdir() do dir
    mkpath(joinpath(dir, "Lapack341", "src")); write(joinpath(dir, "Lapack341", "src", "Lapack341.jl"), "module Lapack341\nusing LinearAlgebra\nconst X = inv([2.0 1.0; 1.0 3.0])[1]\nend\n")
    write(joinpath(dir, "Lapack341", "Project.toml"), "name = \"Lapack341\"\nuuid = \"00000000-0000-0000-0341-000000000001\"\n[deps]\nLinearAlgebra = \"37e2e46d-f89d-539d-b4ee-838fcccc9c8e\"\n")
    write(joinpath(dir, "prog.jl"), "using TraitWorld, Lapack341\nfunction main(args::Vector{String})\n    println(Core.stdout, \"ran \", Lapack341.X)\n    return 0\nend\n")
    env = ("JULIA_LOAD_PATH" => "@:$dir:@stdlib", "JULIA_DEPOT_PATH" => join([joinpath(dir, "depot"); DEPOT_PATH[2:end]; ""], ':'))
    s = "cd($(repr(dir))); include(\"prog.jl\"); try; make_executable(main, \"prog\"); catch e; e isa TraitWorld.BuildError || rethrow(); println(\"the build failed: \", e.what); println(first(e.log, 1500)); end"
    run(ignorestatus(addenv(`$(joinpath(Sys.BINDIR, "julia")) --startup-file=no --compile-by-facts=all --project=$lib -e $s`, env...)))
    isfile(joinpath(dir, "prog")) ? readchomp(`$(joinpath(dir, "prog"))`) : "no program"
end
println(r); startswith(r, "ran 0.6") ? println("PASS") : (println("FAIL"); exit(1))

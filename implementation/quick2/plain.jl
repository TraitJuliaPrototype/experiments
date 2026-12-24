# plain.jl <work directory>: the quick way on plain Julia v1.13.2, for the plain program (../ux1/plain-program.jl): an image of
# the packages, then the program's own image over it. There is no check that lists what `main` reaches, so the program's image holds
# what `precompile(main)` infers. STATEMENTS=file: a trace of a run is compiled into the packages' image as well.
const W = abspath(ARGS[1]); const program = ARGS[2]
const julia = joinpath(Sys.BINDIR, "julia"); const pkgs = ["CSV", "DataFrames", "CairoMakie", "OrdinaryDiffEqTsit5", "Statistics"]
timed(f, what) = (t = @elapsed f(); println(rpad(what, 60), round(t; digits = 1), " s"))
settings = """
    Base.reinit_stdio()
    @eval Sys BINDIR = ccall(:jl_get_julia_bindir, Any, ())::String
    @eval Sys STDLIB = \$(abspath(Sys.BINDIR, "..", "share", "julia", "stdlib", string('v', VERSION.major, '.', VERSION.minor)))
    Base.init_depot_path(); Base.init_load_path(); Base.init_active_project()
    """
st = get(ENV, "STATEMENTS", "")
image = joinpath(W, isempty(st) ? "packages" : "packages-traced")
write("$image.jl", settings, "using ", join(pkgs, ", "), "\n", isempty(st) ? "" : """
    let M = Module(), n = 0
        for m in Base.loaded_modules_array(); Core.eval(M, :(const \$(nameof(m)) = \$m)); end
        for l in eachline($(repr(st))); try Core.eval(M, Meta.parse(l)) === true && (n += 1) catch end; end
        println(n, " statements compiled")
    end
    """, "empty!(LOAD_PATH); empty!(DEPOT_PATH); Base.ACTIVE_PROJECT[] = nothing\n")
isfile("$image.so") || timed("the image of the packages") do
    run(`$julia -J$(unsafe_string(Base.JLOptions().image_file)) --startup-file=no --project=$W --output-o $image.o --output-incremental=no $image.jl`)
    Base.Linking.link_image("$image.o", "$image.so"); rm("$image.o")
end
println("   ", filesize("$image.so") ÷ 10^6, " MB")
src = joinpath(mkpath(joinpath(W, "program", "src")), "Program.jl")
write(src, "module Program\n", read(program, String), "\nprecompile(main, (Vector{String},))\nend\n")
write(joinpath(W, "program", "Project.toml"), "name = \"Program\"\nuuid = \"9d0c5b86-51f5-4c1c-9f0e-6b3f0f8f2a12\"\n", "[deps]\n", split(read(joinpath(W, "Project.toml"), String), "[deps]\n")[2])
new = joinpath(W, "main")
id = "Base.PkgId(Base.UUID(\"9d0c5b86-51f5-4c1c-9f0e-6b3f0f8f2a12\"), \"Program\")"
for i in 1:3
    timed("the program's image") do
        code = "Base.include_package_for_output($id, $(repr(src)), $(repr(abspath.(DEPOT_PATH))), String[], $(repr([joinpath(W, "Project.toml"), "@stdlib", joinpath(W, "program", "Project.toml")])), Pair{Base.PkgId,UInt128}[], nothing)"
        run(`$julia -J$image.so -t1 --startup-file=no --output-ji $new.ji --output-o $new.o --output-incremental=yes -e $code`)
        Base.Linking.link_image("$new.o", "$new.so")
        s = open(Base._crc32c, "$new.so"); open(f -> (seekend(f); write(f, s); seekstart(f); write(f, Base._crc32c(f))), "$new.ji", "r+")
    end
end
write(joinpath(W, "load.jl"), "let m = @lock Base.require_lock Base._tryrequire_from_serialized($id, $(repr("$new.ji")), $(repr("$new.so"))); m isa Module || throw(m); exit(Base.invokelatest(getglobal(m, :main), ARGS)); end\n")
for t in ("", "--trace-compile=$W/trace", ""), i in 1:2
    timed(() -> run(`$julia -J$image.so --startup-file=no $(isempty(t) ? `` : t) $(joinpath(W, "load.jl")) $(joinpath(W, "visit2.csv"))`), "a run $t")
end
println("compiled in a run: ", countlines("$W/trace"))

# released.jl <out> [package]: with a package, the program loads it too (794: `Libiconv_jll` is refused).
# released.jl <out>: `src/bundle.jl` on a released Julia, whose libraries are in `lib/julia` and whose image serves any
# x86-64 processor. The library does not load there; its file does, with the two names it uses of the library. The
# program names one library of Julia's own: the released `--trim` refuses a JLL package's `__init__`. It is built as `_run_build` builds it, by that Julia's own build script, and bundled.
module Bundling
struct BuildError <: Exception; what::String; log::String; end
_runtime_site(f, args...) = f(args...)
include(joinpath(@__DIR__, "..", "..", "..", "bin-tw", "src", "bundle.jl"))
end
out = Bundling._product_path(ARGS[1], :exe, true)
dir = mktempdir(); obj = joinpath(dir, "program-o.a"); driver = joinpath(dir, "driver.jl")
write(driver, """
$(length(ARGS) > 1 ? "using $(ARGS[2])" : "")
$(join(Bundling._bundle_lines(), "\n"))
function (@main)(args::Vector{String})
    v = unsafe_string(ccall((:mpfr_get_version, "libmpfr.so.6"), Cstring, ()))
    s = 0.0
    x = sqrt.(collect(1.0:1000.0)); @simd for i in eachindex(x); s = muladd(x[i], x[i], s); end
    println(Core.stdout, "mpfr ", v, ", sum ", s)
    return 0
end
""")
script = joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "test", "trimming", "juliac-buildscript.jl")
julia = joinpath(Sys.BINDIR, "julia"); lib = abspath(joinpath(Sys.BINDIR, "..", "lib"))
run(`$julia -t 1 -J $(unsafe_string(Base.JLOptions().image_file)) $(Bundling._bundle_target()) --startup-file=no --project=$(Base.active_project()) --output-o $obj --output-incremental=no
     --strip-ir --strip-metadata --experimental --trim=safe $script $driver --output-exe true`)
flags = split(read(`$julia --startup-file=no $(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "julia-config.jl")) --ldflags --ldlibs`, String))
run(Bundling._bundle_link("cc", obj, joinpath(dir, basename(out)), :exe, lib, flags))
Bundling._make_bundle(joinpath(dir, basename(out)), out, "cc")

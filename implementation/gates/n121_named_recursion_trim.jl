# Gate (compiler §7.6, C-194; open issue 302): a trimmed build of a program whose code reaches a recursion over growing
# types ends, and names what it leaves. The build's queue follows an instance an invoke names only where it is no more
# complex than the instance of its method that reached it, so JuliaLang/julia#57873's recursion (`../w194/prog/tt.jl`:
# a tuple one element longer at each step) leaves its next instance unresolved, and the verifier names that call, as
# Julia without the trait design names it. Its pass condition is open issue 303's refusal: a recursion that ends
# (`prog/tt8.jl`) is refused as on vanilla, not compiled at the signature inference limited it to. The build (a plain build, the n99 driver) under 6 GB and 600 s
# (`../w194/guard.jl`).
#     julia n121_named_recursion_trim.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl")
const LIB = normpath(joinpath(Sys.BINDIR, "..", "lib"))
const W = let p = joinpath(@__DIR__, "..", "w194"); isdir(p) ? p : @__DIR__ end
include(joinpath(W, "guard.jl"))
dir = mktempdir()
o = joinpath(dir, "tt-o.a")
cmd = `$J -J $(joinpath(LIB, "julia", "sys.so")) --startup-file=no --history-file=no --output-o $o --output-incremental=no
       --strip-ir --strip-metadata --experimental --trim=safe $DRIVER $(joinpath(W, "prog", "tt.jl")) --output-exe true`
status, peak, dt, log = guarded(cmd; rss_mb = 6000, seconds = 600)
errors = count(l -> occursin(r"^(Verifier error|Error) #", l), split(log, '\n'))
named = occursin(r"unresolved invoke[^\n]* from statement tt57873\(", log)
println("tt.jl: ", status, ", ", round(dt, digits = 1), " s, peak ", peak, " MB, verifier errors ", errors,
        ", the recursion's call named unresolved: ", named)
for l in split(log, '\n')
    occursin(r"^(Verifier error|Error) #", l) && println("    ", first(l, 200))
end
fails = String[]
status in (:ok, :failed) || push!(fails, "the build does not end: $status after $(round(dt, digits = 1)) s, peak $peak MB")
status in (:ok, :failed) && !named && push!(fails, "the build ends without naming the recursion's call unresolved")
rm(dir; recursive = true, force = true)
isempty(fails) || error("n121_named_recursion_trim: " * join(fails, "; "))
println("n121_named_recursion_trim: OK")

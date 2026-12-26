# E-1015, point 1: every call that the check of a module reads (`Bounds.SEEN`), and what it binds the callee's variables to.
#     julia calls.jl <module>
using TraitWorld
for p in (:TraitTables, :TraitCSV, :TraitMakie, :TraitDifferentialEquations); Base.find_package(string(p)) === nothing || (@eval using $p); end
include("bindings.jl")
const N = Symbol(ARGS[1]); const B = TraitWorld.Bounds
Base.find_package(string(N)) === nothing || try Base.require(Main, N) catch; end
const M = N === :TableCore ? TraitTables.TableCore : N === :CSVCore ? TraitCSV.CSVCore : N in (:PlotCore, :Backend) ? getglobal(TraitMakie, N) : only(m for m in Base.loaded_modules_array() if nameof(m) === N)
function run_()
    B.reset!(); B.SEEN[] = Set{Any}()
    ms = B.bounds_entries(M); r = B.check_bounds(M; ms)
    seen = B.SEEN[]; B.SEEN[] = nothing
    world = Base.get_world_counter(); rows = Any[]; ent = Any[]; calls = Set{Any}(); none = Set{Any}()
    for (mi, pc, sig) in seen
        Base.unwrap_unionall(sig) isa DataType || continue
        line = B.line_of(mi.def, pc)
        push!(calls, (mi.def, pc))
        got = Bindings.matches(sig, world)
        isempty(got) && push!(none, (mi.def, pc)) !== nothing && println("NONE\t$N\t", basename(string(mi.def.file)), ":", line, "\t", Bindings.txt(sig))
        at = string(basename(string(mi.def.file)), ":", line)
        for (m, sps) in got; Bindings.rows!(rows, mi, at, m, sps, sig); Bindings.enters!(ent, mi, at, m, sig); end
    end
    println("MODULE\t$N\tmode $(TraitWorld._module_mode(M))\tentries $(length(ms))\tpass $(count(v -> v.verdict === :pass, r.verdicts)) of $(length(r.verdicts))\tcalls read (statements) $(length(calls))\tof them with no method found $(length(none))")
    Bindings.print_counts(N, rows); Bindings.print_rows("CALL\t$N", rows); Bindings.print_rows("ENTER\t$N", ent; all = true)
end
Base.invokelatest(run_)

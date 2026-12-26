# E-1012: every entry of a module: its verdict, and its verdict with each variable inside a type at a union of two types (`Bounds.union_reading`).
#     julia count.jl <module>
using TraitWorld
for p in (:TraitTables, :TraitCSV, :TraitMakie, :TraitDifferentialEquations); Base.find_package(string(p)) === nothing || (@eval using $p); end
const N = Symbol(ARGS[1]); const TW = TraitWorld; const B = TW.Bounds

Base.find_package(string(N)) === nothing || try Base.require(Main, N) catch; end
const M = N === :TableCore ? TraitTables.TableCore : N === :CSVCore ? TraitCSV.CSVCore : N in (:PlotCore, :Backend) ? getglobal(TraitMakie, N) : only(m for m in Base.loaded_modules_array() if nameof(m) === N)
txt(x, n = 400) = first(replace(string(x), r"\s+" => " ", r"TraitWorld\.StandIns\.Opaque_(\d+)_under_([A-Za-z]{1,12})[A-Za-z0-9]*" => s"S\1_\2", r"TraitWorld\.Opaque\{(\d+)\}" => s"S\1"), n)
# (`QUICK=1 START=j`: the j-th entry alone, each reading ended at its first fault: where the whole one does not end)
const QUICK = get(ENV, "QUICK", "") == "1"
function run_()
    t0 = time(); ms = B.bounds_entries(M); first_ = B.check_bounds(M; ms)
    say = Dict{Method,Vector{Any}}(); for v in first_.verdicts; push!(get!(Vector{Any}, say, v.method), v); end
    n = 0; k = 0;
    # `SHARD=i/k START=j`: a part of the entries, from the j-th (a reading that does not end is killed, and the part goes on after it: uni-ode.sh)
    i0, k0 = parse.(Int, split(get(ENV, "SHARD", "0/1"), '/')); j0 = parse(Int, get(ENV, "START", "1"))
    for (j, m) in enumerate(ms)
        (j % k0 == i0 && j >= j0) || continue
        QUICK && j > j0 && break
        k0 > 1 && (println("BEGIN\t", j, "\t", B.entry_name(m), "\t", txt(m.sig)); flush(stdout))
        nv = maximum(cs -> cs.sig === nothing ? 0 : length(B.inside_types(cs.sig)), B.check_signatures_of(m); init = 0)
        n += 1; nv == 0 && continue; k += 1
        # (several variables: each alone at a union too, `V1`, `V2`)
        for q in (nv == 1 ? (0:0) : nv == 2 ? (0:2) : (1:nv))        # (three and more: only each alone)
        t1 = time(); rows = try QUICK ? [(us, B.reading_at(us; first_only = true)) for cs in B.check_signatures_of(m) for us in (B.at_unions(cs, 2, q),) if us !== nothing] : B.union_reading(m; only = q) catch e; println("RAISED\t$N\t", B.entry_name(m), "\t", first(sprint(showerror, e), 300)); continue end
        v1 = [v.verdict for v in say[m]]
        for (cs, v) in rows
            println(QUICK ? "QUICK" : q == 0 ? "ENTRY" : "V$q", "\t$N\t", B.entry_name(m), "\t", all(==(:pass), v1) ? "pass" : "not", "\t", v.verdict, "\t", txt(m.sig), "\t", txt(cs.sig), "\t", length(v.faults), "\t", round(time() - t1; digits = 1))
            for f in first(v.faults, 6); println("  FAULT\t", f.kind, "\t", basename(string(f.file)), ":", f.line, "\t", txt(f.what, 500)); end
        end
        end
        QUICK && continue
        for open in (false, true)       # with what it calls at a union; and at an open parameter too
            c = try B.union_verdict(m; open) catch e; (:raised, first(sprint(showerror, e), 200), m) end
            println(open ? "OPEN" : "CLOSED", "\t$N\t", B.entry_name(m), "\t", c[1], "\t", c[3] === m ? "itself" : string(nameof(c[3].module), ".", B.entry_name(c[3])), "\t", c[2] === nothing ? "" : c[2] isa String ? c[2] : string(c[2].kind, " ", basename(string(c[2].file)), ":", c[2].line, " ", txt(c[2].what)))
        end
        flush(stdout)
    end
    println("DONE\t$N\tentries $n, with a variable inside a type $k, ", round(time() - t0; digits = 1), " s")
end
Base.invokelatest(run_)

# The Opus review of FT-A3 (a): P2b, do the ports' package images carry records? The library and `TableCore` loaded
# from their images (this review's depot), every code instance of the session counted, and those with a record.
#     julia -t1 --startup-file=no --project=../fta3a/env imgcount.jl
const CC = Base.Compiler
using TraitWorld, TraitTables
n = 0; r = 0; ft = 0; mods = Dict{Module,Int}()
Base.visit(Core.methodtable) do m
    CC.method_fully_typed(m) != 0 && (global ft += 1)
    for mi in Base.specializations(m)
        isdefined(mi, :cache) || continue
        ci = mi.cache
        while true
            global n += 1
            if CC.call_record(ci) !== nothing
                global r += 1
                mods[m.module] = get(mods, m.module, 0) + 1
            end
            isdefined(ci, :next) || break
            ci = ci.next
        end
    end
end
println("P2b ", Base.GIT_VERSION_INFO.commit_short, ": loaded TraitWorld, TraitTables; methods in a fully typed mode ", ft,
        "; code instances ", n, ", with a record ", r, " ", mods)

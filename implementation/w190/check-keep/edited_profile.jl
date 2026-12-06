# E-562's follow-up: what a kept check infers again after the program's file is evaluated again (every method of it
# redefined). The program loaded, `fully_typed` at its `main` twice, the file evaluated again, then a profiled call;
# then the kept check's instances inferred in that call (min_world past the edit), counted by the module of the method.
#     julia --project=<env> edited_profile.jl <app.jl>
app = abspath(ARGS[1]); include(app)
using Profile
const TW = TraitWorld
const CC = Base.Compiler
sig = Base.signature_type(Main.main, (Vector{String},))
TW.fully_typed(Main.main, (Vector{String},)); TW.fully_typed(Main.main, (Vector{String},))
# every code instance of the kept checks
function kept_cis()
    owners = IdSet{Any}(values(TW._CHECKS_KEPT)); out = IdDict{Any,Method}()
    Base.visit(Core.methodtable) do m
        sp = m.specializations
        for mi in (sp isa Core.SimpleVector ? sp : (sp,))
            mi isa Core.MethodInstance || continue
            isdefined(mi, :cache) || continue
            ci = mi.cache
            while true
                ci.owner in owners && (out[ci] = m)
                isdefined(ci, :next) || break
                ci = ci.next
            end
        end
    end
    return out
end
before = kept_cis()
Base.include(Main, app)
Profile.init(n = 10^7, delay = 0.001)
t0 = time_ns(); @profile Base.invokelatest(TW.fully_typed, Main.main, (Vector{String},))
println("edited call ", round((time_ns() - t0) / 1e6, digits = 1), " ms")
# the kept checks' instances made in that call
after = kept_cis()
bymod = Dict{Any,Int}(); byname = Dict{Any,Int}(); n = 0
for (ci, m) in after
    haskey(before, ci) && continue
    global n += 1
    bymod[m.module] = get(bymod, m.module, 0) + 1
    byname[(m.module, m.name)] = get(byname, (m.module, m.name), 0) + 1
end
println("kept instances before the edit: ", length(before), ", after the call: ", length(after))
println("instances of the kept check inferred again: ", n)
for (k, v) in sort(collect(bymod); by = last, rev = true); println("  ", rpad(string(k), 40), v); end
println("most frequent functions:")
for (k, v) in first(sort(collect(byname); by = last, rev = true), 25); println("  ", rpad(string(k), 60), v); end
Profile.print(IOContext(stdout, :displaysize => (200, 240)); format = :flat, sortedby = :count, mincount = 60, noisefloor = 2)

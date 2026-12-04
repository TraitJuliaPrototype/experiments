# E-547: the last image stage under the test bed. Forgets the policy every method instance cached
# (so the compiler's methods take the switch's policy), then runs the stage's own script.
n = 0
Base.visit(Core.methodtable) do m
    for mi in Base.specializations(m)
        ccall(:jl_mi_policy_clear, Cvoid, (Any,), mi); global n += 1
    end
end
println("e547 gen: policy cleared on ", n, " method instances; compiler by facts: ",
        ccall(:jl_compiler_by_facts, Cint, ()), ", build mode: ", ccall(:jl_compiler_by_facts_build, Cint, ()))
# the switch for owner-only constructors is read once; the base image holds the value its build read
isdefined(Base.Compiler, :owner_only_types_v) && setglobal!(Base.Compiler, :owner_only_types_v, Int8(-1))
# E-548: the signatures an empty session's start compiles (its --trace-compile file), compiled here so that
# the image holds their code
let f = get(ENV, "E548_START_PRECOMPILE", "")
    if !isempty(f)
        ok = 0; bad = 0
        for line in eachline(f)
            i = findfirst("precompile(", line)
            i === nothing && continue
            try
                Core.eval(Main, Meta.parse(line[first(i):end])) ? (ok += 1) : (bad += 1)
            catch
                bad += 1
            end
        end
        println("e548 gen: the start's signatures compiled: ", ok, ", not: ", bad)
    end
end
include(ENV["E547_GENERATE_PRECOMPILE"])

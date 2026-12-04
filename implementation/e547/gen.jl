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
include(ENV["E547_GENERATE_PRECOMPILE"])

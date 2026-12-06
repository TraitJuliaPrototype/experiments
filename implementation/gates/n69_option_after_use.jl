# Gate (C-49; compiler §2.1, §2.3): a module's option set after one of its methods ran is followed by the code
# compiled from then: the policy cached on the method's instance is cleared, and the next call compiles under the
# new option; the code compiled before keeps its own policy. Run on the default setting (plain where no option).
include("util.jl")
const CC = Core.Compiler
module PM
@noinline g(v::Vector{Any}) = v[1] + 1
end
facts_ci(f, T) = any(c -> c.owner === nothing && c.max_world == typemax(UInt) && CC.ci_policy_facts(c), all_cis(f))
plain_ci(f, T) = any(c -> c.owner === nothing && c.max_world == typemax(UInt) && !CC.ci_policy_facts(c), all_cis(f))
mi_facts(f, T) = CC.mi_policy_facts(Base.method_instance(f, T))

@assert PM.g(Any[1]) == 2
@assert !mi_facts(PM.g, (Vector{Any},)) && plain_ci(PM.g, (Vector{Any},)) && !facts_ci(PM.g, (Vector{Any},))
Core.eval(PM, :(Base.Experimental.@compiler_options facts=true))
@assert mi_facts(PM.g, (Vector{Any},)) "the instance follows the module's new option"
@assert Base.invokelatest(PM.g, Any[1]) == 2
@assert facts_ci(PM.g, (Vector{Any},)) "the next call compiles under facts"
@assert plain_ci(PM.g, (Vector{Any},)) "the code compiled before keeps its policy"
# back to plain: the same
Core.eval(PM, :(Base.Experimental.@compiler_options facts=false))
@assert !mi_facts(PM.g, (Vector{Any},)) "and back"
# a module whose option is set before any method ran is not walked (nothing cached): the option as set
module PN
Base.Experimental.@compiler_options facts=true
h(v::Vector{Any}) = v[1] + 1
end
@assert PN.h(Any[1]) == 2 && mi_facts(PN.h, (Vector{Any},))
println("n69_option_after_use: OK")

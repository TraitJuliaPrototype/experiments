# W-194 (the predicate's table, C1 end to end): a `@nospecializeinfer` callee that a closed build calls at the call's
# own types (compiler §7.6), which inference did not infer: the invoke names the instance `nsi_h(::Int)`, and no instance
# of `nsi_h` stands on its chain, so the build's queue follows it.
@noinline Base.@nospecializeinfer nsi_h(@nospecialize(x)) = x isa Int ? 1 : 2
function @main(args::Vector{String})::Cint
    println(Core.stdout, nsi_h(length(args)) + nsi_h(1.5))
    return Cint(0)
end

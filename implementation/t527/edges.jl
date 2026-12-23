# t527 (E-914): how many code instances and absence edges a load brings.    edges.jl <package>
@eval using $(Symbol(ARGS[1]))
const abs_ = Ref(0); const cis = Ref(0); const with = Ref(0); const sigs = Set{Any}(); const big = Dict{Any,Int}()
isabs(@nospecialize s) = s isa Type && (u = Base.unwrap_unionall(s); u isa DataType && length(u.parameters) >= 1 && u.parameters[1] === typeof(Core.implements))
function see(mi)
    isdefined(mi, :cache) || return
    ci = mi.cache
    while true
        cis[] += 1; e = isdefined(ci, :edges) ? ci.edges : Core.svec(); k = 0
        for i in 1:length(e)-1; e[i] === 0 && isabs(e[i+1]) && (k += 1; push!(sigs, e[i+1])); end
        abs_[] += k; with[] += k > 0
        isdefined(ci, :next) || break; ci = ci.next
    end
end
Base.visit(Core.methodtable) do m; s = m.specializations; s isa Core.SimpleVector ? foreach(x -> x isa Core.MethodInstance && see(x), s) : see(s); end
println(ARGS[1], ": code instances ", cis[], ", with an absence edge ", with[], ", absence edges ", abs_[], ", pairs ", length(sigs))

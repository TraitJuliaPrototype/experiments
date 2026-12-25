# what the images of the checked packages keep: the kept verdict's parts, and each package's method and code instances
using TraitWorld, TraitTables, TraitCSV, TraitMakie
const B = TraitWorld.Bounds
kb(x) = round(Base.summarysize(x; exclude = Union{DataType,Core.TypeName,Core.MethodInstance,Core.CodeInstance,Method,Module,Core.Binding,Core.MethodTable}, chargeall = Union{}) / 1024, digits = 1)
for M in (TraitTables, TraitCSV, TraitMakie)
    k = getglobal(M, :__tw_bounds_check__); k isa Base.RefValue && (k = k[])
    by = Dict{Symbol,Int}(); foreach(a -> by[a.kind] = get(by, a.kind, 0) + 1, k.asks)
    cis = Any[a.a for a in k.asks if a.kind === :code]
    println("KEPT\t", M, "\t", typeof(k), "\tentries ", length(k.entries), "\tquestions ", length(k.asks), "\t", kb(k), " kB beside the code instances it names\t", sort(collect(by); by = last, rev = true))
    println("CODE\t", M, "\tcode instances it names ", length(cis), ", their sources and edges ", isempty(cis) ? 0 : round(sum(c -> Base.summarysize(c.inferred isa Union{Vector{UInt8},String} ? c.inferred : 0) + sizeof(c.edges), cis) / 1024, digits = 1), " kB")
end
let n = Dict{Tuple{String,Symbol},Vector{Int}}()
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m)
            mi isa Core.MethodInstance && isdefined(mi, :cache) || continue
            ci = mi.cache
            while true
                st = TraitWorld.CC.has_standin(mi.specTypes) ? "at a stand-in" : ""
                v = get!(() -> zeros(Int, 2), n, (st, ci.owner === nothing ? :julia : Symbol(nameof(typeof(ci.owner))))); v[1] += 1
                v[2] += isdefined(ci, :inferred) && ci.inferred isa Union{String,Vector{UInt8}} ? sizeof(ci.inferred) : 0
                isdefined(ci, :next) || break; ci = ci.next
            end
        end
    end
    for (k, v) in n; println("INSTANCES\t", k, "\t", v[1], "\tsources ", v[2] ÷ 1024, " kB"); end
end

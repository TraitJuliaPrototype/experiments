# size.jl: what the kept code in the library's image is made of
using TraitWorld; const TW = TraitWorld; const CC = Core.Compiler
kept = Core.CodeInstance[]
Base.visit(Core.methodtable) do m
    for mi in Base.specializations(m)
        ci = isdefined(mi, :cache) ? mi.cache : nothing
        while ci !== nothing
            ci.owner === TW._BUILD_BASE && push!(kept, ci)
            ci = isdefined(ci, :next) ? ci.next : nothing
        end
    end
end
seen = IdSet{Any}(); by = Dict{String,Vector{Int}}()
note(k, n) = (r = get!(() -> [0, 0], by, k); r[1] += 1; r[2] += n)
sz(x) = x isa String ? sizeof(x) + 16 : x isa Core.SimpleVector ? 16 + 8length(x) : x isa Memory ? 24 + (isbitstype(eltype(x)) ? sizeof(eltype(x)) : 8) * length(x) : x isa Array ? 40 : 8 + sizeof(typeof(x))
function walk(x, k)
    (x isa Union{Module,Method,Core.MethodInstance,Core.Binding,Core.TypeName,Symbol,Function,Bool,Nothing,UInt8} || x isa Core.CodeInstance) && return
    ccall(:jl_object_in_image, Cint, (Any,), x) == 0 && return
    (ismutable(x) || !isbits(x)) || return
    x in seen && return
    push!(seen, x); note(k * " / " * (x isa Type ? "a type" : string(typeof(x).name.name)), sz(x))
    x isa Type && (x isa DataType ? walk(x.parameters, k) : nothing; return)
    x isa String && return
    if x isa Union{Core.SimpleVector,Memory}
        x isa Memory && isbitstype(eltype(x)) && return
        for i in eachindex(x); isassigned(x, i) && walk(x[i], k); end
    else
        for i in 1:nfields(x); isdefined(x, i) && !(fieldtype(typeof(x), i) <: Ptr) && walk(getfield(x, i), k); end
    end
end
note("instance", length(kept) * sizeof(Core.CodeInstance)); by["instance"][1] = length(kept)
note("method instance", length(kept) * 88)
for (k, f) in ("the typed code" => :inferred, "the edges" => :edges, "the debug information" => :debuginfo, "the record" => :analysis_results, "the result" => :rettype_const, "the result" => :rettype, "the result" => :exctype), ci in kept
    isdefined(ci, f) && walk(getfield(ci, f), k)
end
for (k, (n, b)) in sort(collect(by); by = x -> -x[2][2]); println(rpad(k, 60), lpad(n, 8), lpad(round(b / 1e6; digits = 2), 8), " MB"); end
println("in all ", sum(x -> x[2], values(by)) / 1e6, " MB")

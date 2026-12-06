# Review 2, probe P7b: the signatures of P7's records, and for each: does the signature name a type of the
# package whose image would hold the check (the trait's package where the member type is Julia's)?
using TraitWorld
using TraitTables, TraitCSV
const TW = TraitWorld
TW._sync_image_records!()
root(m::Module) = Base.moduleroot(m)
function names_pkg(@nospecialize(t), pkg::Module)
    t isa Type || return root(parentmodule(typeof(t))) === pkg
    t isa Union && return names_pkg(t.a, pkg) || names_pkg(t.b, pkg)
    t isa UnionAll && return names_pkg(Base.unwrap_unionall(t), pkg)
    t isa DataType || return false
    root(parentmodule(t)) === pkg && return true
    return any(p -> names_pkg(p, pkg), t.parameters)
end
image_of(x) = (m = ccall(:jl_object_top_module, Any, (Any,), x); m === nothing ? :session : nameof(m::Module))
world = Base.get_world_counter()
julias(m) = m === Core || m === Base
counts = Dict{String,Int}()
for recs in TW._CHECKED_LISTS, r in recs
    sig = r.sig::DataType
    mm = Base._methods_by_ftype(sig, 1, world)[1]
    mroot = root(mm.method.module)
    tr = root(parentmodule(Base.unwrap_unionall(r.trait)))
    mem = Base.unwrap_unionall(r.member)
    memroot = root(parentmodule(mem))
    # the package whose build ran the check and whose image keeps it: an owner of the trait or of the type
    # (traits §12.1); where the type is Julia's, the trait's package or a later package that first used the member
    holders = julias(memroot) ? [tr] : unique([tr, memroot])
    internal = mroot in holders
    named = any(h -> names_pkg(sig, h), holders)
    mi = ccall(:jl_specializations_get_linfo, Ref{Core.MethodInstance}, (Any, Any, Any), mm.method, mm.spec_types, mm.sparams)
    imgs = String[]
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    while ci isa Core.CodeInstance
        ci.owner === nothing && ci.min_world <= world <= ci.max_world && push!(imgs, string(image_of(ci)))
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
    class = internal ? "the serving method is the holder's own" :
            named ? "another package's method; the call names a type of the holder" :
                    "another package's method; the call names no type of the holder"
    counts[class] = get(counts, class, 0) + 1
    internal || println(rpad(string(sig), 110), " | method in ", mroot, " | trait of ", tr, " | instance in ", join(imgs, ","), " | ", class)
end
for (k, v) in sort(collect(counts)); println(v, "  ", k); end

# Review 2, probe P7: for each checked call the library keeps after `using TraitTables, TraitCSV`: the method that
# serves it, its policy, whose module it is in; the member type's and the trait's packages; and the valid
# instances of Julia's own owner at the call, with the image each lives in. Which records' check instance could
# a declaring package's image hold with its mark (plan §2: "An image keeps the flags")?
using TraitWorld
using TraitTables, TraitCSV
const TW = TraitWorld
TW._sync_image_records!()
root(m::Module) = Base.moduleroot(m)
troot(@nospecialize(T)) = (u = Base.unwrap_unionall(T); u isa DataType ? root(parentmodule(u)) : nothing)
image_of(x) = (m = ccall(:jl_object_top_module, Any, (Any,), x); m === nothing ? :session : nameof(m::Module))
world = Base.get_world_counter()
rows = Any[]
for recs in TW._CHECKED_LISTS, r in recs
    sig = r.sig::DataType
    ms = Base._methods_by_ftype(sig, 1, world)
    (ms isa Vector && length(ms) == 1) || (push!(rows, (sig, nothing)); continue)
    mm = ms[1]
    mi = ccall(:jl_specializations_get_linfo, Ref{Core.MethodInstance}, (Any, Any, Any), mm.method, mm.spec_types, mm.sparams)
    cis = Any[]
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    while ci isa Core.CodeInstance
        ci.owner === nothing && ci.min_world <= world <= ci.max_world && push!(cis, ci)
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
    push!(rows, (sig, (mm.method, ccall(:jl_method_policy, Cint, (Any,), mm.method), root(mm.method.module),
                       troot(r.member), troot(r.trait), cis)))
end
println("checked calls: ", length(rows))
n_facts = n_plain = 0
n_m_is_member_or_trait_pkg = 0
n_other_pkg = 0
n_other_pkg_no_decl_type = 0
plain_in_other_image = 0
for (sig, x) in rows
    x === nothing && (println("  no one method: ", sig); continue)
    m, pol, mroot, memroot, traitroot, cis = x
    global n_facts += pol == 1
    global n_plain += pol != 1
    owners = (memroot, traitroot)
    internal = mroot in owners
    global n_m_is_member_or_trait_pkg += internal
    if !internal
        global n_other_pkg += 1
        # the instance's signature names a type of the member's or the trait's package?
        names_decl = any(p -> (t = troot(p isa Type ? p : typeof(p)); t in owners), sig.parameters[2:end])
        names_decl || (global n_other_pkg_no_decl_type += 1)
    end
    imgs = [string(image_of(ci), (ci.flags & 0x20) != 0 ? "/facts" : "/plain") for ci in cis]
    if pol != 1 && !isempty(cis) && !any(ci -> image_of(ci) in (nameof(memroot), nameof(traitroot), :session), cis)
        global plain_in_other_image += 1
    end
    println("  ", rpad(string(nameof(m.sig isa UnionAll ? Base.unwrap_unionall(m.sig).parameters[1].instance : m.sig.parameters[1].instance)), 14),
            " method in ", rpad(mroot, 12), pol == 1 ? " facts" : pol == 2 ? " caller" : " plain",
            " | member of ", rpad(memroot, 12), " trait of ", rpad(traitroot, 12),
            " | valid instances: ", isempty(imgs) ? "none" : join(imgs, ", "))
end
println("serving method compiled by facts: ", n_facts, "; not: ", n_plain)
println("serving method in the member's or the trait's package: ", n_m_is_member_or_trait_pkg)
println("serving method in another package (an external instance for the declarer's image): ", n_other_pkg,
        "; of these, the call names no type of the member's or the trait's package: ", n_other_pkg_no_decl_type)
println("plain serving method whose valid instances all live in another image than the member's or the trait's: ", plain_in_other_image)
println("images' kept (member, trait) pairs: ", length(ccall(:jl_activated_member_checks, Any, ())::Vector{Any}) ÷ 2,
        "; activated memberships: ", Int(ccall(:jl_activated_memberships_count, Csize_t, ())))

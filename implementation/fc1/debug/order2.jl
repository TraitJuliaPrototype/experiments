# fc1, E-611 (F4): the check's rounds and the code of `print(::IOContext{IOBuffer}, ::Int64)` under the check's owner,
# in each order: is it found by `record_code_of` (valid now), and when was `_checkaxs`'s record written (its code
# instance's world range)?
const CC = Base.Compiler
dict(n::Int) = (d = Dict{String,Int}(); for i in 1:n; d[string(i)] = i; end; d)
inst(f, T...) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, Base.get_world_counter()))::Core.MethodMatch)
d = inst(dict, Int)
p = inst(print, IOContext{IOBuffer}, Int64)
function cis(mi, owner)
    out = String[]
    isdefined(mi, :cache) || return out
    c = mi.cache
    while true
        c.owner === owner && push!(out, string("[", c.min_world, ", ", c.max_world == typemax(UInt) ? "∞" : c.max_world, "] record ", CC.call_record(c) !== nothing))
        isdefined(c, :next) || break
        c = c.next
    end
    out
end
for (label, mis) in (("alone", [d]), ("print first", [p, d]), ("print last", [d, p]))
    world = Base.get_world_counter()
    keep = CC.ClosedCheck(nothing)
    errors, parents, members, rounds = CC.closed_check(Any[mis...], world, nothing; keep)
    ca = nothing
    for ci in keep.codes
        CC.get_ci_mi(ci).def.name === :_checkaxs && (ca = ci)
    end
    r = CC.call_record(ca)
    println(label, ": rounds ", rounds, "; print's code under the check ", cis(p, keep), "; record_code_of ",
            CC.record_code_of(p, keep, false) !== nothing, "; _checkaxs code [", ca.min_world, "], pc 8 flags ",
            string(r.rows[findfirst(x -> x.pc == 8, r.rows)].flags; base = 16))
    CC.closed_drop!(keep, world)
end

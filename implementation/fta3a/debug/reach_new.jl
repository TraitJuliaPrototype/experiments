function shadow_target_record(@nospecialize(t), @nospecialize(owner), cmap::IdDict{Any,Any})
    t isa MethodInstance || return Compiler.target_record(t, owner, false)
    ci = get(cmap, t, nothing)
    ci isa CodeInstance && return Compiler.call_record(ci)
    r = Compiler.target_record(t, owner, false)
    r === nothing || return r
    isdefined(t, :cache) || return nothing
    c = t.cache
    while true
        c.owner === owner && return Compiler.call_record(c)
        isdefined(c, :next) || return nothing
        c = c.next
    end
end
function shadow_reach(@nospecialize(owner), mis::Vector{Any}, codeinfos::Vector{Any})
    entries = IdSet{Any}(mis)
    work = Base.Any[]
    cmap = IdDict{Any,Any}()
    for x in codeinfos
        x isa CodeInstance && (cmap[get_ci_mi(x)] = x)
    end
    for x in codeinfos
        x isa CodeInstance || continue
        get_ci_mi(x) in entries || continue
        r = Compiler.call_record(x)
        r === nothing || push!(work, r)
    end
    seen = IdSet{Any}()
    reached = Base.Any[]
    missing = 0
    while !isempty(work)
        r = Base.pop!(work)
        r in seen && continue
        push!(seen, r)
        push!(reached, r)
        for row in (r::Compiler.CallRecord).rows
            for t in row.targets
                tr = shadow_target_record(t, owner, cmap)
                tr === nothing ? (missing += 1) : (tr in seen || push!(work, tr))
            end
        end
    end
    return reached, missing
end

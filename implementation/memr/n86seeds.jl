# run by n86seeds.sh: the compiler of this process gives matches in an order that SEED draws; then the gate
const CC = Base.Compiler
Core.eval(CC, quote
function _findall0(@nospecialize(sig::Type), mt::Union{Nothing,MethodTable}, world::UInt, limit::Int,
                  absences::Union{Nothing,IdDict{Any,Pair{Any,WorldRange}}} = nothing)
    _min_val = RefValue{UInt}(typemin(UInt))
    _max_val = RefValue{UInt}(typemax(UInt))
    _ambig = RefValue{Int32}(0)
    # the lookup with the final cells of what it dropped (compiler §4.8, §5.4)
    r = ccall(:jl_matching_methods_cells, Any, (Any, Any, Cint, Cint, UInt, Ptr{UInt}, Ptr{UInt}, Ptr{Int32}),
              sig, mt === nothing ? nothing : mt, limit, false, world, _min_val, _max_val, _ambig)
    cells = nothing
    if r isa SimpleVector
        cells = r[2]::Union{Nothing,SimpleVector}
        r = r[1]
    end
    isa(r, Vector) || return nothing
    worlds = WorldRange(_min_val[], _max_val[])
    if cells !== nothing
        # the lookup relies on each dropped pair's absence, or on no more memberships at it than there are: its result
        # holds only where that does. A cell with memberships in force lists them, `svec(sig, method...)`
        listed = Any[]
        for c in cells::SimpleVector
            known = absences === nothing ? nothing : get(absences, c, nothing)
            if known === nothing
                met, held = absence_lookup(c, world)
                known = Pair{Any,WorldRange}(isempty(met) ? c : svec(c, Any[(m::MethodMatch).method for m in met]...), held)
                absences === nothing || (absences[c] = known)
            end
            worlds = intersect(worlds, known.second)
            push!(listed, known.first)
        end
        cells = svec(listed...)
    end
    return MethodLookupResult(r, worlds, _ambig[] != 0, cells)
end

const SHUF = UInt64[0, 0]
function _findall(@nospecialize(sig::Type), mt::Union{Nothing,MethodTable}, world::UInt, limit::Int,
                  absences::Union{Nothing,IdDict{Any,Pair{Any,WorldRange}}} = nothing)
    r = _findall0(sig, mt, world, limit, absences)
    (r === nothing || SHUF[1] == 0) && return r
    ms = r.matches
    n = length(ms)
    for pass in 1:3, i in 1:n-1
        SHUF[1] = SHUF[1] * 0x5851f42d4c957f2d + 0x14057b7ef767814f
        (SHUF[1] >> 40) & 1 == 0 && continue
        a = ms[i]::MethodMatch; b = ms[i+1]::MethodMatch
        (sig_morespecific(a.method.sig, b.method.sig) || sig_morespecific(b.method.sig, a.method.sig)) && continue
        ms[i] = b; ms[i+1] = a
        SHUF[2] += 1
    end
    return r
end
end)
CC.SHUF[1] = parse(UInt64, ENV["SEED"])
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
unsafe_store!(cglobal(:jl_require_world, UInt), Base.get_world_counter())
atexit(() -> println("SWAPS ", CC.SHUF[2]))
include(joinpath(@__DIR__, "..", "gates", "n86_base_declared.jl"))

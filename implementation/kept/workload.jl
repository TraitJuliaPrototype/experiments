# What a program's check infers of Julia's own code, kept in the library's image (compiler §7.6). Most of what a check
# infers reads nothing of the program it is asked about, and holds for every program: a session's first check finds it here. A
# program of what most programs do (it reads a file, parses, sorts, prints, writes) is checked where the library is
# precompiled, against the build's Base; the code that read the program is dropped with the check.
module _KeptPrograms
struct Row
    name::String
    value::Float64
    n::Int
end
function plain(args::Vector{String})
    d = Dict{String,Vector{Float64}}()
    rows = Row[]
    for l in eachline(args[1])
        p = split(l, ',')
        push!(rows, Row(String(strip(p[1])), parse(Float64, p[2]), parse(Int, p[3])))
    end
    sort!(rows; by = r -> r.value)
    for r in rows
        push!(get!(() -> Float64[], d, r.name), r.value)
    end
    for (k, v) in sort!(collect(d); by = first)
        println(k, ": ", round(sum(v) / length(v); digits = 3), " ", v, " ", (k, 1), " ", length(v) > 1 ? maximum(v) : nothing)
    end
    m = [Float64(i * j) for i in 1:3, j in 1:3]
    println(m * m)
    show(stdout, MIME("text/plain"), m)
    println()
    io = IOBuffer()
    print(io, join([string(r.n; pad = 4) for r in rows], ", "))
    println(String(take!(io)))
    open(args[2], "w") do f
        for r in rows
            println(f, r.name, ',', r.value)
        end
    end
    @info "done" length(rows)
    return 0
end
end

function _keep_for_every_program(sigs::Vector{Any})
    base = _laid_base()
    base === nothing && return nothing
    world = Base.get_world_counter()
    for sig in sigs
        keep = CC.ClosedCheck(base; kept = true)
        CC.closed_errors!(keep.tables)
        try
            _with_build_settings(() -> _in_compiler(Core.kwcall, world, (; keep, beside = _instances(_beside_main(), world)), CC.closed_check, _instances(Any[sig], world), world))
        finally
            _in_compiler(CC.closed_drop!, world, keep, world)
        end
    end
    return nothing
end
if ccall(:jl_generating_output, Cint, ()) == 1 && Base.JLOptions().incremental == 1 && get(ENV, "JULIA_TW_NO_KEPT", "") != "1"
    try
        _runtime_site(_keep_for_every_program, Any[Tuple{typeof(_KeptPrograms.plain),Vector{String}}])
    catch err
        @warn "TraitWorld: the kept check's workload failed" exception = (err, catch_backtrace())
    end
end

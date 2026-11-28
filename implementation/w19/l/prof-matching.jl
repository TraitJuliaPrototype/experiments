# W-19 eighth part (E-546): where method matching's time goes, by C function: h-micro.jl's matching loop under the
# sampling profiler, C frames included; per function the samples where it is the leaf and those whose stack holds it.
#     julia --startup-file=no prof-matching.jl <out.tsv>
using Profile
const SIGS = Any[Tuple{typeof(+), Int, Int}, Tuple{typeof(getindex), Vector{Int}, Int}, Tuple{typeof(length), String},
                 Tuple{typeof(push!), Vector{Any}, Int}, Tuple{typeof(show), IO, Float64}, Tuple{typeof(convert), Type{Int}, Float64}]
function matching(n)
    s = 0; w = Base.get_world_counter()
    for _ in 1:n, sig in SIGS
        s += length(Base._methods_by_ftype(sig, -1, w))
    end
    return s
end
matching(10)
Profile.init(n = 10^7, delay = 0.0001)
@profile matching(400_000)
function tally()
    data = Profile.fetch(include_meta = false)
    lidict = Profile.getdict(data)
    leaf = Dict{String,Int}(); incl = Dict{String,Int}(); total = 0
    frames = UInt64[]
    for ip in data
        if ip == 0
            if !isempty(frames)
                total += 1
                names = String[]
                for f in frames, fr in lidict[f]
                    push!(names, string(fr.func))
                end
                isempty(names) || (leaf[names[1]] = get(leaf, names[1], 0) + 1)
                for n in unique(names); incl[n] = get(incl, n, 0) + 1; end
            end
            empty!(frames)
        else
            push!(frames, ip)
        end
    end
    return leaf, incl, total
end
leaf, incl, total = tally()
open(ARGS[1], "w") do io
    println(io, "# samples ", total)
    for (k, v) in sort(collect(incl); by = x -> -x[2])
        v < 0.005 * total && break
        println(io, k, "\t", get(leaf, k, 0), "\t", v)
    end
end

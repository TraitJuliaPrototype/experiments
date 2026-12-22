# A plain trimmed program: its methods' lists as the binary holds them, and Julia's shared empty memory.
const Tag = Tuple{Union{Int,Nothing},Int}
@noinline nohash(@nospecialize(o::Tuple{Union{Int,Nothing},Int}), y) = o[2]     # all its instances' types have no hash
@noinline hashed(x) = 3
@noinline single(x) = 4
const MS = Method[only(methods(nohash)), only(methods(hashed)), only(methods(single))]
# with TRIM_KEEP=1 the program holds instances itself, so that they stay in the lists
const KEEP = Any[]
if get(ENV, "TRIM_KEEP", "") == "1"
    for (f, T) in ((nohash, Tuple{Tag,Int}), (nohash, Tuple{Tag,Float64}), (hashed, Tuple{Int}), (hashed, Tuple{String}))
        push!(KEEP, Base.specialize_method(only(methods(f)), Tuple{typeof(f),T.parameters...}, Core.svec()))
    end
end
@noinline picture(m::Method) = begin
    s = getfield(m, :specializations)
    s isa Core.SimpleVector || (Core.println(s isa Core.MethodInstance ? "single" : "?"); return)
    for i in 1:length(s)
        x = s[i]
        if x isa Core.MethodInstance
            T = x.specTypes
            Core.print(T isa DataType ? (T.hash == 0 ? "n" : "H") : "U")
        else
            Core.print(".")
        end
    end
    k = getfield(m, :speckeyset)
    Core.print("  index of ")
    Core.println(k isa Memory{UInt8} ? length(k) : k isa Memory{Any} ? -length(k) : -999)
    return
end
function (@main)(args)
    r = Ref{Tag}((nothing, 1))
    Core.println(nohash(r[], 1) + nohash(r[], 1.0) + hashed(1) + hashed("s") + hashed(1.0) + single(1))
    for i in 1:3; picture(MS[i]); end
    Core.println(length(KEEP), " kept by the program")
    e = unsafe_load(cglobal(:jl_an_empty_memory_any, Any))
    Core.println(e isa Memory{Any} ? "the shared empty memory: right" : "the shared empty memory: WRONG, another object")
    return 0
end

# where the check of a second module that sorts goes (row CB86, after sortedit.jl's module): samples by the innermost function of the engine on the stack, and by the innermost of the compiler's
using TraitWorld, Profile
src = Base.include(Module(), joinpath(@__DIR__, "../must-refuse/rows/cb86_refuse.jl")).package
@eval module S; using TraitWorld; @enforce_fully_typed @trait_module; export g; (g(v::Vector{K})::Vector{K}) where {K <: Comparable} = sort(v); end
println("a second module: ", round(@elapsed(include_string(Main, src)); digits = 2), " s")
src2 = replace(src, "N_CB86" => "N_CB86b")
Profile.init(n = 10^8, delay = 0.002); Profile.clear(); println("a third, profiled: ", round(@elapsed(@profile include_string(Main, src2)); digits = 2), " s")
data, lidict = Profile.retrieve()
function tally(data, lidict)
    eng = Dict{String,Int}(); comp = Dict{String,Int}(); leaf = Dict{String,Int}(); tot = 0
    memo = Dict{UInt64,NTuple{3,String}}()          # an address => its innermost frame, of the engine, of the compiler or the engine, of any (Julia code)
    of(ip) = get!(memo, ip) do
        fs = get(lidict, ip, Base.StackTraces.StackFrame[])
        key(f) = string(split(string(f.func), "##")[1], " ", basename(string(f.file)), ":", f.line)
        isb(f) = endswith(string(f.file), "bounds.jl"); isc(f) = isb(f) || occursin("Compiler/", string(f.file))
        first_(p) = (at = findfirst(p, fs); at === nothing ? "" : key(fs[at]))
        (first_(isb), first_(isc), isempty(fs) ? "?" : string(fs[1].func, " ", basename(string(fs[1].file))))
    end
    add!(d, k) = (d[k] = get(d, k, 0) + 1; nothing)
    i = 1; n = length(data)
    while i <= n
        j = i; while j <= n && data[j] != 0; j += 1; end
        if j - i > 4
            e = findfirst(k -> of(data[k])[1] != "", i:j-5)
            if e !== nothing
                tot += 1; add!(eng, of(data[i+e-1])[1]); add!(leaf, of(data[i])[3])
                add!(comp, of(data[i-1+findfirst(k -> of(data[k])[2] != "", i:j-5)])[2])
            end
        end
        i = j + 1
    end
    return tot, eng, comp, leaf
end
tot, eng, comp, leaf = tally(data, lidict)
println("== ", tot, " samples")
for (nm, d, n) in (("innermost of the engine", eng, 60), ("innermost of the compiler or the engine", comp, 60), ("leaf", leaf, 50))
    println("== ", nm); for (k, v) in first(sort(collect(d); by = x -> -x[2]), n); println(lpad(v, 6), "  ", k); end
end

# inclusive: the samples a function of the engine is on the stack in
incl = Dict{String,Int}(); own = Dict{String,Int}()
let i = 1, n = length(data), names = Dict{UInt64,Vector{String}}()
    of(ip) = get!(names, ip) do; String[string(split(string(f.func), "##")[1]) for f in get(lidict, ip, Base.StackTraces.StackFrame[]) if endswith(string(f.file), "bounds.jl") || occursin("Compiler/", string(f.file))]; end
    while i <= n
        j = i; while j <= n && data[j] != 0; j += 1; end
        seen = Set{String}(); first_ = true
        for k in i:j-5, f in of(data[k])
            first_ && (own[f] = get(own, f, 0) + 1; first_ = false)
            f in seen || (push!(seen, f); incl[f] = get(incl, f, 0) + 1)
        end
        i = j + 1
    end
end
println("== inclusive, of the engine and the compiler"); for (k, v) in first(sort(collect(incl); by = x -> -x[2]), 150); println(lpad(v, 6), lpad(get(own, k, 0), 6), "  ", k); end

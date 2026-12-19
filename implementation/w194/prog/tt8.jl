# W-194 (probe p3): the recursion of tt.jl stopped at a tuple of length 8 (`N >= 8` folds per instance), as a trimmed
# program: seven instances suffice, each more complex than the one whose code calls it.
function tt8(a::Vector{String}, pref::NTuple{N,String}) where {N}
    ret = String[]
    N >= 8 && return ret
    for j in a
        append!(ret, tt8(a[2:end], (pref..., "")))
    end
    return ret
end
function @main(args::Vector{String})::Cint
    println(Core.stdout, length(tt8(args, ("",))))
    return Cint(0)
end

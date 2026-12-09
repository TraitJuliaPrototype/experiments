# FT-1b: a plain program with a call that can only raise in its own code, in a branch its data never takes
pushmaybe(v::Vector{Int}, k::Int) = k > 0 ? (push!(v, "a"); 0) : length(v)
function (@main)(args::Vector{String})::Cint
    v = Int[1, 2]
    println(Core.stdout, "n = ", pushmaybe(v, length(args) - 10))
    return 0
end

using A
function (@main)(args::Vector{String})::Cint
    println(Core.stdout, sum(columns!([1, 2, 3 + length(args)])), " ", verbose())
    return 0
end

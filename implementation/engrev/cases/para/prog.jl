using A, B, C
function (@main)(args::Vector{String})::Cint
    println(Core.stdout, total(3 + length(args)), " ", score(Tagged(1, 2.5), t -> t.a, [Tagged(1, 0.5)]))
    return 0
end

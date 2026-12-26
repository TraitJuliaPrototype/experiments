using TraitWorld
function (@main)(args::Vector{String})
    t = Timer(0.01); wait(t); println(stdout, "waited"); return 0
end

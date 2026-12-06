# a program a build refuses below the user's code: a plain callee that passes a value typed Any on
helper(x) = x + 1
@noinline relay(v::Vector{Any}) = helper(v[1])
function (@main)(args::Vector{String})::Cint
    v = Any[length(args)]
    println(Core.stdout, relay(v))
    return 0
end

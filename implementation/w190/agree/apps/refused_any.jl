# a program a build refuses: a value typed Any passed to `string` and to `length`
const BOX = Any[1, "two", 3.0]
function (@main)(args::Vector{String})::Cint
    x = BOX[length(args) + 1]
    println(Core.stdout, string(x))
    println(Core.stdout, length(BOX[2]))
    return 0
end

# W-194 (gate n121): JuliaLang/julia#57873's recursion as a trimmed program. Each step calls the method with a tuple one
# element longer, so a closed build cannot compile every instance it could reach ahead of time. The build must end,
# and its verifier names the call it leaves unresolved, as Julia without the trait design does.
function tt57873(a::Vector{String}, pref)
    ret = String[]
    for j in a
        append!(ret, tt57873(a[2:end], (pref..., "")))
    end
    return ret
end
function @main(args::Vector{String})::Cint
    println(Core.stdout, length(tt57873(args, ("",))))
    return Cint(0)
end

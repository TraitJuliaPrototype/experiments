# a plain program, no library: the handler Julia's own trim refuses
function (@main)(args::Vector{String})::Cint
    try
        println(Core.stdout, parse(Int, args[1]))
    catch e
        println(Core.stderr, sprint(showerror, e))
        return 1
    end
    return 0
end

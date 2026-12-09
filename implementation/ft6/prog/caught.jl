# an exception caught and printed (the plan's §5.1; the review's P9)
function work(n::Int)
    n == 0 && throw(ArgumentError("no input"))
    n == 1 && throw(DomainError(n, "one is too few"))
    return sqrt(-1.0 * n)
end
function @main(args::Vector{String})::Cint
    for n in 0:2
        try
            println(work(n))
        catch e
            showerror(stdout, e)
            println()
            println(e)
        end
    end
    return 0
end

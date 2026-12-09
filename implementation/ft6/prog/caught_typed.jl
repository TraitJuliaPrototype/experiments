# an exception caught around a call whose thrown types inference knows (the handler's exception type), and printed
struct TooFew <: Exception
    n::Int
end
Base.showerror(io::IO, e::TooFew) = (print(io, "TooFew: "); print(io, e.n); nothing)
function work(n::Int)
    n == 0 && throw(TooFew(0))
    n == 1 && throw(DomainError(n))
    return 2n
end
function @main(args::Vector{String})::Cint
    for n in 0:2
        r = try
            work(n)
        catch e
            showerror(stdout, e)
            println()
            -1
        end
        println(r)
    end
    return 0
end

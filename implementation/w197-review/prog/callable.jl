# w197-review: `Callable{Tuple{Int}, Int}` given a function whose result is a Float64 (no member check: the box asserts
# the result on return, traits §9). In a session the call raises TypeError.
using TraitWorld
half(n) = n / 2
app(f::Callable{Tuple{Int}, Int}, n::Int) = f(n) + 1
function @main(args::Vector{String})::Cint
    println(Core.stdout, app(half, length(args)))
    return Cint(0)
end

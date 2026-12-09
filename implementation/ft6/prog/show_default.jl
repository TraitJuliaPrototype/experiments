# Base's default `show` at a struct with no `show` of its own (the plan's §5.1): shown, made a string, a `repr`
struct Point
    x::Int
    y::Float64
end
struct Labeled
    name::String
    at::Point
    tag::Symbol
end
function @main(args::Vector{String})::Cint
    p = Point(length(args), 2.5)
    l = Labeled("a", p, :u)
    # (made a string first: `print(stdout, x)` at a struct reaches `write(io::IO, ::Char)`, which sums `write`'s results,
    # `Any` at a stream typed `IO` (compiler §7.5), a call no build resolves)
    println(string(p))
    println(sprint(show, l))
    s = string(p) * " " * repr(l)
    println(s)
    return 0
end

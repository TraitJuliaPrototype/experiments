# Plain code, no library, built with --trim=unsafe-warn: calls left to run time, at instances only the process ran (question 3).
const X = Ref{Any}(3)
struct A{T}; x::T; end
@noinline h(x::Int) = x + 1
@noinline c(x::Int) = 5                        # a constant: its code needs no machine code
@noinline w(x::Int) = x == 1 ? A(7) : x == 2 ? A(2.5) : x == 3 ? A(0x03) : x == 4 ? A('c') : x == 5 ? A(Int32(9)) : A(nothing)
@noinline k(x::Int) = w(x) isa Union{A{Int},A{Float64},A{UInt8},A{Char},A{Int32},A{Nothing}}      # a constant for the output alone
Core.println(Core.stderr, "process: ", h(X[]), c(X[]), k(X[]))
function tryit(f)
    r = try f(X[]) catch e; e isa MissingCodeError ? "no code" : e isa MethodError ? "no method" : "raised" end
    r isa Int ? (print(Core.stdout, r)) : r isa Bool ? print(Core.stdout, r) : r isa String && print(Core.stdout, r)
    print(Core.stdout, "; ")
end
function (@main)(args::Vector{String})::Cint
    print(Core.stdout, "answer ")
    tryit(h); tryit(c); tryit(k)
    print(Core.stdout, k(length(args) + 3)); println(Core.stdout)
    return 0
end

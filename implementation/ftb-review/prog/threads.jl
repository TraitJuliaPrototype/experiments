# A program whose script leaves a task running on another thread, which compiles while the output is inferred.
struct A{T}; x::T; end
@noinline f(i::Int) = i == 1 ? A(7) : i == 2 ? A(2.5) : i == 3 ? A(0x03) : i == 4 ? A('c') : i == 5 ? A(Int32(9)) : A(nothing)
@noinline s1(v::Int) = v; @noinline s1(v::Float64) = 2; @noinline s1(v::UInt8) = 3
@noinline s1(v::Char) = 4; @noinline s1(v::Int32) = 5; @noinline s1(v::Nothing) = 6
@noinline work(::Val{N}) where {N} = (d = Dict{NTuple{N % 7 + 1,Int},Val{N}}(); d[ntuple(identity, Val(N % 7 + 1))] = Val(N); sum(length, keys(d)))
if get(ENV, "THREADS_ON", "1") == "1"
    const T0 = time()
    const BESIDE = Threads.@spawn begin
        i = 0
        while time() - T0 < parse(Float64, get(ENV, "SECS", "20"))
            Base.invokelatest(work, Val(i += 1)); GC.safepoint()
        end
        Core.println(Core.stderr, "beside: ", i, " instances compiled")
    end
end
function (@main)(args::Vector{String})::Cint
    n = length(args) + 1; s = 0
    for i in n:n+5; s = 10s + s1(f(i).x); end
    println(Core.stdout, "answer ", s)
    return 0
end

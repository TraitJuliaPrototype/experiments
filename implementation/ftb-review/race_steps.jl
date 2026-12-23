# Review of ftb, question (a): the interleaving made certain, no library. Two tasks on two threads.
#     julia -t 2 race_steps.jl
# B compiles `fb`, whose inference runs a generator that waits; A runs a check (`closed_check`, what `fully_typed` calls),
# whose inference runs a generator that waits for B to be compiling; B compiles until the check has ended. A wait ends after 20 s.
const CC = Core.Compiler
const P = Threads.Atomic{Int}(0)
function wait_for(k)
    t = time_ns()
    while P[] < k
        time_ns() - t > 20_000_000_000 && return (Core.println(Core.stderr, "    (gave up waiting for step ", k, ")"); false)
        GC.safepoint(); ccall(:jl_cpu_pause, Cvoid, ())
    end
    return true
end
struct A{T}; x::T; end
@noinline s1(v::Int) = v + 1; @noinline s1(v::Float64) = 2; @noinline s1(v::UInt8) = 3
@noinline s1(v::Char) = 4; @noinline s1(v::Int32) = 5; @noinline s1(v::Nothing) = 6
@generated ga(x::Int) = (P[] == 0 && CC.CLOSED_ACTIVE[] isa CC.ClosedCheck && (P[] = 1; wait_for(2)); :(x))
@generated gb(x::Int) = (P[] == 1 && (P[] = 2; wait_for(3)); :(x))
@noinline f(i::Int) = i == 1 ? A(7) : i == 2 ? A(2.5) : i == 3 ? A(0x03) : i == 4 ? A('c') : i == 5 ? A(Int32(9)) : A(nothing)
entry(i::Int) = s1(f(ga(i)).x)
@generated gw(x::Int) = (P[] == 7 && CC.CLOSED_ACTIVE[] isa CC.ClosedCheck && (P[] = 1; wait_for(2)); :(x))     # (the same, first run alone)
@noinline f0(i::Int) = i == 1 ? A(7) : i == 2 ? A(2.5) : i == 3 ? A(0x03) : i == 4 ? A('c') : i == 5 ? A(Int32(9)) : A(nothing)
entry0(i::Int) = s1(f0(gw(i)).x)
fb(x::Int) = gb(x) + 1
function check(g)
    w = Base.get_world_counter()
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(g),Int}, 1, w)))
    errors, _ = Base.invoke_in_typeinf_world(CC.closed_check, Any[mi], w)
    return length(errors)
end
runb() = (wait_for(1); Base.invokelatest(fb, 1))
println("alone: ", check(entry0), " errors; in progress after: ", typeof(CC.CLOSED_ACTIVE[]))   # (and all the check needs is compiled)
Base.invokelatest(wait_for, 0); precompile(wait_for, (Int,)); precompile(runb, ())
b = Threads.@spawn runb()
n = check(entry)
P[] = max(P[], 3)
wait(b)
println("beside a compile of another thread: ", n, " errors; in progress after both: ", typeof(CC.CLOSED_ACTIVE[]))
@noinline late(i::Int) = i == 1 ? A(7) : i == 2 ? A(2.5) : i == 3 ? A(0x03) : i == 4 ? A('c') : i == 5 ? A(Int32(9)) : A(nothing)
println("a new method's result, inferred after it all: ", Base.infer_return_type(late, (Int,)))

# The Opus review of FT-A3 (e): P6, the register of the check in progress read by a session's inference on another
# thread. Thread 2 runs program checks in a loop; thread 1 infers fresh functions whose result joins six types (Julia's
# joins: a small union or `Any`; the closed build's joins: the union of six). Run on julia `fta3a` and on `next`.
#     julia -t2 --startup-file=no threads.jl
const CC = Base.Compiler
say(xs...) = (println(xs...); flush(stdout))
say("# P6 threads: julia ", Base.GIT_VERSION_INFO.commit_short, ", node ", gethostname(), ", threads ", Threads.nthreads())
target(v::Vector{Float64}) = (sort!(v); string(sum(v)))
const MI = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(target), Vector{Float64}}, 1, Base.get_world_counter()))::Core.MethodMatch)
const N = Ref(0)
function fresh_rt()
    N[] += 1
    f = Core.eval(Main, :($(Symbol(:u, N[]))(x::Int) = x == 1 ? 1 : x == 2 ? 1.0 : x == 3 ? "a" : x == 4 ? :a : x == 5 ? 'a' : nothing))
    return Base.invokelatest(Base.return_types, f, (Int,))[1]
end
# a `@nospecializeinfer` method: a session's inference widens its instance to the compileable signature; a closed
# build's rules (the register's `closed_joins`) keep the call's types (`specialize_method`)
Base.@nospecializeinfer nsi(@nospecialize(x)) = x === nothing ? 0 : 1
const TYPES = Any[Int, Float64, String, Symbol, Char, Int8, Int16, Int32, UInt8, UInt16, UInt32, UInt64, Float32, Bool,
                  Vector{Int}, Vector{Float64}, Dict{Int,Int}, Tuple{Int,Int}, Pair{Int,Int}, Missing]
function fresh_nsi()
    N[] += 1
    T = TYPES[mod1(N[], length(TYPES))]
    f = Core.eval(Main, :($(Symbol(:c, N[]))(x::$T) = nsi(x) + 1))
    Base.invokelatest(Base.return_types, f, (T,))
    return nothing
end
narrow_nsi() = count(mi -> mi.specTypes !== Tuple{typeof(nsi), Any}, Base.specializations(only(methods(nsi))))
function phase(secs)
    seen = Dict{Any,Int}()
    t0 = time()
    while time() - t0 < secs
        rt = fresh_rt()
        seen[rt] = get(seen, rt, 0) + 1
        fresh_nsi()
    end
    return seen, narrow_nsi()
end
say("alone:            ", phase(3), " (the return types seen; instances of nsi at the call's types)")
done = Threads.Atomic{Bool}(false)
checks = Threads.@spawn begin
    n = 0
    while !done[]
        CC.closed_check(Any[MI], Base.get_world_counter(), nothing); n += 1
    end
    n
end
sleep(0.5)
s = phase(8)
done[] = true
say("beside the checks: ", s, " (", fetch(checks), " checks on thread ", Threads.nthreads(), ")")

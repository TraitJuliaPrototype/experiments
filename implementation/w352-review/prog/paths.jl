# w352-review (E-712): the rule "no compile hands out code resting on ended code" on the paths the stage's README does not
# probe, each in a process of its own: `paths.jl <way>`. Every use of FW raises its ImplementError; GW gives 2.
using RP
using RP: run0, run1, nspf, nspg, nsp, ub, constf, constg, FW, GW, GV, Grow, short
const way = ARGS[1]
say(xs...) = println("paths: ", way, ": ", xs...)
if way == "precompile"
    say(precompile(nspf, (Int,)), " ", precompile(constg, ()), " ", run1(nspf, 3), " | ", run0(constg), " | ", run1(ub, 3))
    precompile(ub, (Char,)); for i in 1:1; say(run1(ub, 'c')); end
elseif way == "invoke"
    iv(n) = invoke(nspf, Tuple{Int}, n); iv2(n) = invoke(nsp, Tuple{Grow}, FW(n))
    say(run1(iv, 3), " | ", run1(iv2, 'c'), " | ", run0(() -> invoke(nspf, Tuple{Any}, 0x01)))
    for i in 1:1; say(run0(() -> invoke(nspf, Tuple{Any}, 1.0)), " | ", run0(() -> @invoke nspf(2.0::Any))); end
elseif way == "invokeci"          # a CodeInstance kept from before the failure, invoked after
    ci = Base.specialize_method(only(methods(constg)), Tuple{typeof(constg)}, Core.svec())
    Base.infer_return_type(constg, ())
    c = isdefined(ci, :cache) ? ci.cache : nothing
    say("before ", c === nothing ? "no code" : (Int(c.min_world), Int(c.max_world % Int)))
    say(run0(constg)); say("after ", c === nothing ? "" : (Int(c.min_world), Int(c.max_world % Int)), " ", c === nothing ? "" : run0(() -> invoke(constg, c)))
elseif way == "tasks"
    ts = [Threads.@spawn(run1(nspf, 3)) for i in 1:16]; say(unique(fetch.(ts)))
    for i in 1:1; say(unique(fetch.([Threads.@spawn(run1(nspf, Val(1))) for i in 1:16])), " ", fetch(@async run0(constg))); end
elseif way == "longblock"         # a block that runs on while its callees fail later through invokelatest
    acc = String[]
    for i in 1:3
        push!(acc, Base.invokelatest(run1, nspf, Val(i)), run1(nspf, Val(i)), Base.invokelatest(run1, nspg, Val(i)))
    end
    say(unique(acc))
elseif way == "oldworld"
    w = Base.get_world_counter(); run1(nspf, 3); @eval oldw_later() = 1
    say(Base.invoke_in_world(w, run1, nspf, 3), " | ", Base.invoke_in_world(w, run0, constg), " | ", Base.invoke_in_world(w, run1, nspf, 'c'))
    for i in 1:1; say(Base.invoke_in_world(w, run1, ub, 0x01)); end
elseif way == "finalizer"
    mutable struct Fin; end
    res = String[]
    mk() = (finalizer(x -> push!(res, run1(nspf, 3)), Fin()); nothing)
    mk(); GC.gc(); GC.gc(); say(res); mk(); GC.gc(); GC.gc(); say(res, " ", run1(nspf, 3))
elseif way == "restother"         # one compile's failure rests in another's code: the caller compiled first over a cached callee
    mid(n) = nspf(n); top1(n) = mid(n); top2() = top1(3)
    Base.infer_return_type(top2, ()); Base.infer_return_type(top1, (Int,))
    t2() = (run0(top2), run1(top1, 3)); say(t2(), " ", t2())
    for i in 1:1; say(run0(top2), " ", run1(mid, 3)); end
elseif way == "recursion"         # a cycle of two functions, one with the use; the callers fold it
    even(n) = n <= 0 ? nsp(FW(1)) : odd(n - 1); odd(n) = n <= 0 ? nsp(GW(1)) : even(n - 1)
    for i in 1:1; say(run1(even, 4), " | ", run1(odd, 4), " | ", run1(even, 4)); end
    say(run1(even, 4), " | ", run1(odd, 4))
elseif way == "foldable"          # a constant's evaluation: the use in a function declared foldable
    Base.@assume_effects :foldable fo(n) = nsp(FW(n))
    fo3() = fo(3); fo4() = fo3()
    for i in 1:1; say(run0(fo4), " | ", run0(fo4)); end
    say(run0(fo4), " | ", run0(fo3))
elseif way == "kw"
    kf(; x = FW(1), y = 2) = nsp(x) + y; kc() = kf(; y = 3); kg() = kf(; x = GW(1))
    for i in 1:1; say(run0(kc), " | ", run0(kc), " | ", run0(kg)); end
elseif way == "stored"            # code kept in a typed closure field and in a FunctionWrapper-like cfunction, called in a loop
    struct H{F}; f::F; end; (h::H)(n) = h.f(n)
    h = H(nspf); for i in 1:2; say(run1(h, i), " ", run1(H(nspg), i)); end
end

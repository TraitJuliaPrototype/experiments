# what Julia's own inference of a call of Base's that is given another package's code says of the code it runs: whether a call
# is left to dispatch on a path that returns (`nodyncall`), and which methods outside Julia its edges reach
using TraitWorld
const CC = Base.Compiler
const B = TraitWorld.Bounds
module P
export some, K, Cal
some(x) = x > 5
some(x, y) = x + y
struct K; x::Int; end
Base.:(==)(a::K, b::K) = a.x == b.x
Base.isless(a::K, b::K) = a.x < b.x
Base.show(io::IO, k::K) = print(io, "K", k.x)
struct Cal end
(c::Cal)(x::Int) = x + 1
end
using .P
function reach(sig)
    w = Base.get_world_counter()
    ms = Base._methods_by_ftype(sig, 10, w)
    nat = CC.NativeInterpreter(w)
    out = Any[]; dyn = String[]; eff = String[]; n = 0
    for mm in ms
        mi = CC.specialize_method(mm)
        ci = Base.invoke_in_typeinf_world(CC.typeinf_ext, nat, mi, CC.SOURCE_MODE_NOT_REQUIRED)
        ci === nothing && (push!(dyn, "no ci"); continue)
        e = CC.decode_effects(ci.ipo_purity_bits)
        push!(dyn, string(CC.is_nodyncall(e))); push!(eff, string(e.effect_free))
        seen = IdSet{Any}(); work = Any[ci]
        while !isempty(work)
            c = pop!(work); c in seen && continue; push!(seen, c); n += 1
            c isa Core.CodeInstance || continue
            m = CC.get_ci_mi(c).def
            m isa Method && !B.is_julias(m.module) && (push!(out, m.name); continue)
            isdefined(c, :edges) && for x in c.edges
                x isa Core.CodeInstance && push!(work, x)
                if x isa Core.MethodInstance || x isa Method
                    mx = x isa Method ? x : x.def
                    mx isa Method && !B.is_julias(mx.module) && push!(out, Symbol("mi:", mx.name))
                end
            end
        end
    end
    return (; dyn, eff, n, out = unique(out))
end
function p(f, args...)
    sig = Tuple{map(x -> x isa Type ? Type{x} : typeof(x), (f, args...))...}
    r = try reach(sig) catch e; sprint(showerror, e) end
    println(rpad(string(sig)[1:min(end, 88)], 90), r isa String ? r : string("nodyncall ", join(r.dyn, ","), "  effect_free ", join(r.eff, ","), "  frames ", r.n, "  ", r.out)); flush(stdout)
end
kwp(f, kw, args...) = p(Core.kwcall, kw, f, args...)
v = [9]; ks = [K(1)]
p(map, some, v); p(map, some, (9,)); p(foreach, some, (9,)); p(foreach, some, v); p(filter, some, v); p(sum, some, v); p(count, some, v); p(any, some, v)
p(mapreduce, some, +, v); p(reduce, some, v); p(foldl, some, v); p(Base.broadcasted, some, v); p(Base.materialize, Base.broadcasted(some, v)); p(ntuple, some, 3); p(findfirst, some, v)
p(map, some, Any[9]); p(foreach, some, Any[9]); p(get!, some, Dict{Int,Bool}(), 1); p(Task, some); p(Threads.Task, some); p(Base.Fix2, some, 1); p(Base.Fix2(some, 1), 3); p(∘, some, abs); p(some ∘ abs, 9)
p(map, K, v); p(map, Cal(), v); p(zero, K); p(convert, K, K(1)); p(sizeof, K); p(fieldcount, K); p(Ref{Any}, some); p(Timer, some, 1.0); p(atexit, some); p(string, some); p(println, some); p(sort, v)
kwp(sort, (; by = some), v); kwp(sort, (; lt = some), v); kwp(sum, (; init = 0), some, v)
p(in, K(1), ks); p(==, ks, ks); p(sort, ks); p(sort!, ks); p(string, K(1)); p(println, K(1)); p(print, stdout, K(1)); p(push!, ks, K(1)); p(maximum, ks); p(get, Dict{K,Int}(), K(1), 1); p(getindex, Dict{K,Int}(), K(1)); p(hash, K(1))
p(repr, K(1)); p(push!, v, 1); p(string, 1, "a"); p(show, stdout, 1.0); p(join, v, ","); p(unique, ks); p(copy, ks); p(similar, ks); p(vcat, ks, ks); p(collect, ks); p(Vector{K}, undef, 3); p(fill, K(1), 3); p(lock, some, ReentrantLock()); p(open, some, "x"); p(Threads.threading_run, some, true)

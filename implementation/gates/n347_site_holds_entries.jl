# n347 (finding 1048): a call site answers a dynamic call at a method that is compiled once for all tuples, types or functions, a constructor, and a builtin held as a value; and it follows
# definitions as every call does. Its cache holds a method-cache entry without guard signatures as it is (gf.c, `site_cache_ok`). JULIA_DISPATCH_PROFILE counts how each lookup was answered.
bad = 0; ok(c, what) = (println(c ? "ok    " : "WRONG ", what); c || (global bad += 1); c)
call(f, xs...) = Base.inferencebarrier(f)(xs...)         # one site for each number of arguments
struct P347{T}; x::T; end
tup(@nospecialize(t::Tuple), i::Int) = :tuple; typ(@nospecialize(T::Type), s::Symbol) = :type; fun(@nospecialize(f::Function)) = :function; any_(@nospecialize(x)) = :any
at(g, vs) = [Base.invokelatest(g, v) for v in vs]
gt(v) = call(tup, v, 1); gT(v) = call(typ, v, :a); gf_(v) = call(fun, v); ga(v) = call(any_, v)
ts = Any[(1,), ("a", 2), (), (1.0, :b, 3)]; Ts = Any[Int, Vector, Union{Int, String}, Union{}]; fs = Any[sin, x -> x, +, string]; as = Any[1, "a", Int, sin, (1,)]
for _ in 1:3; ok(all(==(:tuple), at(gt, ts)) && all(==(:type), at(gT, Ts)) && all(==(:function), at(gf_, fs)) && all(==(:any), at(ga, as)), "each site answers for every type"); end
notin(f, x) = try; f(x); catch e; e isa MethodError; end
ok(notin(gt, [1]) === true && notin(gT, 1) === true && notin(gf_, Int) === true, "a value of another kind is a MethodError")
tup(t::Tuple{Int}, i::Int) = :one; typ(::Type{Int}, s::Symbol) = :int; fun(::typeof(sin)) = :sin; any_(::Type) = :atype
ok(at(gt, ts) == [:one, :tuple, :tuple, :tuple] && at(gT, Ts) == [:int, :type, :type, :type] && at(gf_, fs) == [:sin, :function, :function, :function] && at(ga, as) == [:any, :any, :atype, :any, :any], "more specific methods, defined later, are called")
for (f, s) in ((tup, Tuple{Tuple{Int}, Int}), (typ, Tuple{Type{Int}, Symbol}), (fun, Tuple{typeof(sin)}), (any_, Tuple{Type})); Base.delete_method(which(f, s)); end
ok(all(==(:tuple), at(gt, ts)) && all(==(:type), at(gT, Ts)) && all(==(:function), at(gf_, fs)) && all(==(:any), at(ga, as)), "deleted, they are not")
gc(T, x) = call(T, x); ok([gc(T, x) for T in Any[P347, P347{Any}, P347{Int}, Some], x in Any[1, 0x02]] == [P347(1) P347(0x02); P347{Any}(1) P347{Any}(0x02); P347{Int}(1) P347{Int}(2); Some(1) Some(0x02)], "constructors at one site")
b(f, x, y) = call(f, x, y); ok([b(f, (1, 2), 1) for f in Any[getfield, ===, tuple, getindex]] == Any[1, false, ((1, 2), 1), 1], "builtins at one site")
code = """
tup(@nospecialize(t::Tuple), i::Int) = i; struct Q; x::Int; end; const G = Ref{Any}(getfield)
g(xs) = (n = 0; for x in xs; n += Base.inferencebarrier(tup)(x, 1)::Int; n += (Base.inferencebarrier(Q)(1)::Q).x; n += G[](x, 1)::Int; end; n)
g(Any[(i, i) for i in 1:3]); xs = Any[isodd(i) ? (i, 1.0) : (i, "a", 2) for i in 1:100_000]; ccall(:jl_dispatch_profile_reset, Cvoid, ()); g(xs)
"""
out = IOBuffer(); run(pipeline(addenv(`$(joinpath(Sys.BINDIR, "julia")) --startup-file=no -e $code`, "JULIA_DISPATCH_PROFILE" => "1"); stderr = out, stdout = out))
rows = split(String(take!(out)), "\n")
for (name, pat) in ("a method for all tuples" => r"\d+ +Main\.tup .* (\d+)/(\d+)/(\d+)/(\d+)$", "a constructor" => r"\d+ +Main\.Q .* (\d+)/(\d+)/(\d+)/(\d+)$", "a builtin held as a value" => r"\d+ +Core\.getfield .* (\d+)/(\d+)/(\d+)/(\d+)$")
    m = nothing; for l in rows; k = match(pat, l); k === nothing || (m = k); end
    c = m === nothing ? (0, 0, 0, 0) : parse.(Int, Tuple(m.captures)); ok(c[1] >= 90_000 && c[1] > 50 * sum(c[2:4]), "$name: $(c[1]) of $(sum(c)) calls answered at the site")
end
bad == 0 ? println("PASS") : (println("FAIL: $bad"); exit(1))

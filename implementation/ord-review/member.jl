# member.jl <entry order>: a cycle over both policies whose facts frames ask a trait's membership (a test, a dispatch at the trait, a type parameter's bound); then
# a membership is added (each answer must change, from every entry), another type's (nothing ends), a method at the member, and the membership is deleted.
using TraitWorld
module Q; @noinline call(f, x, n) = f(x, n); inl(f, x, n) = f(x, n); @eval bnd(f, x, n) = ($(Expr(:meta, :facts_boundary)); f(x, n)); end
module T; using TraitWorld; Base.Experimental.@compiler_options facts = true
import ..Q; @trait X; struct S end; struct U end; struct Z end
g(x) = 1; g(::X) = 100
par(x::T, y::T) where {T<:X} = 1000; par(x, y) = 0
ask(x) = (x isa X ? 10 : 0) + g(x) + par(x, x)
r1(x, n) = n <= 0 ? ask(x) : Q.call(r1, x, n - 1)                     # through a plain function
r2(x, n) = n <= 0 ? ask(x) : Q.bnd(r2b, x, n - 1); r2b(x, n) = n <= 0 ? ask(x) : Q.call(r2, x, n - 1)
r3(x, n) = n <= 0 ? ask(x) : sum(y -> r3(x, n - 1), (1,))                # through Base
r4(x, n) = n <= 0 ? 0 : Q.inl(r4, x, n - 1) + Q.bnd(asks, x, n); asks(x, n) = ask(x)
end
p1(x) = T.r1(x, 3); p2(x) = T.r2(x, 3); p3(x) = T.r3(x, 3); p4(x) = T.r4(x, 2)      # plain callers
rp(x, n) = n <= 0 ? T.ask(x) : T.r5(x, n - 1); Core.eval(T, :(r5(x, n) = Main.rp(x, n))); p5(x) = rp(x, 3)      # the recursion's other half plain
k1() = T.r1(T.S(), 3)                                                                   # the member known as a constant
fs = Any[p1, p2, p3, p4, p5, x -> T.r1(x, 2), x -> T.r2b(x, 2), x -> Q.call(T.r1, x, 2), x -> Q.bnd(T.r2b, x, 2)]
using Random; o = randperm(Xoshiro(parse(Int, ARGS[1])), length(fs)); call(f, x) = Base.invokelatest(f, x)
all_(x) = [call(f, x) for f in fs[o]][invperm(o)]
code(f, x) = (mi = Base.method_instance(f, (typeof(x),)); c = mi.cache; out = []; while true; push!(out, c); isdefined(c, :next) || break; c = c.next; end; out)
rcode() = [(string(m.name), mi.specTypes, ci) for f in (T.r1, T.r2, T.r2b, T.r3, T.r4, T.r5, T.asks, T.ask, rp, p1, p2, p3, p4, p5, Q.call, Q.bnd, Q.inl) for m in methods(f) for mi in Base.specializations(m) if isdefined(mi, :cache) for ci in (c = mi.cache; v = [c]; while isdefined(c, :next); c = c.next; push!(v, c); end; v) if ci.owner === nothing]
live(T_) = count(c -> occursin(string(T_), string(c[2])) && c[3].max_world == typemax(UInt), rcode())
want(v) = [v, v, v, 2v, v, v, v, v, v]; ck(s, x, v) = (a = all_(x); a == want(v) || println("   STALE OR WRONG ", s, ": ", a, " want ", want(v)); a == want(v))
ok = ck("before", T.S(), 1) & ck("before", T.U(), 1) & (call(x -> k1(), 1) == 1)
ls, lu = live(T.S), live(T.U)
Core.eval(T, :(@implement X S)); s1, u1 = live(T.S), live(T.U)
ok &= ck("a member", T.S(), 1110) & ck("no member", T.U(), 1) & (call(x -> k1(), 1) == 1110)
Core.eval(T, :(@implement X Z)); s2, u2 = live(T.S), live(T.U)
Core.eval(T, :(g(::S) = 5)); s3, u3 = live(T.S), live(T.U); ok &= ck("a method at the member", T.S(), 1015) & ck("no member", T.U(), 1)
TraitWorld.delete_membership(T.X, T.S); s4, u4 = live(T.S), live(T.U); ok &= ck("deleted", T.S(), 5) & (call(x -> k1(), 1) == 5)
println("order ", ARGS[1], ok ? " right" : " WRONG", "; live instances about S, U: at first $ls, $lu; S joins $s1, $u1; Z joins $s2, $u2; a method at S $s3, $u3; S leaves $s4, $u4")

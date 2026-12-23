# m424-review (E-816): the world in which inference asks. Each answer folded for world w against what runs in w.   worlds.jl
using TraitWorld, Base.Threads
@trait Q
struct Foo{T<:Q} end
struct Col{E,V<:AbstractVector{<:E}} end
bad = Ref(0); chk(n, a, e) = (a == e || (bad[] += 1); println(a == e ? "ok    " : "WRONG ", rpad(n, 44), a, a == e ? "" : "  expected $e"); flush(stdout))
struct HT; x::Int; end
f(x) = Foo{typeof(x)}; g(x) = Col{Q,Vector{typeof(x)}}; i(x) = x isa Q
rt(h, w) = (r = Base.return_types(h, (HT,); world = w)[1]; r === Union{} ? "raises" : r === Type ? "run" : r === Bool || r <: Type ? "made" : string(r))
fold(h, w) = (c = code_typed(h, (HT,); world = w)[1][1].code[end]; c isa Core.ReturnNode && isdefined(c, :val) ? (c.val === true ? "true" : c.val === false ? "false" : c.val isa Type || c.val isa QuoteNode ? "constant" : "run") : "raises")
w0 = Base.get_world_counter(); @implement Q HT
w1 = Base.get_world_counter(); delete_membership(Q, HT)
w2 = Base.get_world_counter(); @implement Q HT
w3 = Base.get_world_counter()
for (n, w, e) in (("w0, none", w0, "raises"), ("w1, member", w1, "made"), ("w2, ended", w2, "raises"), ("w3, again", w3, "made"))
    chk("invoke_in_world f, $n", try Base.invoke_in_world(w, f, HT(1)); "made" catch; "raises" end, e)
    chk("invoke_in_world g, $n", try Base.invoke_in_world(w, g, HT(1)); "made" catch; "raises" end, e)
    chk("isa, $n", string(Base.invoke_in_world(w, i, HT(1))), e == "made" ? "true" : "false")
    # (after the run: reflection asks in the caller's world where no code exists, `reflworld.jl`, finding 466)
    for (h, m) in ((f, "f"), (g, "g")); a = rt(h, w); chk("return_types $m, $n" * (a == "run" ? " (left to the run)" : ""), a == "run" ? e : a, e); end
end
# validity: the code inferred for w1 must not be valid outside it
for (h, n) in ((f, "f"), (g, "g"))
    m = Base.method_instance(h, (HT,)); c = m.cache; bads = 0
    while true
        r = c.rettype === Union{} ? "raises" : c.rettype === Type ? "run" : "made"
        for (w, e) in ((w0, "raises"), (w1, "made"), (w2, "raises"), (w3, "made"))
            c.min_world <= w <= c.max_world && r != e && r != "run" && (bads += 1)
        end
        isdefined(c, :next) || break; c = c.next
    end
    chk("code instances of $n valid in a wrong world", bads, 0)
end
# precompile() before the membership
struct HP; x::Int; end
fp(x) = Foo{typeof(x)}; precompile(fp, (HP,)); @implement Q HP
chk("precompile before", try fp(HP(1)); "made" catch; "raises" end, "made")
# code compiled by tasks while another declares and ends memberships
N = 150; wrong = Atomic{Int}(0); done = Atomic{Bool}(false)
for k in 1:N; @eval (struct $(Symbol(:S, k)); x::Int; end; $(Symbol(:fs, k))(x) = Foo{typeof(x)}; $(Symbol(:gs, k))(x) = (try; Foo{typeof(x)}; 1; catch; 0; end)); end
const cur = Atomic{Int}(1)
ts = [Threads.@spawn begin
    while !done[]
        k = cur[]; w = Base.get_world_counter(); S = getglobal(Main, Symbol(:S, k)); x = Base.invokelatest(S, 1)
        a = Base.invoke_in_world(w, getglobal(Main, Symbol(:gs, k)), x); r = try Base.invoke_in_world(w, getglobal(Main, Symbol(:fs, k)), x); 1 catch; 0 end
        e = Base.invoke_in_world(w, i, x) ? 1 : 0
        (a == e && r == e) || atomic_add!(wrong, 1)
        yield()
    end
end for _ in 1:3]
for k in 1:N
    cur[] = k; S = getglobal(Main, Symbol(:S, k)); sleep(0.002)
    Core.eval(Main, :(@implement Q $(Symbol(:S, k)))); sleep(0.002); isodd(k) && Core.eval(Main, :(delete_membership(Q, $(Symbol(:S, k)))))
    for (h, n) in ((Symbol(:gs, k), 0),); r = Base.invokelatest(getglobal(Main, h), Base.invokelatest(S, 1)); r == (isodd(k) ? 0 : 1) || atomic_add!(wrong, 1); end
end
done[] = true; foreach(wait, ts); chk("tasks beside declarations, wrong", wrong[], 0)
println(bad[] == 0 ? "worlds: OK" : "worlds: $(bad[]) WRONG")

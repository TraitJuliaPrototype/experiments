# (a) Tasks that infer, in the latest world and in an old one, while images with absences and memberships load.     stress.jl write <dir> | run <seed>
const N = 240; const NJ = 6
if ARGS[1] == "write"
    pkg(p, body) = (mkpath(joinpath(ARGS[2], p, "src")); write(joinpath(ARGS[2], p, "src", p * ".jl"), "module $p\nusing TraitWorld\n" * body * "\nend\n"))
    pkg("StT", join(["@trait Q$i; struct B$i end; abstract type Ab$i end; struct C$i <: Ab$i end; struct Vec$i{T} end; mutable struct H$i; x::Q$i; end; g$i(x) = 0; g$i(x::B$i) = 1; g$i(x::Vec$i) = 2" for i in 1:N], "\n") *
        "\nstruct Bx{T}; x::T; end\nf(b::Bx{T}, ::Type{Q}) where {T,Q} = b.x isa Q\nt(b::Bx{T}, ::Type{Q}) where {T,Q} = (b.x, 1) isa Tuple{Q,Int}\nd(h, g) = g(h.x)\nk(b, ::Type{Q}) where {Q} = b.x isa Q ? 1 : 0")
    for u in 1:4; pkg("StU$u", "using StT\n" * join(["f$i(b::StT.Bx{StT.B$i}) = b.x isa StT.Q$i; c$i(b::StT.Bx{StT.Ab$i}) = b.x isa StT.Q$i; h$i(r::StT.H$i) = StT.g$i(r.x); precompile(f$i, (StT.Bx{StT.B$i},)); precompile(c$i, (StT.Bx{StT.Ab$i},)); precompile(h$i, (StT.H$i,))" for i in 1:N], "\n")); end
    for j in 1:NJ; pkg("StJ$j", "using StT\n" * join(["import StT: Q$i, B$i, C$i, Vec$i; @implement Q$i B$i; $(isodd(i) ? "@implement Q$i C$i" : "@implement Q$i Vec$i{T} where {T}")" for i in j:NJ+1:N], "\n")); end
    exit()
end
using TraitWorld, Random, StT
const CC = Base.Compiler; const seed = parse(Int, ARGS[2]); const stop = Threads.Atomic{Bool}(false); const cnt = Threads.Atomic{Int}(0)
gt(s, i) = getfield(StT, Symbol(s, i))
function infer(rng, i)
    Q = gt(:Q, i); B = StT.Bx{gt(:B, i)}; A = StT.Bx{gt(:Ab, i)}
    r = rand(rng, 1:6)
    r == 1 ? precompile(StT.f, (B, Type{Q})) : r == 2 ? precompile(StT.f, (A, Type{Q})) : r == 3 ? precompile(StT.t, (B, Type{Q})) : r == 4 ? precompile(StT.d, (gt(:H, i), typeof(gt(:g, i)))) : r == 5 ? precompile(StT.k, (B, Type{Q})) : precompile(StT.k, (A, Type{Q}))
    Threads.atomic_add!(cnt, 1)
end
const old = Base.get_world_counter()
ts = [Threads.@spawn begin
    rng = Xoshiro(seed * 100 + t)
    while !stop[]; i = rand(rng, 1:N); t % 3 == 0 ? Base.invoke_in_world(old, infer, rng, i) : Base.invokelatest(infer, rng, i); yield(); end
end for t in 1:2Threads.nthreads()]
order = shuffle(Xoshiro(seed), [["StU$u" for u in 1:4]; ["StJ$j" for j in 1:NJ]])
for p in order; Base.require(Main, Symbol(p)); sleep(0.05); end
stop[] = true; foreach(wait, ts)
Base.invokelatest() do
    bad = 0; n = 0
    say(what, i, o, w) = (n += 1; o === w || (bad += 1; bad < 8 && println("WRONG ", what, " ", i, ": ", o, ", wanted ", w)))
    for i in 1:N
        Q, B, C, V = gt(:Q, i), gt(:B, i), gt(:C, i), gt(:Vec, i); j = i % (NJ + 1) != 0; b = StT.Bx(B()); a = StT.Bx{gt(:Ab, i)}(C())
        for u in 1:4; U = Base.loaded_modules[Base.PkgId("StU$u")]; say("U$u f", i, getfield(U, Symbol(:f, i))(b), j); say("U$u c", i, getfield(U, Symbol(:c, i))(a), j && isodd(i))
            j && say("U$u h", i, getfield(U, Symbol(:h, i))(gt(:H, i)(iseven(i) ? V{Int}() : B())), iseven(i) ? 2 : 1); end
        say("f", i, StT.f(b, Q), j); say("f abstract", i, StT.f(a, Q), j && isodd(i)); say("t", i, StT.t(b, Q), j); say("k", i, StT.k(b, Q), Int(j)); say("k abstract", i, StT.k(a, Q), Int(j && isodd(i)))
        j && say("d", i, StT.d(gt(:H, i)(iseven(i) ? V{Int}() : B()), gt(:g, i)), iseven(i) ? 2 : 1)
    end
    println("seed ", seed, " threads ", Threads.nthreads(), " order ", join(order, " "), ": inferred ", cnt[], " times, asked ", n, ", wrong ", bad)
end

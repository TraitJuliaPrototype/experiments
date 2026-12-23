# m510-review (E-897): tasks that compile and ask while another declares.     conc.jl <seed>, with threads
# Every task defines callers of its own at a type (`tq`, `isa`, a meet), asks them, and at the end asks again: the last answers are the last world's.
using TraitWorld, Random; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn)
const S = parse(Int, ARGS[1]); const N = 24
@trait Q; @trait R; @trait R2; @trait PB{E<:R}
struct Fi{T<:Q}; x::Int; end; struct No{T}; v::Union{Nothing,Fi{T}}; end
for i in 1:N; @eval struct $(Symbol(:T, i)) end; end
const TS = [getglobal(Main, Symbol(:T, i)) for i in 1:N]
h(::Type{T}, y::Fi{T}) where {T} = 1; h(::Type{T}, y) where {T} = 0
@implement Q Vector{T} where {T<:R}
@implement R Vector{T} where {T<:R2}
@implement PB{T} Matrix{T} where {T}
const go = Threads.Atomic{Bool}(true); const RES = [Any[] for _ in 1:Threads.nthreads()]
ask(f) = try Base.invokelatest(f) catch e; e isa TypeError ? :raises : rethrow() end
mk(T, k) = k == 1 ? (@eval () -> Vector{$T} <: Q) : k == 2 ? (@eval () -> Vector{$T}(undef, 0) isa Q) : k == 3 ? (@eval () -> Vector{Vector{$T}} <: Q) : k == 4 ? (@eval () -> (Fi{Vector{$T}}; true)) : k == 5 ? (@eval () -> Matrix{$T} <: PB) : (@eval () -> (No{Vector{$T}}; true))
want(k, inR, inR2) = k == 3 ? inR2 : k in (4, 6) ? (inR ? true : :raises) : inR
ts = map(1:Threads.nthreads()-1) do w
    Threads.@spawn begin
        r = Xoshiro(S * 100 + w); fs = Any[]
        while go[]
            i = rand(r, 1:N); k = rand(r, 1:6); f = mk(TS[i], k); push!(fs, (i, k, f)); ask(f); isempty(fs) || ask(rand(r, fs)[3])
        end
        fs
    end
end
r = Xoshiro(S); inR = falses(N); inR2 = falses(N)
for _ in 1:40
    i = rand(r, 1:N); X, st = rand(r, Bool) ? ("R", inR) : ("R2", inR2); s = st[i] ? "delete_membership($X, T$i)" : "@implement $X T$i"
    Core.eval(Main, Meta.parse(s)); st[i] = !st[i]; sleep(0.01)
end
go[] = false; bad = 0; n = 0
for t in ts, (i, k, f) in fetch(t)
    global n += 1; a = ask(f); w = want(k, inR[i], inR2[i]); a === w || (global bad += 1; bad < 6 && println("  WRONG way $k at T$i: $a, wanted $w"))
end
println("seed $S callers $n wrong $bad ", bad == 0 ? "right" : "WRONG")

# project: TraitWorld
# Gate n158 (finding 393; compiler §10.4): a use noted by inference that no compile asked for is answered before the code runs.
# `Base.return_types` infers a function to a constant that rests on a failing member; the function is then called from an
# interpreted statement, with no compile between, so nothing but the call itself can answer the note. The use raises, at
# the first call and later. Beside it a passing member's code, inferred the same way, gives its value.
using TraitWorld
@trait Grow8 begin
    gsz(x::Grow8)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow8 FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow8 GW{P} where {P}
nsp(@nospecialize(x::Grow8)) = gsz(x)
@noinline g(n) = nsp(FW(n))
@noinline h(n) = nsp(GW(n))
Base.return_types(g, (Int,)); Base.return_types(h, (Int,))
isdefined(Base.method_instance(g, (Int,)), :cache) || error("n158: reflection kept no code: the gate tests nothing")
const res = Any[nothing, nothing, nothing]
try; res[1] = g(1); catch err; res[1] = err; end
try; res[2] = g(1); catch err; res[2] = err; end
try; res[3] = h(1); catch err; res[3] = err; end
all(x -> x isa ImplementError, res[1:2]) || error("n158_noted_by_reflection: the failing member's use gives ", res[1:2])
res[3] === 2 || error("n158_noted_by_reflection: the passing member's use gives ", res[3])
println("n158_noted_by_reflection: OK")

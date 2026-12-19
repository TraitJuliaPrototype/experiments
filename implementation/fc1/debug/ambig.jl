# fc1, E-609 (B5): what Julia's lookup returns at a value known by a set where two methods are ambiguous at one member,
# and what the record and the bits say (gate n115's shape, and open issue 282 (c)'s `isequal`, `==`, `hash` at a set).
using TraitWorld
const CC = Base.Compiler
module G
using TraitWorld
@trait_module
export Sh, A, B, g
@trait Sh begin
    ar(s::Sh)::Float64
end
struct A; a::Float64; end
struct B; b::Float64; end
@implement Sh A begin
    ar(s) = s.a
end
@implement Sh B begin
    ar(s) = s.b
end
g(x::Sh, y::Int) = 1
g(x::A, y) = 2
h(x::Sh, y::Integer) = 1
h(x::Any, y::Int) = 2
end
world = Base.get_world_counter()
for (f, tt) in ((G.g, Tuple{G.Sh, Int}), (G.h, Tuple{G.Sh, Int}), (isequal, Tuple{G.Sh, G.Sh}), (==, Tuple{G.Sh, G.Sh}), (hash, Tuple{G.Sh}))
    T = Tuple{typeof(f), tt.parameters...}
    r = CC.findall(T, CC.method_table(CC.NativeInterpreter(world)); limit = -1)
    println(f, tt, ": matches ", r === nothing ? nothing : length(r.matches), " ambig ", r === nothing ? nothing : r.ambig,
            " | ", r === nothing ? "" : [m.method.sig for m in r.matches])
end
eval(Base.pushmeta!(:(fg(v::Vector{G.Sh}) = G.g(v[1], 1)), :fully_typed_warn))
eval(Base.pushmeta!(:(fh(v::Vector{G.Sh}) = G.h(v[1], 1)), :fully_typed_warn))
eval(Base.pushmeta!(:(fq(v::Vector{G.Sh}) = isequal(v[1], v[2])), :fully_typed_warn))
for (f, mod) in ((fg, G), (fh, G), (fq, Base))
    precompile(f, (Vector{G.Sh},))
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), Vector{G.Sh}}, 1, Base.get_world_counter())))
    ci = mi.cache
    while !(ci.owner === nothing && ci.max_world == typemax(UInt) && CC.ci_policy_facts(ci)); ci = ci.next; end
    e = CC.decode_effects(ci.ipo_purity_bits)
    r = CC.call_record(ci)
    println(f, ": nodyncall ", CC.is_nodyncall(e), " | rows ", r === nothing ? nothing :
            [(x.pc, x.kind, string(x.flags; base = 16), x.callee) for x in r.rows if x.flags & CC.CRF_NESTED == 0])
    src = only(Base.code_typed_by_type(Tuple{typeof(f), Vector{G.Sh}}; optimize = true, interp = CC.NativeInterpreter(Base.get_world_counter(); facts = true)))[1]
    println("   code: ", [string(st) for st in src.code if Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke)])
end

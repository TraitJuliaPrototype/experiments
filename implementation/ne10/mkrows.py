#!/usr/bin/env python3
# ne10: writes the corpus rows M1 to M44 (../must-refuse/rows/m*.jl) from the table of ways: mkrows.py <directory> [readme]
import sys
DEP = '''module N10_{i}D
using TraitWorld
@enforce_fully_typed @trait_module
export d, dk, K, It, HOOK, h
d(x::Int)::Int = x + 1
{H}{KW}struct K; x::Int; end
Base.:(==)(a::K, b::K)::Bool = a.x == b.x
const HOOK = Any[]
end
'''.replace('export d, dk, K, It, HOOK, h', 'export d, dk, K, HOOK')
# (a function no entry of the package reaches, whose every call raises)
UNREAD = 'h(x::Int) = push!(Int[], "x")[1]\n'
PLAIN = '''module N10_{i}P
export some, QK
some(x) = (Base.inferencebarrier(x > 0 ? "a" : 1) + 1; nothing)
struct QK; x::Int; end
Base.:(==)(a::QK, b::QK) = (some(a.x); true)
end
'''
OWN = 'bad(x::Int) = push!(Int[], "x")[1]\ngood(x::Int)::Int = x + 1\n'
W3 = 'w(t::Tuple{})::Int = 1\nw(t::Tuple{Int})::Int = 1\nw(t::Tuple{Int,Int})::Int = 1\n'
def e(b): return f'e(x::Int)::Int = ({b}; 0)'
O = 'o(s::String)::Int = 1\n'
R = []
def r(way, finding, expect, body, call='e(1)', dep='', dev=None, name=None): R.append((way, finding, expect, body, call, dep, dev, name))
no = 'refuse'; ok = 'pass'
# 456: another package's code reached through Julia's
r('`invoke` of a method no check read', 456, no, e('invoke(some, Tuple{Any}, x)'), dep='P')
r('a function of a checked package that no entry reaches, given to `map`', 456, no, e('map(N10_{i}D.h, [x])'), dep='D')
r('a function of a package no check read, given to `foreach`', 456, no, e('foreach(some, (x,))'), dep='P')
r('the same in a broadcast', 456, no, e('some.([x])'), dep='P')
r('a method of Base\'s function reached by a value\'s type: `in` runs a plain package\'s `==`', 456, no, 'e(v::Vector{QK}, q::QK)::Int = q in v ? 1 : 0', 'e([N10_{i}P.QK(1)], N10_{i}P.QK(1))', dep='P')
r('a function given to a call of Julia\'s that leaves it to dispatch (`map` at a `Vector{Any}`)', 456, no, e('map(N10_{i}D.h, Any[x])'), dep='D')
r('a callable struct of the module\'s own given to `map`, no entry of its check', 456, no, OWN + 'struct Cl; end\n(::Cl)(y::Int) = bad(y)\n' + e('map(Cl(), [x])'))
r('a function kept for later (`Timer`)', 456, no, e('close(Timer(some, 100.0)); some(1)'), dep='P')
# 489: ways to run code by name, in another world
r('`@invokelatest`: Julia types it `Any`, and it raises in strict mode', 489, no, OWN + e('Base.@invokelatest bad(x)'))
r('`invoke_in_world`', 489, no, OWN + e('Base.invoke_in_world(Base.get_world_counter(), bad, x)'))
r('`invoke` with keywords', 489, no, e('invoke(sort, Tuple{Any}, [x]; rev = true)'))
r('`Core.eval` of an expression', 489, no, OWN + e('Core.eval(@__MODULE__, :(bad(1)))'))
r('a call of a value whose type names no function', 489, no, e('r = Ref{Any}(N10_{i}D.h); r[](x)'), dep='D')
r('a call of a field typed `Function`, of an argument', 489, no, 'struct Bx; f::Function; end\nmk() = Bx(b -> push!(Int[], "x"))\nexport mk\ne(b::Bx)::Int = (b.f(1); 0)', 'e(N10_{i}.mk())')
r('a call of an opaque closure whose body the call does not know', 489, no, 'struct Bo; f::Core.OpaqueClosure{Tuple{Int},Int}; end\ne(b::Bo)::Int = b.f(1)', 'e(N10_{i}.Bo(Base.Experimental.@opaque Tuple{Int}->Int y -> push!(Int[], "x")[1]))')
# code Julia's runtime runs on its own
r('a module\'s `__init__`', 'none before', no, OWN + '__init__() = (Base.inferencebarrier(true) || bad(1); nothing)\ne(x::Int)::Int = x', '__init__(); N10_{i}.bad(1)')
r('a `@ccallable` method', 'none before', no, OWN + 'Base.@ccallable ccf_{i}(x::Int)::Int = bad(x)\ne(x::Int)::Int = x', 'ccf_{i}(1)')
r('a generated function\'s generator that raises', 'none before', no, '@generated g(y) = push!(Int[], "x")\n' + e('g(x)'))
r('a generated entry whose body is another at another type', 'none before', no, O + '@generated e(x::T) where {T} = T === Int ? :(o(x)) : :(1)')
# 487: a recursion inference stops following
r('a recursion whose types grow, its result unused', 487, no, W3 + 'p(t::Tuple, n::Int)::Int = (n <= 0 ? (w(t); return 1) : p((t..., 1), n - 1); 1)\ne(x::Int)::Int = p((), x)', 'e(9)')
r('the same through two functions', 487, no, W3 + 'p(t::Tuple, n::Int)::Int = (n <= 0 ? (w(t); return 1) : q((t..., 1), n - 1); 1)\nq(t::Tuple, n::Int)::Int = (p((t..., 1), n - 1); 1)\ne(x::Int)::Int = p((), x)', 'e(9)')
r('the same through a struct\'s parameter', 487, no, 'struct B{T}; x::T; end\nw(t::B{Int})::Int = 1\nw(t::B{B{Int}})::Int = 1\nw(t::B{B{B{Int}}})::Int = 1\np(t::B, n::Int)::Int = (n <= 0 ? (w(t); return 1) : p(B(t), n - 1); 1)\ne(x::Int)::Int = p(B(1), x)', 'e(9)')
r('the same through `invoke`', 487, no, W3 + 'p(t::Tuple, n::Int)::Int = (n <= 0 ? (w(t); return 1) : invoke(p, Tuple{Tuple,Int}, (t..., 1), n - 1); 1)\ne(x::Int)::Int = p((), x)', 'e(9)')
# 483, 452: keywords
r('a keyword read at its default only, of a union type', 483, no, O + 'e(x::Int; k::Union{Int,String} = "a")::Int = o(k)', 'e(1; k = 2)')
r('a required keyword', 483, no, O + 'e(x::Int; k::Int)::Int = o(k)', 'e(1; k = 2)')
r('an untyped keyword', 483, no, O + 'e(x::Int; k = "a")::Int = o(k)', 'e(1; k = 2)')
r('a keyword at a trait bound', 483, no, O + 'e(x::Int; k::T = 1) where {T <: Base.Arithmetic} = k isa Int ? 1 : o(k)', 'e(1; k = 2.0)')
r('a keyword\'s default that reads another keyword', 483, no, O + 'e(x::Int; a = "s", b = o(a))::Int = b', 'e(1; a = 2)')
r('keywords of any name, `k...`', 483, no, O + 'e(x::Int; k...)::Int = isempty(k) ? 1 : o(x)', 'e(1; a = 1)')
r('a keyword another checked package\'s function has not', 452, no, e('dk(x; q = 2)'), dep='D')
r('a keyword outside its declared type', 452, no, e('dk(x; k = "a")'), dep='D')
# beside them, correct programs
r('a checked package\'s function given to `map`, `foreach` and a broadcast', 456, ok, e('map(d, [x]); foreach(d, (x,)); d.([x])'), dep='D')
r('`invoke` of a checked package\'s method', 456, ok, 'e(x::Int)::Int = invoke(d, Tuple{Int}, x)', dep='D')
r('`in` with a checked package\'s `==`', 456, ok, 'e(x::Int)::Int = K(x) in [K(x)] ? 1 : 0', dep='D')
r('the module\'s own exported function given to `map`', 456, ok, 'export good\n' + OWN.split('\n')[1] + '\n' + e('map(good, [x])'))
r('a constructor given to `map`', 456, ok, e('map(K, [x])'), dep='D')
r('`invokelatest` of a named function', 489, ok, 'e(x::Int)::Int = (Base.invokelatest(d, x); 0)', dep='D')
r('a recursion at the same types, its result unused', 487, ok, 'p(n::Int)::Int = (n <= 0 && return 1; p(n - 1); 1)\ne(x::Int)::Int = p(x)', 'e(3)')
r('a mutual recursion at the same types', 487, ok, 'p(n::Int)::Int = (n <= 0 && return 1; q(n - 1); 1)\nq(n::Int)::Int = (n <= 0 && return 1; p(n - 1); 1)\ne(x::Int)::Int = p(x)', 'e(3)')
r('another checked package\'s keyword function', 452, ok, 'e(x::Int)::Int = dk(x; k = 2) + dk(x)', dep='D')
r('a keyword of a union type, asked first', 483, ok, O + 'e(x::Int; k::Union{Nothing,String} = nothing)::Int = k === nothing ? 0 : o(k)', 'e(1; k = "a")')
r('a keyword\'s default that reads another keyword, both typed', 483, ok, O + 'e(x::Int; a::String = "s", b::Int = o(a))::Int = b', 'e(1; a = "t")')
r('an `__init__` and a `@ccallable` method that are right', 'none before', ok, OWN.split('\n')[1] + '\n__init__() = (good(1); nothing)\nBase.@ccallable ccg_{i}(x::Int)::Int = good(x)\ne(x::Int)::Int = x', 'ccg_{i}(1)')
r('a call whose every returning run gives one constant, at constants where every run raises', 'none before', no, 'e(x::Int)::Bool = any(nothing, "12")')
if __name__ == '__main__':
    import json, os
    devs = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'rowdevs.json'))) if os.path.exists(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'rowdevs.json')) else {}
    for n, (way, fi, expect, body, call, dep, dev, name) in enumerate(R, 1):
        i = f'M{n}'
        sub = lambda s: s.replace('{i}', i)
        pre = sub({'': '', 'D': DEP, 'P': PLAIN}[dep]).replace('{H}', UNREAD if 'D.h' in body else '').replace('{KW}', 'dk(x::Int; k::Int = 1)::Int = x + k\n' if 'dk(' in body else '').replace('export d, dk,', 'export d, dk,' if 'dk(' in body else 'export d,')
        use = 'using TraitWorld' + (f', ..N10_{i}{dep}' if dep else '')
        f = f'ne10, {fi}' if isinstance(fi, int) else 'ne10'
        d = f', deviation = "{devs[i]}"' if i in devs else ''
        w = way.replace('"', "'")
        s = (f'# {i} ({f}): {way}\n(id = "{i}", way = "{w}", finding = "{f}", expect = :{expect}{d},\n package = raw"""\n{pre}module N10_{i}\n{use}\n'
             f'@enforce_fully_typed @trait_module\nexport e\n{sub(body)}\nend\n""",\n check = (:holds, raw"""try N10_{i}.{sub(call)}; true catch; false end"""))\n')
        open(f'{sys.argv[1]}/m{n:02d}_{"refuse" if expect == no else "pass"}.jl', 'w').write(s)
        if len(sys.argv) > 2: print(f'| {i} | {way} | {expect}' + (f"; {devs[i]}'s expected failure (the present check)" if i in devs else '') + f' | ' + (f'finding {fi}' if isinstance(fi, int) else 'stage ne10') + ' (`../ne10`) |')

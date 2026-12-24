#!/usr/bin/env python3
# chk2: writes the corpus rows CD1 to CD… (../must-refuse/rows/cd*.jl): mkrows.py <directory> [readme]. rowdevs.json: the rows the present check (the engine off)
# misses, from a run of the corpus. Each refuse row has a witness, a call that raises.
import sys, os, json
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'chk1'))
from mkrows import long
no, ok = 'refuse', 'pass'; R = []
def r(way, expect, body, call, dep='', export='g', after=None): R.append((way, expect, body, call, dep, export, after))
IM = lambda T: f'@implement Tr {T} begin\n    op(x, n) = n\nend\n'
TR = '@trait Tr begin\n    op(x::Tr, n::Int)::Int\nend\n' + IM('Int64') + IM('String')
FN = 'f2(x::Tr, n::Int)::Int = n\nf3(x::Tr, n::Int)::Int = n\nf3(x::Tr, n::String)::Int = 2\n'
TD = 'using TraitWorld\n@enforce_fully_typed @trait_module\nexport Tr, op, f2, f3\n' + TR + FN
CO = ('using TraitWorld\n@enforce_fully_typed @trait_module\nexport ap, roll\nfunction ap(f::Callable{Tuple{T}, T}, x::T)::T where {T}\n    return f(x)\nend\n'
      'function roll(f::Callable{Tuple{Vector{T}}, R}, v::Vector{T}) where {T, R}\n    return f(v)\nend\n')
ME = 'first1(v::Vector{T})::T where {T <: FloatLike} = v[1]\n'
DEPS = {'T': TD, 'C': CO}
X = 'Tr, op, g'
# --- 674: every part of a call's type is settled, by the contract or by a method that covers it
r("an operation of the module's own trait at a box, its other argument of two types, one not declared", no, TR + 'g(x::Dynamic{Tr}, r::Union{Int, String})::Int = op(x, r)', 'g(Dynamic{N_{i}.Tr}(1), "a")', export=X)
r("the same at an open type, the argument `Any`", no, TR + 'g(x::T, r::Any)::Int where {T <: Tr} = op(x, r)', 'g(1, "a")', export=X)
r("the same, the argument an element that may be `nothing`", no, TR + 'g(x::Dynamic{Tr}, r::Vector{Union{Int, Nothing}})::Int = op(x, r[1])', 'g(Dynamic{N_{i}.Tr}(1), Union{Int, Nothing}[nothing])', export=X)
r("another package's declared function at a type of its trait, the argument of two types", no, 'g(x::Int, r::Union{Int, Nothing})::Int = f2(x, r)', 'g(1, nothing)', 'T')
r("another package's operation at a box, the argument of two types", no, 'g(x::Dynamic{Tr}, r::Union{Int, String})::Int = op(x, r)', 'g(Dynamic{N_{i}T.Tr}(1), "a")', 'T')
r("the receiver itself of two types, one no member", no, TR + 'g(x::Union{T, Nothing})::Int where {T <: Tr} = op(x, 1)', 'g(nothing)', export=X)
r("a keyword of two types handed on to one that takes one", no, 'k(x::T; n::Int = 1) where {T} = n\ng(x::T, r::Union{Int, String})::Int where {T} = k(x; n = r)', 'g(1, "a")')
r("an operation at a box, the argument narrowed by `isa`", ok, TR + 'g(x::Dynamic{Tr}, r::Union{Int, String})::Int = r isa Int ? op(x, r) : 0', 'g(Dynamic{N_{i}.Tr}(1), "a") == 0 || error()', export=X)
r("an operation at an open type, the argument narrowed by `=== nothing`", ok, TR + 'g(x::T, r::Union{Int, Nothing})::Int where {T <: Tr} = r === nothing ? 0 : op(x, r)', 'g(1, nothing) == 0 || error()', export=X)
r("another package's function with a method for each part of the argument", ok, 'g(x::Dynamic{Tr}, r::Union{Int, String})::Int = f3(x, r)', 'g(Dynamic{N_{i}T.Tr}(1), "a") == 2 || error()', 'T')
# --- 700: code given to another package's function, at the signature every method of it states
r("the module's own function given to another package's undeclared function, under an assumption", ok, ME + 'g(v::Vector{T})::T where {T <: FloatLike} = @assume roll(first1, v)::T', 'g([1.0]) == 1.0 || error()', 'C')
r("the same at concrete types, nothing assumed", ok, ME + 'g(v::Vector{Float64})::Float64 = roll(first1, v)', 'g([1.0]) == 1.0 || error()', 'C')
r("a function given to another package's `Callable` has no method at the stated argument", no, 'tw(x::Int)::Int = x\ng(x::Float64) = ap(tw, x)', 'g(1.0)', 'C')
r("the same under an assumption: it says nothing of the code given", no, 'first1(v::Vector{Int})::Int = v[1]\ng(v::Vector{T})::T where {T <: FloatLike} = @assume roll(first1, v)::T', 'g([1.0])', 'C')
# --- 662: a function known by an intersection that holds a `Callable`
r("a function known by `All{Function, Callable}` is called", ok, 'g(f::All{Function, Callable{Tuple{}, Float64}})::Float64 = f()', 'g(() -> 1.0) == 1.0 || error()')
r("the same, called at an argument it does not take", no, 'g(f::All{Function, Callable{Tuple{Int}, Float64}})::Float64 = f("a")', 'g(x -> 1.0 * x)')
# --- 663, 664: no verdict asks which members a trait has; 701: a field no type under the bound has
r("a type test at a variable's own type", ok, 'g(x::T, y::FloatLike)::Int where {T <: FloatLike} = y isa T ? 1 : 2', 'g(1.0, 1.0) == 1 || error()')
r("a field that no type under the bound has", no, 'g(v::Vector{T})::Int where {T} = (v.a; 1)', 'g([1])')
# --- 680: the owner's method at its type itself
NU = 'struct Nu; x::Float64; end\nexport Nu\n'
r("the owner's `zero` at its type", ok, NU + 'Base.zero(::Type{Nu}) = Nu(0.0)\ng(x::Int)::Nu = zero(Nu)', 'g(1) isa N_{i}.Nu || error()')
r("the type itself given to Julia's code to keep", no, NU + 'const KP = Ref{Any}(nothing)\ng(x::Int)::Nu = (KP[] = Nu; KP[](x)::Nu)', 'g(1) isa Int || error()')
# --- 702: at a box that no method takes the call at, the check typed it as a raise and read nothing after it
r("an operation of a trait whose box forwards nothing: the code after it raises", no, 'g(x::X)::Float64 where {X <: ConvertsTo{Float64}} = convert(Float64, x) * "a"', 'g(Int32(1))')
r("the same, an operation the trait does not state", no, 'g(x::X)::Int where {X <: ConvertsTo{Float64}} = convert(Int, x)', 'g(1.5)')
r("the same, right", ok, 'g(x::X)::Float64 where {X <: ConvertsTo{Float64}} = convert(Float64, x) * 2', 'g(Int32(1)) == 2.0 || error()')
r("an operation of one type at a value of one trait and a box of another", no, 'g(x::Bounded, a::Dynamic{All{IntegerLike, Bounded}}) = typemax(x) - a', 'g(Int8(1), Dynamic{All{IntegerLike, Bounded}}(2))')
if __name__ == '__main__':
    d = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'rowdevs.json'); devs = json.load(open(d)) if os.path.exists(d) else {}
    for n, (way, expect, body, call, dep, export, after) in enumerate(R, 1):
        i = f'CD{n}'; sub = lambda s: s.replace('{i}', i)
        pre = f'module N_{i}{dep}\n{DEPS[dep]}end\n' if dep else ''
        w = way.replace('"', "'"); dv = f', deviation = "{devs[i]}"' if i in devs else ''
        s = (f'# {i} (chk2): {way}\n(id = "{i}", way = "{w}", finding = "chk2", expect = :{expect}{dv},\n package = raw"""\n{pre}module N_{i}\nusing TraitWorld{", .." + "N_" + i + dep if dep else ""}\n'
             f'@enforce_fully_typed @trait_module\nexport {export}\n{sub(long(body)).rstrip()}\nend\n""",\n check = (:holds, raw"""try N_{i}.{sub(call)}; true catch; false end"""))\n')
        open(f'{sys.argv[1]}/cd{n:02d}_{"refuse" if expect == no else "pass"}.jl', 'w').write(s)
        if len(sys.argv) > 2: print(f'| {i} | {way} | {expect}' + (f"; {devs[i]}'s expected failure (the present check)" if i in devs else '') + ' | stage chk2 (`../chk2`) |')

#!/usr/bin/env python3
# chk3: writes the corpus rows CE1 to CE… (../must-refuse/rows/ce*.jl): mkrows.py <directory> [readme]. rowdevs.json: the rows the present check (the engine off)
# misses, from a run of the corpus. Each refuse row has a witness, a call that raises. Module L's name stands for the package that is refused.
import sys, os, json
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'chk1'))
from mkrows import long
no, ok = 'refuse', 'pass'; R = []
def r(way, expect, body, call, dep='', export='g'): R.append((way, expect, body, call, dep, export))
MY = 'struct My; raw::Float64; end\nexport My\n'
RING = ('using TraitWorld\n@enforce_fully_typed @trait_module\nexport Ring, Shp, Box, area, scaled, twice, unit, loop, total, srt, P1\nstruct Ring{T}; items::Vector{T}; end\n'
    'function Base.iterate(b::Ring{T}, i::Int) where {T}\n    return i > length(b.items) ? nothing : (b.items[i], i + 1)\nend\nfunction Base.iterate(b::Ring{T}) where {T}\n    return iterate(b, 1)\nend\n'
    'function Base.eltype(::Type{Ring{T}}) where {T}\n    return T\nend\nfunction Base.length(b::Ring{T}) where {T}\n    return length(b.items)\nend\n@implement Reiterable{T} Ring{T} where {T}\n@implement HasTLength{Int} Ring{T} where {T}\n'
    'function loop(b::Ring{T})::Int where {T}\n    n = 0\n    for x in b\n        n += 1\n    end\n    return n\nend\n'
    '@trait Shp begin\n    area(x::Shp)::Float64\n    scaled(x::Shp, by::Float64)::Float64\n    twice(x::Shp)::Float64 = 2.0 * area(x)\n    unit(::Type{Self})::Float64\nend\nstruct Box{T}; x::T; end\n'
    'function area(b::Box{T})::Float64 where {T}\n    return 1.0\nend\nfunction scaled(b::Box{T}, by::Float64)::Float64 where {T}\n    return by\nend\nfunction unit(::Type{Box{T}})::Float64 where {T}\n    return 1.0\nend\n@implement Shp Box{T} where {T}\n'
    'function total(b::Box{T})::Float64 where {T}\n    return area(b) + twice(b) + scaled(b, 2.0)\nend\n'
    'function srt(v::Vector{T})::Vector{T} where {T}\n    return sort(v)\nend\nstruct P1; a::Int; end\n')
DEPS = {'W': RING}; X = 'My, g'
# --- 711: a method of an operation at a type that Julia's or another package's family makes a member
r("`iterate` at `Vector{My}`, a member by Julia's family, returns no pair", no, MY + 'Base.iterate(v::Vector{My})::String = "a"\ng(v::Vector{T})::Int where {T} = (n = 0; for x in v; n += 1; end; n)', 'g([N_{i}.My(1.0)])', export=X)
r("the same, no pair at some values only", no, MY + 'Base.iterate(v::Vector{My})::Union{Nothing, String} = length(v) == 1 ? "a" : nothing\ng(v::Vector{T})::Int where {T} = (n = 0; for x in v; n += 1; end; n)', 'g([N_{i}.My(1.0)])', export=X)
r("the same, a pair whose element is another", no, MY + 'Base.iterate(v::Vector{My})::Union{Nothing, Tuple{String, Int}} = ("a", 2)\ng(v::Vector{T})::T where {T} = (n = v[1]; for x in v; n = x; end; n)', 'g([N_{i}.My(1.0)])', export=X)
r("the same, right", ok, MY + 'Base.iterate(v::Vector{My})::Union{Nothing, Tuple{My, Int}} = (v[1], 2)\ng(v::Vector{T})::T where {T} = (n = v[1]; for x in v; n = x; end; n)', 'g([N_{i}.My(1.0)]) isa N_{i}.My || error()', export=X)
r("`length` at `Vector{My}` with another result", no, MY + 'Base.length(v::Vector{My})::String = "a"\ng(v::Vector{T})::Int where {T} = length(v)', 'g([N_{i}.My(1.0)])', export=X)
r("the method written for an abstract type of the package's elements", no, 'abstract type Ab end\nstruct My <: Ab; raw::Float64; end\nexport My\nBase.length(v::Vector{<:Ab})::String = "a"\ng(v::Vector{T})::Int where {T} = length(v)', 'g([N_{i}.My(1.0)])', export=X)
r("`iterate` at another package's `Ring{My}`, a member by that package's family", no, MY + 'Base.iterate(b::Ring{My})::String = "a"\ng(x::Int)::Int = loop(Ring{My}([My(1.0)]))', 'N_{i}W.loop(N_{i}W.Ring{N_{i}.My}([N_{i}.My(1.0)]))', 'W', export=X)
r("the same, a state that no method takes", no, MY + 'Base.iterate(b::Ring{My})::Union{Nothing, Tuple{My, String}} = (b.items[1], "a")\ng(x::Int)::Int = 1', 'N_{i}W.loop(N_{i}W.Ring{N_{i}.My}([N_{i}.My(1.0)]))', 'W', export=X)
r("the same, a state of its own that the family's callers do not know", no, MY + 'Base.iterate(b::Ring{My})::Union{Nothing, Tuple{My, String}} = (b.items[1], "a")\nBase.iterate(b::Ring{My}, s::String)::Union{Nothing, Tuple{My, String}} = nothing\ng(x::Int)::Int = 1', '(iterate(N_{i}W.Ring{N_{i}.My}([N_{i}.My(1.0)]))::Tuple)[2] + 1', 'W', export=X)
r("the same, right, both methods", ok, MY + 'Base.iterate(b::Ring{My})::Union{Nothing, Tuple{My, Int}} = (b.items[1], 2)\nBase.iterate(b::Ring{My}, i::Int)::Union{Nothing, Tuple{My, Int}} = nothing\ng(b::Ring{My})::Int = loop(b)', 'g(N_{i}W.Ring{N_{i}.My}([N_{i}.My(1.0)])) == 1 || error()', 'W', export=X)
r("another package's own operation at `Box{My}` with another result", no, MY + 'N_{i}W.area(b::Box{My})::String = "a"\ng(x::Int)::Int = 1', 'N_{i}W.total(N_{i}W.Box{N_{i}.My}(N_{i}.My(1.0)))', 'W', export=X)
r("a method that serves the contract's call no better than the family's: the call is ambiguous", no, MY + 'N_{i}W.scaled(b::Box{My}, by::Real)::Float64 = 1.0\ng(x::Int)::Int = 1', 'N_{i}W.total(N_{i}W.Box{N_{i}.My}(N_{i}.My(1.0)))', 'W', export=X)
r("the contract's default replaced with another result", no, MY + 'N_{i}W.twice(b::Box{My})::String = "a"\ng(x::Int)::Int = 1', 'N_{i}W.total(N_{i}W.Box{N_{i}.My}(N_{i}.My(1.0)))', 'W', export=X)
r("the operation at the type with another result", no, MY + 'N_{i}W.unit(::Type{Box{My}})::String = "a"\ng(x::Int)::Int = 1', '1.0 + N_{i}W.unit(N_{i}W.Box{N_{i}.My})', 'W', export=X)
r("the function that a parameter's equation reads gives another type", no, MY + 'Base.eltype(::Type{Ring{My}}) = String\ng(x::Int)::Int = 1', 'convert(eltype(N_{i}W.Ring{N_{i}.My}), N_{i}.My(1.0))', 'W', export=X)
r("the four, right", ok, MY + 'N_{i}W.area(b::Box{My})::Float64 = 3.0\nN_{i}W.twice(b::Box{My})::Float64 = 4.0\nN_{i}W.unit(::Type{Box{My}})::Float64 = 2.0\nBase.eltype(::Type{Ring{My}}) = My\ng(b::Box{My})::Float64 = total(b)', 'g(N_{i}W.Box{N_{i}.My}(N_{i}.My(1.0))) == 9.0 || error()', 'W', export=X)
# --- the consumer's check settles what a package's check named, at types that are not its own
r("a package's function that sorts, at that package's type, which has no order", no, 'g(x::Int)::Int = length(srt([P1(x), P1(2)]))', 'g(1)', 'W')
r("the same at a type of Julia's that has no order", no, 'g(x::Int)::Int = length(srt([nothing, nothing]))', 'g(1)', 'W')
r("the same in the module's `map`", no, 'g(x::Int)::Int = length(map(srt, [[P1(x), P1(2)]]))', 'g(1)', 'W')
r("the same at numbers and strings", ok, 'g(x::Int)::Int = length(srt([x, 2])) + length(srt(["a", "b"]))', 'g(1) == 4 || error()', 'W')
if __name__ == '__main__':
    d = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'rowdevs.json'); devs = json.load(open(d)) if os.path.exists(d) else {}
    for n, (way, expect, body, call, dep, export) in enumerate(R, 1):
        i = f'CE{n}'; sub = lambda s: s.replace('{i}', i)
        pre = f'module N_{i}{dep}\n{DEPS[dep]}end\n' if dep else ''
        w = way.replace('"', "'"); dv = f', deviation = "{devs[i]}"' if i in devs else ''
        body = body.replace('N_{i}W.', '$W.')
        s = (f'# {i} (chk3): {way}\n(id = "{i}", way = "{w}", finding = "chk3", expect = :{expect}{dv},\n package = raw"""\n{pre}module N_{i}\nusing TraitWorld{", .." + "N_" + i + dep if dep else ""}\n'
             f'@enforce_fully_typed @trait_module\nexport {export}\n{sub(long(body)).rstrip()}\nend\n""",\n check = (:holds, raw"""try {sub(call if call.startswith(("N_", "(", "1.0", "convert")) else "N_{i}." + call)}; true catch; false end"""))\n').replace('$W.', f'N_{i}W.')
        open(f'{sys.argv[1]}/ce{n:02d}_{"refuse" if expect == no else "pass"}.jl', 'w').write(s)
        if len(sys.argv) > 2: print(f'| {i} | {way} | {expect}' + (f"; {devs[i]}'s expected failure (the present check)" if i in devs else '') + ' | stage chk3 (`../chk3`) |')

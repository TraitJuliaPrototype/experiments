# nested-hof.jl: finding 739 over Base's functions that take a function: the outer call's function calls the same one, with a
# closure that captures a value where the outer one captures none (the inner one's type is then "more complex", and Julia's recursion limit widens the call).
# nested-hof.jl relation: the same with a recursion relation: a call is a recursion only where the function handed over is one of
# the same definition (one typename); a chain of calls without end repeats a definition, so it is still limited
const CASES = [
  :map          => :((v, w) -> map(x -> x - w[1], v)),
  :sum          => :((v, w) -> sum(x -> x - w[1], v)),
  :mapreduce    => :((v, w) -> mapreduce(x -> x - w[1], +, v)),
  :foldl        => :((v, w) -> foldl((a, x) -> a + x * w[1], v; init = 0.0)),
  :any          => :((v, w) -> any(x -> x > w[1], v)),
  :all          => :((v, w) -> all(x -> x > w[1], v)),
  :count        => :((v, w) -> count(x -> x > w[1], v)),
  :filter       => :((v, w) -> filter(x -> x > w[1], v)),
  :findfirst    => :((v, w) -> findfirst(x -> x > w[1], v)),
  :findall      => :((v, w) -> findall(x -> x > w[1], v)),
  :maximum      => :((v, w) -> maximum(x -> x - w[1], v)),
  :argmax       => :((v, w) -> argmax(x -> x - w[1], v)),
  :sort         => :((v, w) -> sort(v; by = x -> x - w[1])),
  :sortperm     => :((v, w) -> sortperm(v; by = x -> x - w[1])),
  :broadcast    => :((v, w) -> broadcast(x -> x - w[1], v)),
  :foreach      => :((v, w) -> (foreach(x -> x - w[1], v); 1.0)),
  :comprehension => :((v, w) -> [x - w[1] for x in v]),
  :generator    => :((v, w) -> sum(x - w[1] for x in v)),
  :ntuple       => :((v, w) -> ntuple(i -> v[i] - w[1], 3)),
  :mapfoldl     => :((v, w) -> mapfoldl(x -> x - w[1], +, v)),
  :accumulate   => :((v, w) -> accumulate((a, x) -> a + x * w[1], v)),
  :get!         => :((v, w) -> get!(() -> w[1], Dict(1 => 1.0), 2)),
  :do_block     => :((v, w) -> open(io -> w[1], "x")),
]
const HOFS = (map, sum, mapreduce, foldl, any, all, count, filter, findfirst, findall, maximum, argmax, sort, sortperm, broadcast, foreach, mapfoldl, accumulate)
function rel(m::Method, m2, @nospecialize(sig), @nospecialize(parent))
    a = Base.unwrap_unionall(sig).parameters; b = Base.unwrap_unionall(parent).parameters
    length(a) == length(b) || return false
    fn(@nospecialize t) = (t = Base.unwrap_unionall(t); t isa DataType && t <: Function ? t.name : nothing)
    # the functions handed over, by definition: ok where one differs and none is unknown
    for i in 2:length(a)
        x, y = fn(a[i]), fn(b[i])
        x === nothing || y === nothing || x === y || return true
    end
    return false
end
if "relation" in ARGS
    for f in (map, Base.collect_similar)
        for m in methods(f); m.recursion_relation = rel; end
    end
end
V = Vector{Float64}; VV = Vector{V}
for (name, ex) in CASES
    inner, outer = gensym(:inner), gensym(:outer)
    @eval $inner(v, w) = $(ex)(v, w)
    o = name in (:comprehension,) ? :([_use($inner(v, v)) for v in vs]) : name === :generator ? :(sum(_use($inner(v, v)) for v in vs)) :
        name === :foldl || name === :accumulate ? :($(name)((a, v) -> a + _use($inner(v, v)), vs; init = 0.0)) :
        name === :mapreduce || name === :mapfoldl ? :($(name)(v -> _use($inner(v, v)), +, vs)) :
        name in (:any, :all, :count, :filter, :findfirst, :findall) ? :($(name)(v -> _use($inner(v, v)) > 0, vs)) :
        name === :sort || name === :sortperm ? :($(name)(vs; by = v -> _use($inner(v, v)))) :
        name === :ntuple ? :(ntuple(i -> _use($inner(vs[i], vs[i])), 2)) : name === :get! ? :(get!(() -> _use($inner(vs[1], vs[1])), Dict(1 => 1.0), 2)) :
        name === :do_block ? :(open(io -> _use($inner(vs[1], vs[1])), "x")) : :($(name)(v -> _use($inner(v, v)), vs))
    @eval _use(x::Number) = float(x); @eval _use(x::Bool) = x ? 1.0 : 0.0; @eval _use(x::Nothing) = 0.0
    @eval _use(x::Vector) = float(length(x) == 0 ? 0 : first(x)); @eval _use(x::Tuple) = first(x)
    @eval $outer(vs) = $o
    f = getglobal(@__MODULE__, outer); g = getglobal(@__MODULE__, inner)
    b = only(Base.return_types(f, (VV,))); a = only(Base.return_types(g, (V, V)))   # the outer first: a cached inner call is not limited
    wide = !(isconcretetype(b) || b isa Union && all(isconcretetype, Base.uniontypes(b)))
    println(rpad(name, 15), wide ? "WIDE  " : "      ", "alone ", rpad(a, 32), " nested ", b)
end

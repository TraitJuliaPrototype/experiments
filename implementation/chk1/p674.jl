using TraitWorld
const cb = TraitWorld.Bounds.check_bounds
long(l) = (m = match(r"^((?:@inline )?[\w.!]+\(.*?\)::.*? where \{.*?\}+) = (.*)$", l); m === nothing ? l : "function $(m[1])\nreturn $(m[2])\nend")
longs(s) = join(long.(split(s, '\n')), "\n")
TR = """
using TraitWorld
@trait Tr begin
    op(x::Tr, n::Int)::Int
    pq(x::Tr, y::Self)::Int
    kk(x::Tr, r::Vector{Int})::Int
end
@implement Tr Int64 begin op(x, n) = n; pq(x, y) = 1; kk(x, r) = 1 end
@implement Tr String begin op(x, n) = n; pq(x, y) = 1; kk(x, r) = 1 end
f(n::Int)::Int = n
f2(x::T, n::Int)::Int where {T <: Tr} = n
"""
cases = [
 "openT-union"      => ("g(x::T, r::Union{Int, String})::Int where {T <: Tr} = op(x, r)", m -> m.g(1, "a")),
 "openT-string"     => ("g(x::T, r::String)::Int where {T <: Tr} = op(x, r)", m -> m.g(1, "a")),
 "openT-abstract"   => ("g(x::T, r::Integer)::Int where {T <: Tr} = op(x, r)", m -> m.g(1, 0x01)),
 "openT-nothing"    => ("g(x::T, r::Union{Int, Nothing})::Int where {T <: Tr} = op(x, r)", m -> m.g(1, nothing)),
 "concrete-union"   => ("g(x::Int, r::Union{Int, String})::Int = op(x, r)", m -> m.g(1, "a")),
 "box-union"        => ("g(x::Dynamic{Tr}, r::Union{Int, String})::Int = op(x, r)", m -> m.g(Dynamic{m.Tr}(1), "a")),
 "vec-union"        => ("g(x::T, r::Union{Vector{Int}, Vector{String}})::Int where {T <: Tr} = kk(x, r)", m -> m.g(1, ["a"])),
 "two-vars"         => ("g(x::T, y::S)::Int where {T <: Tr, S <: Tr} = pq(x, y)", m -> m.g(1, "a")),
 "self-or-nothing"  => ("g(x::T, y::Union{T, Nothing})::Int where {T <: Tr} = pq(x, y)", m -> m.g(1, nothing)),
 "own-fn-union"     => ("g(r::Union{Int, String})::Int = f(r)", m -> m.g("a")),
 "own-fn2-union"    => ("g(x::T, r::Union{Int, String})::Int where {T <: Tr} = f2(x, r)", m -> m.g(1, "a")),
 "base-additive"    => ("g(x::T, r::Union{T, Nothing})::T where {T <: FloatLike} = x + r", m -> m.g(1.0, nothing)),
 "base-field"       => ("struct P{T <: FloatLike}; a::Union{T, Nothing}; end\ng(p::P{T}, x::T)::T where {T <: FloatLike} = x * p.a", m -> m.g(m.P{Float64}(nothing), 1.0)),
 "base-index"       => ("g(v::V, i::Union{Int, Nothing})::Any where {V <: Indexable} = v[i]", m -> m.g([1], nothing)),
 "right-checked"    => ("g(x::T, r::Union{T, Nothing})::T where {T <: FloatLike} = r === nothing ? x : x + r", m -> m.g(1.0, 2.0)),
]
for (i, (n, (src, run))) in enumerate(cases)
    M = Module(Symbol(:X, i)); Core.eval(Main, :(const $(Symbol(:X, i)) = $M))
    try
        Base.include_string(M, longs(TR * src))
        r = Base.invokelatest(cb, M; ms = collect(methods(Base.invokelatest(getglobal, M, :g))))
        v = only(r.verdicts)
        rr = try Base.invokelatest(run, M); "runs" catch e; string("raises ", typeof(e)) end
        bad = v.verdict === :pass && startswith(rr, "raises") ? "  <-- WRONG" : ""
        println(rpad(n, 18), rpad(string(v.verdict), 10), rpad(rr, 34), length(v.residuals), " residuals", bad)
    catch e
        println(rpad(n, 18), "ERROR ", first(sprint(showerror, e), 200))
    end
end

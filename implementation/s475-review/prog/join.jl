# a trait joins and leaves a trait: every place a set can stand; callers made before, and while (finding 554)
using TraitWorld, Test
@trait Q; @trait R; @trait X; struct EM end; struct GW end; struct BV end; @implement X BV; @implement R BV
sg(m) = replace(string(m.sig), r"typeof\([^)]*\)" => "f", "Main." => "")
p(n, x...) = (println(rpad(n, 32), join(x, "  ")); flush(stdout)); w(f, a...) = try Base.invokelatest(f, a...) catch e; e isa MethodError ? (occursin("ambiguous", sprint(showerror, e)) ? :A : :M) : e end
struct PH{T} end
j1(::PH{T}) where {T>:Q} = :q; j1(::PH{T}) where {T>:R} = :r
j2(::Vector{<:Q}) = :q; j2(::Vector{<:R}) = :r; j3(::Type{<:Q}) = :q; j3(::Type{<:R}) = :r
j4(::Tuple{Q}) = :q; j4(::Tuple{R}) = :r; j5(xs::Q...) = :q; j5(xs::R...) = :r; j6(::Union{Q,Int}, ::R) = :q; j6(::R, ::Union{Q,Int}) = :r
j7(::Vector{T}, ::T) where {T<:Q} = :q; j7(::Vector{T}, ::T) where {T<:R} = :r
@implement Q BV
cases = [(j1, (PH{Any}(),)), (j1, (PH{Union{Q,R}}(),)), (j2, (BV[],)), (j3, (BV,)), (j4, ((BV(),),)), (j5, (BV(), BV())), (j6, (BV(), BV())), (j7, ([BV()], BV()))]
mkc(f, a, i) = (s = Symbol(:c, i); r = Symbol(:r, i); Core.eval(Main, :($s($(ntuple(j -> Symbol(:x, j), length(a))...)) = $f($(ntuple(j -> Symbol(:x, j), length(a))...)))); Core.eval(Main, :($r(v::Vector{Any}) = $f(v...))); (Base.invokelatest(getglobal, Main, s), Base.invokelatest(getglobal, Main, r)))
cs = [Base.invokelatest(mkc, f, a, i) for (i, (f, a)) in enumerate(cases)]
all3(i) = (f, a) = cases[i]; 
show3(n) = p(n, [(w(f, a...), w(c, a...), w(r, Any[a...])) for ((f, a), (c, r)) in zip(cases, cs)]...)
show3("before R joins Q"); @implement Q R; show3("R in Q")
new(f, a) = (g = gensym(); Core.eval(Main, :($g(v) = $f(v...))); w(Base.invokelatest(getglobal, Main, g), a)); p("fresh", [Base.invokelatest(new, f, a) for (f, a) in cases]...)
cs2 = [Base.invokelatest(mkc, f, a, "w$i") for (i, (f, a)) in enumerate(cases)]; show4(n) = p(n, [(w(f, a...), w(c, a...), w(r, Any[a...])) for ((f, a), (c, r)) in zip(cases, cs2)]...)
show4("callers made while R in Q"); delete_membership(Q, R); show4("those, R leaves Q"); show3("R leaves Q"); p("fresh", [Base.invokelatest(new, f, a) for (f, a) in cases]...)

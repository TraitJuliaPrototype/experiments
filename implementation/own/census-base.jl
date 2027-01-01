# own: the rows Base declares, against upstream's packages. Two steps:
#   julia (the stage's) census-base.jl dump <file>       each declared signature of Base's functions at Julia's containers, as text
#   julia (v1.13.2) --project=<env> census-base.jl <file> Pkg1,Pkg2,...   the packages' methods within each, and what they return there
if ARGS[1] == "dump"
    open(ARGS[2], "w") do io
        seen = Base.IdSet{Any}()
        for n in names(Base; all = true, imported = true)
            isdefined(Base, n) || continue
            f = getglobal(Base, n); (f isa Function || f isa Type) && !(f in seen) || continue; push!(seen, f)
            es = try ccall(:jl_declared_signatures, Any, (Any,), f) catch; nothing end
            es isa Core.SimpleVector || continue
            for e in es
                occursin("declared.jl", string(e[5])) || continue
                vs = TypeVar[]; t = e[1]; while t isa UnionAll; push!(vs, t.var); t = t.body; end
                (any(v -> occursin(r"Equatable|Comparable|Like", string(v.ub)), vs) || e[2] === Union{}) && (println("SKIP ", e[1]); continue)
                txt = string("(", repr(string(n)), ", ", repr(string(foldr((v, s) -> UnionAll(v, s), vs; init = Tuple{t, e[2]}))), ")")
                occursin("BoolLike", txt) && (txt = replace(txt, "Base.BoolLike" => "Union{Bool,Missing}", "BoolLike" => "Union{Bool,Missing}"))
                println(io, txt)
            end
        end
    end
    exit()
end
rows0 = ARGS[1]; deleteat!(ARGS, 1)
src = read("/p/projects/coen/julia-trait-bound/experiments/implementation/big/census.jl", String)
include_string(Main, src[1:prevind(src, findfirst("const HAS_SETS", src)[1])], "census.jl")
const CC = Base.Compiler
println("ROW\tmethods of packages within\treturn certainly outside\tthe row")
tot = zeros(Int, 3)
for l in eachline(rows0)
    n, s = eval(Meta.parse(l))
    P = try Core.eval(Base, Meta.parse(s)) catch e; println("UNREAD\t", l, "\t", sprint(showerror, e)); continue end
    f = Core.eval(Base, Symbol(n))
    vs = TypeVar[]; t = P; while t isa UnionAll; push!(vs, t.var); t = t.body; end
    w(x) = (for v in reverse(vs); x = UnionAll(v, x); end; x)
    sig, R = w(t.parameters[1]), w(t.parameters[2])
    k = d = 0; ex = String[]
    for m in methods(f)
        o = owner(m.module); (o === :Julia || o === :Main) && continue
        ti = typeintersect(m.sig, sig); ti === Union{} && continue
        k += 1
        r = try env = ccall(:jl_type_intersection_with_env, Any, (Any, Any), ti, m.sig); something(CC.typeinf_type(CC.NativeInterpreter(), CC.specialize_method(m, env[1], env[2])), Any) catch; Any end
        r !== Union{} && typeintersect(r, R) === Union{} && (d += 1; push!(ex, string(o, ": ", first(string(m.sig), 150), " => ", first(string(r), 60))))
    end
    tot .+= (1, k, d)
    println("ROW\t", k, "\t", d, "\t", s); foreach(e -> println("   DISJOINT\t", e), ex)
end
println("SUM rows ", tot[1], ", methods within ", tot[2], ", certainly outside ", tot[3])

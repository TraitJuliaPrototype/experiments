# plain.sh's session: Base's methods, their settings and texts before a check has read the build's files, and after (criterion 5)
using TraitWorld
const MODS = (Base, Core, Base.Enums, Base.CoreLogging)
function state()
    d = Dict{Any,Any}()
    Base.visit(Core.methodtable) do m
        d[m] = (m.nospecialize, m.dispatch_status)
    end
    n = Dict{Any,Any}()
    for M in MODS, s in names(M; all = true)
        isdefinedglobal(M, s) || continue
        f = getglobal(M, s); f isa Function || continue
        tn = typeof(f).name; n[tn] = (tn.max_args, isdefined(tn, :declared) && !isempty(tn.declared) ? tn.declared : nothing)   # (none, or an empty list: the same)
    end
    return d, n
end
struct Pt; x::Float64; y::Int; end
vals = Any[[1.0, 2.5], Any[1, "a", [1]], (; a = 1, b = Pt(1.0, 2)), Dict("a" => [1.0]), Pt(1.0, 2), Pt, Vector{Int}, [1.0 2.0], (1, "x"), "k" => 1, sin, Set([1])]
text() = join((string(sprint(show, x), sprint(show, MIME"text/plain"(), x), x, sprint(show, x; context = (:compact => true, :limit => true))) for x in vals), "\n")
const ORIGINAL = Set{Any}()
text(); d0, n0 = state(); t0 = text()
foreach(m -> (T = Base.unwrap_unionall(Base.unwrap_unionall(m.sig).parameters[1]); T isa DataType && push!(ORIGINAL, T.name)), keys(d0))
f(x) = println(x); r = fully_typed(f, (Vector{Float64},)); println("checked: ", isfullytyped(r))
t1 = text(); d1, n1 = state()
gone = [m for m in keys(d0) if !haskey(d1, m)]; changed = [(m, d0[m], d1[m]) for m in keys(d0) if haskey(d1, m) && d0[m] != d1[m]]
new = [m for m in keys(d1) if !haskey(d0, m)]
basenew = [m for m in new if occursin(r"build_io|build_errors|juliac-trim", string(m.file))]
println("methods before ", length(d0), ", gone ", length(gone), ", changed ", length(changed), ", new ", length(new), ", of them from the build's files ", length(basenew))
# of the build's files only functions of their own may be new: none is a method of a function Base had
# (`var"#…"`: the bodies of their keywords and closures, types of their own)
function own(m)
    T = Base.unwrap_unionall(Base.unwrap_unionall(m.sig).parameters[1])
    T isa DataType && !(T.name in ORIGINAL) || occursin("_Built", string(m.sig))
end
println("new methods of a function Base had: ", [string(m) for m in basenew if !own(m)])
println("settings of functions changed: ", count(((k, v),) -> haskey(n1, k) && n1[k] != v, collect(n0)))
println("the texts: ", t0 == t1 ? "the same" : "DIFFER")

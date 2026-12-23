# E-887: the order of methods at one argument, over every type of a small universe: types, sets, unions of two and three of
# them, intersections, applications. Is it transitive, does it run in circles, is it the rule of the README (§1)?
#     julia --project=<TraitWorld> brute.jl [two]       `two`: signatures of two arguments, sampled, too
# The rule is computed here from the declarations alone (`rank`, `sub`); Julia is asked for `Base.morespecific`.
using TraitWorld, Random
@trait PP; @trait QQ; @trait RR; @implement PP RR
abstract type AV end; abstract type AW <: AV end
struct A1 end; struct A2 end; struct A3 end; struct A4 end; struct V1 <: AW end; struct V2 <: AV end
@implement PP A1; @implement QQ A2; @implement PP A3; @implement QQ A3; @implement RR A4; @implement PP V1
const SETS = (:PP, :QQ, :RR)
const SUPER = Dict(:A1 => [], :A2 => [], :A3 => [], :A4 => [], :V1 => [:AW, :AV], :V2 => [:AV], :AW => [:AV], :AV => [], :PP => [], :QQ => [], :RR => [:PP], :Any => [])
# --- the rule
isset(a) = a isa Symbol && a in SETS
sub1(a, b) = a === b || b === :Any || b in SUPER[a]                                     # two names, declared supertypes and supertraits
le1(a, b) = sub1(a, b) || (isset(b) && !isset(a) && a !== :Any)                         # as specific as: rules 1 and 2
arms(t) = t isa Symbol ? [t] : t[1] === :U ? reduce(vcat, arms.(t[2:end])) : [t]
hasset(t) = any(a -> isset(a) || !(a isa Symbol), arms(t))
part(a, b) = b isa Symbol ? (a isa Symbol ? le1(a, b) : any(c -> le1(c, b), a[2:end])) : all(c -> part(a, c), b[2:end])
le(a, b) = all(x -> any(y -> part(x, y), arms(b)), arms(a))               # rules 3 and 4
spart(a, b) = b isa Symbol ? (a isa Symbol ? sub1(a, b) : any(c -> sub1(c, b), a[2:end])) : all(c -> spart(a, c), b[2:end])
sub(a, b) = all(x -> any(y -> spart(x, y), arms(b)), arms(a))
before(a, b) = le(a, b) && (!le(b, a) || (sub(a, b) && !sub(b, a)))       # rule 5
# --- the universe
const NAMES = [:A1, :A2, :A3, :V1, :V2, :AW, :AV, :PP, :QQ, :RR]
alls = Any[(:A, :PP, :QQ), (:A, :QQ, :RR), (:A, :AV, :PP), (:A, :AV, :QQ)]
unions2 = Any[(:U, a, b) for (i, a) in enumerate(NAMES) for b in NAMES[i+1:end]]
unions3 = Any[(:U, a, b, c) for (i, a) in enumerate(NAMES) for (j, b) in enumerate(NAMES) for c in NAMES[max(i, j)+1:end] if j > i]
unionsA = Any[(:U, a, b) for a in alls for b in (:A1, :PP, :QQ, :AV, :V2)]
src(t) = t isa Symbol ? string(t) : (t[1] === :U ? "Union" : "Core.All") * "{" * join(src.(t[2:end]), ",") * "}"
uni = Any[NAMES; :Any; alls; unions2; unions3; unionsA]
types = Any[Core.eval(Main, Meta.parse(src(t))) for t in uni]
keep = unique(i -> types[i], eachindex(types)); uni = uni[keep]; types = types[keep]; n = length(uni)
# an instance of each kind of concrete type, for "do three types meet at a value"
const CONC = Any[A1, A2, A3, A4, V1, V2]
at = [[c <: t for c in CONC] for t in types]; plain = [!hasset(t) for t in uni]
sig(ts...) = Tuple{typeof(sin), ts...}
ms(a, b) = Base.morespecific(a, b)
M = [ms(sig(types[i]), sig(types[j])) for i in 1:n, j in 1:n]
println("# E-887 brute: $n types at one argument ($(count(plain)) name no set)")
function triples(M, meet, isplain)
    v = Dict{String,Int}(); ex = Dict{String,Vector{Any}}(); add(k, x) = (v[k] = get(v, k, 0) + 1; push!(get!(ex, k, Any[]), x))
    for i in 1:n, j in 1:n
        i < j && M[i, j] && M[j, i] && add("both ways", (i, j))
        M[i, j] || continue
        for k in 1:n
            (k == i || k == j || !M[j, k] || M[i, k]) && continue
            add((isplain(i, j, k) ? "plain, " : "sets, ") * (M[k, i] ? "circle" : "not transitive") * (meet(i, j, k) ? ", at a common value" : ", no common value"), (i, j, k))
        end
    end
    v, ex
end
name(x) = join([src(uni[i]) for i in x], "  >  ")
function report(what, M)
    v, ex = triples(M, (i, j, k) -> any(at[i] .& at[j] .& at[k]), (i, j, k) -> plain[i] && plain[j] && plain[k])
    println("$what: ordered pairs $(count(M)); ", isempty(v) ? "transitive, no circle" : join(["$k $(v[k])" for k in sort!(collect(keys(v)))], "; "))
    for k in sort!(collect(keys(ex))); println("    e.g. $k: ", name(argmin(x -> length(name(x)), ex[k]))); end
end
report("Julia's order", M)
R = [i != j && (plain[i] && plain[j] ? M[i, j] : before(uni[i], uni[j])) for i in 1:n, j in 1:n]
report("the rule", R)
# what is left with sets: is there in each triple a pair of closed types that plain Julia orders and `le` does not? (Julia's own
# rule for unions of closed types: one part more specific is enough)
let _ = 0, left = 0, own = 0
    for i in 1:n, j in 1:n, k in 1:n
        (i != j && j != k && i != k && R[i, j] && R[j, k] && !R[i, k]) || continue
        plain[i] && plain[j] && plain[k] && continue
        left += 1; own += any(((x, y),) -> plain[x] && plain[y] && !le(uni[x], uni[y]), ((i, j), (j, k)))
    end
    println("the rule: chains with a set that are not transitive $left; of them through a pair of closed types that only plain Julia's union rule orders $own")
end
# the review's proposal taken alone: only a union against a set changes
V = [i != j && (uni[i] isa Tuple && uni[i][1] === :U && isset(uni[j]) ? before(uni[i], uni[j]) : M[i, j]) for i in 1:n, j in 1:n]
report("a union against a set only", V)
d = [(i, j) for i in 1:n for j in 1:n if i != j && M[i, j] != R[i, j]]
dm = [(i, j) for (i, j) in d if any(at[i] .& at[j])]
println("pairs where Julia differs from the rule: $(length(d)), at a common value $(length(dm)); of them a plain pair: $(count(x -> plain[x[1]] && plain[x[2]], d))")
for (i, j) in first(sort!(dm; by = x -> length(name(x))), 8); println("    $(src(uni[i])) before $(src(uni[j])): Julia $(M[i, j]), the rule $(R[i, j])"); end
if "two" in ARGS     # signatures of two arguments: sampled triples a > b > c
    r = MersenneTwister(475); T = 0; bad = Dict{String,Int}(); exs = Dict{String,Any}(); small = findall(t -> t isa Symbol || length(t) == 3, uni)
    S = [(rand(r, small), rand(r, small)) for _ in 1:700]
    sg = [sig(types[a], types[b]) for (a, b) in S]; mm = [ms(sg[i], sg[j]) for i in eachindex(S), j in eachindex(S)]
    meet2(i, j, k) = any(at[S[i][1]] .& at[S[j][1]] .& at[S[k][1]]) && any(at[S[i][2]] .& at[S[j][2]] .& at[S[k][2]])
    for i in eachindex(S), j in eachindex(S)
        mm[i, j] || continue
        for k in eachindex(S)
            (k == i || k == j || !mm[j, k]) && continue
            global T += 1; mm[i, k] && continue
            pl = all(x -> plain[S[x][1]] && plain[S[x][2]], (i, j, k))
            own(x, y) = any(c -> plain[S[x][c]] && plain[S[y][c]] && M[S[x][c], S[y][c]] && !le(uni[S[x][c]], uni[S[y][c]]), 1:2)
            key = (pl ? "plain, " : own(i, j) || own(j, k) ? "sets, through a closed pair of plain Julia's union rule, " : "sets, ") * (mm[k, i] ? "circle" : "not transitive") * (meet2(i, j, k) ? ", at common values" : ", no common value")
            bad[key] = get(bad, key, 0) + 1; get!(exs, key, (i, j, k))
        end
    end
    println("two arguments: $T chains of $(length(S)) signatures; ", isempty(bad) ? "transitive" : join(["$k $(bad[k])" for k in sort!(collect(keys(bad)))], "; "))
    for (k, x) in exs; println("    e.g. $k: ", join(["($(src(uni[S[i][1]])), $(src(uni[S[i][2]])))" for i in x], "  >  ")); end
end

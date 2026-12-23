# E-904: which properties of an order of methods can hold together, and what each candidate rule keeps.
#     julia props.jl            plain Julia is enough: the pairs of closed types are asked of Julia, the rest is a model
# One argument. A small universe: closed types, two traits, their unions of two and two intersections.
#   Part 1: properties as demands on pairs ("a comes before b", "a does not"); a set of properties is consistent where
#           the demands, closed under the transitivity asked for, do not contradict. Minimal inconsistent sets, each
#           with its witness.
#   Part 2: five rules, each run over every set of two and three methods, every value and every world (which closed
#           type is in which trait): what a call gets, and which properties fail, with the smallest case.
# The rules: (a) the stage's; (b) (a) with a pair unordered where a broader closed type would hide a named closed part;
# (c) a union with a trait part counts as one method per part; (d) the review of m368's: only a union against a trait
# changes; (n) `next` as it is, modelled without the reading of memberships.
abstract type N end; struct I <: N end; struct F <: N end; abstract type AS end; struct S <: AS end; struct Z end
const CLOSED = Dict(:I => I, :F => F, :N => N, :S => S, :Z => Z, :Any => Any)
const SUPER = Dict(:I => [:N], :F => [:N], :N => Symbol[], :S => Symbol[], :Z => Symbol[], :X => Symbol[], :Y => Symbol[], :Any => Symbol[])
const TRAITS = (:X, :Y); const CONC = (:I, :F, :S, :Z)
istrait(a) = a in TRAITS
# a type: a name, (:U, parts...) or (:A, parts...)
const ATOMS = [:I, :F, :N, :S, :Z, :X, :Y]
sub1(a::Symbol, b::Symbol) = a === b || b === :Any || b in SUPER[a]
unions = Any[(:U, a, b) for (i, a) in enumerate(ATOMS) for b in ATOMS[i+1:end] if !sub1(a, b) && !sub1(b, a)]
const UNI = Any[ATOMS; :Any; unions; [(:A, :N, :X), (:A, :X, :Y)]]
const n = length(UNI)
src(t) = t isa Symbol ? string(t) : (t[1] === :U ? "Union" : "All") * "{" * join(src.(t[2:end]), ",") * "}"
arms(t) = t isa Symbol ? Any[t] : t[1] === :U ? Any[t[2:end]...] : Any[t]
hastrait(t) = t isa Symbol ? istrait(t) : any(hastrait, t[2:end])
mixed(t) = !(t isa Symbol) && t[1] === :U && any(hastrait, t[2:end]) && any(!hastrait, t[2:end])
closedarms(t) = Any[a for a in arms(t) if !hastrait(a)]
# declared subtyping
dpart(a, b) = b isa Symbol ? (a isa Symbol ? sub1(a, b) : any(c -> sub1(c, b), a[2:end])) : all(c -> dpart(a, c), b[2:end])
dsub(a, b) = all(x -> any(y -> dpart(x, y), arms(b)), arms(a))
# as specific as, with every closed type (not Any) under every trait: the stage's `le`
le1(a::Symbol, b::Symbol) = sub1(a, b) || (istrait(b) && !istrait(a) && a !== :Any)
lpart(a, b) = b isa Symbol ? (a isa Symbol ? le1(a, b) : any(c -> le1(c, b), a[2:end])) : all(c -> lpart(a, c), b[2:end])
le(a, b) = all(x -> any(y -> lpart(x, y), arms(b)), arms(a))
# plain Julia, asked
jl(t) = t isa Symbol ? CLOSED[t] : Union{jl.(t[2:end])...}
f0() = nothing
plain(a, b) = Base.morespecific(Tuple{typeof(f0), jl(a)}, Tuple{typeof(f0), jl(b)})

# --- the rules, as "a comes before b"
rule_a(a, b) = a != b && (!hastrait(a) && !hastrait(b) ? plain(a, b) : le(a, b) && (!le(b, a) || (dsub(a, b) && !dsub(b, a))))
# a broader closed type hides a named closed part of u: d comes before u, meets a closed part c of u, and does not come before c
hides(d, u) = mixed(u) && rule_a(d, u) && any(c -> (dsub(c, d) || dsub(d, c)) && !(d == c || rule_a(d, c)), closedarms(u))
rule_b(a, b) = rule_a(a, b) && !hides(a, b)
# `next` without the reading of memberships: Julia's steps (subtype first; a union: some part, "but not vice versa" only
# against a union), a closed type before a trait at the names
function rule_n(a, b)
    a == b && return false
    b === :Any && return true; a === :Any && return false
    dsub(b, a) && return false; dsub(a, b) && return true
    if !(a isa Symbol) && a[1] === :U
        any(x -> rule_n(x, b), a[2:end]) || return false
        return !(!(b isa Symbol) && b[1] === :U && any(y -> rule_n(y, a), b[2:end]))
    elseif !(b isa Symbol) && b[1] === :U
        return any(y -> rule_n(a, y), b[2:end]) && !rule_n(b, a)
    elseif !(a isa Symbol) || !(b isa Symbol)                       # an intersection: as the stage before it (`all_covers`)
        cov(x, y) = y isa Symbol ? (x isa Symbol ? (x == y || rule_n(x, y)) : any(c -> c == y || rule_n(c, y), x[2:end])) : all(c -> cov(x, c), y[2:end])
        return cov(a, b) && !cov(b, a)
    end
    istrait(b) && !istrait(a)
end
# the review of m368: only a union against a trait changes: before it only where every part is
function rule_d(a, b)
    (!(a isa Symbol) && a[1] === :U && b isa Symbol && istrait(b)) && return all(x -> rule_d(x, b) || x == b, a[2:end]) && !dsub(b, a)
    rule_n(a, b)
end
const RULES = ["a" => rule_a, "b" => rule_b, "d" => rule_d, "n" => rule_n]

# --- worlds and values
const SLOTS = [(c, x) for c in CONC for x in TRAITS]
world(k) = Set(SLOTS[i] for i in eachindex(SLOTS) if (k >> (i - 1)) & 1 == 1)
applies(v, t, w) = t isa Symbol ? (istrait(t) ? (v, t) in w : sub1(v, t)) : t[1] === :U ? any(c -> applies(v, c, w), t[2:end]) : all(c -> applies(v, c, w), t[2:end])
dapplies(v, t) = applies(v, t, Set{Tuple{Symbol,Symbol}}())
const FULL = world(2^length(SLOTS) - 1)
# how a type takes a value: through a closed part (a closed arm, or an intersection with a closed part the value is under:
# traits §3.6 ranks that as closed), or only through a trait
closedreach(v, t) = any(a -> a isa Symbol ? (!istrait(a) && a !== :Any && sub1(v, a)) : any(c -> !istrait(c) && sub1(v, c), a[2:end]), arms(t))
traitonly(v, t, w) = applies(v, t, w) && !closedreach(v, t) && t !== :Any
couldtraitonly(v, t) = traitonly(v, t, FULL)
meet3(a, b, c) = any(v -> applies(v, a, FULL) && applies(v, b, FULL) && applies(v, c, FULL), CONC)   # a value could be under all three

# === Part 1
println("# E-904 props: $n types at one argument: ", join(src.(UNI), " "))
idx = Dict(src(t) => i for (i, t) in enumerate(UNI))
pairs_of(p) = [(i, j) for i in 1:n for j in 1:n if i != j && p(UNI[i], UNI[j])]
closedsig(t) = !hastrait(t) && t !== :Any
const DEMAND = [   # name => (pairs that must hold, pairs that must not), each with what it says
    "CT"   => (pairs_of((a, b) -> a isa Symbol && b isa Symbol && istrait(b) && !istrait(a) && a !== :Any), Tuple{Int,Int}[]),
    "NW"   => (pairs_of((a, b) -> dsub(a, b) && !dsub(b, a)), Tuple{Int,Int}[]),
    "PL"   => (pairs_of((a, b) -> !hastrait(a) && !hastrait(b) && plain(a, b)), pairs_of((a, b) -> !hastrait(a) && !hastrait(b) && !plain(a, b))),
    "SUBw" => (Tuple{Int,Int}[], pairs_of((d, u) -> mixed(u) && d isa Symbol && closedsig(d) && any(c -> c != d && dsub(c, d), closedarms(u)))),
    "SUBs" => (pairs_of((u, d) -> mixed(u) && d isa Symbol && closedsig(d) && any(c -> c != d && dsub(c, d), closedarms(u))), Tuple{Int,Int}[]),
    "G62"  => (Tuple{Int,Int}[], pairs_of((b, a) -> closedsig(a) && any(v -> dapplies(v, a) && couldtraitonly(v, b), CONC))),
    "G62u" => (Tuple{Int,Int}[], pairs_of((b, a) -> any(v -> closedreach(v, a) && couldtraitonly(v, b), CONC))),
]
const SAYS = Dict("CT" => "a closed type (not Any) before a trait", "NW" => "the narrower as written (by the declared types) first",
    "PL" => "two closed types as plain Julia orders them", "SUBw" => "a broader closed type is not before a union that names a narrower one beside a trait (no silent change of the winner)",
    "SUBs" => "such a union is before the broader closed type, as with an abstract type in the trait's place",
    "G62" => "a method that takes a type only through a trait is not before one at a closed type the type is under (traits §6.2)",
    "G62u" => "the same, also where the type is under a closed part of a union that has a trait part too",
    "T" => "transitive where a value could be under all three", "A" => "never both ways")
# the plain templates behind SUBs: Union{I,AS} before N, in Julia
println("plain Julia: Union{I,AS} before N: ", Base.morespecific(Tuple{typeof(f0),Union{I,AS}}, Tuple{typeof(f0),N}), "; N before Union{I,AS}: ", Base.morespecific(Tuple{typeof(f0),N}, Tuple{typeof(f0),Union{I,AS}}))
function consistent(names, trans::Bool)
    yes = falses(n, n); no = falses(n, n); why = Dict{Tuple{Int,Int},Any}()
    for (nm, (ys, ns)) in DEMAND
        nm in names || continue
        for (i, j) in ys; yes[i, j] || (why[(i, j)] = nm); yes[i, j] = true; end
        for (i, j) in ns; no[i, j] = true; end
    end
    changed = trans
    while changed
        changed = false
        for i in 1:n, j in 1:n
            yes[i, j] || continue
            for k in 1:n
                (yes[j, k] && !yes[i, k] && i != k && meet3(UNI[i], UNI[j], UNI[k])) || continue
                yes[i, k] = true; why[(i, k)] = (i, j, k); changed = true
            end
        end
    end
    expl(i, j) = (w = why[(i, j)]; w isa String ? "$(src(UNI[i])) before $(src(UNI[j])) [$w]" : expl(w[1], w[2]) * ", " * expl(w[2], w[3]) * " => $(src(UNI[i])) before $(src(UNI[j])) [T]")
    best = nothing
    for i in 1:n, j in 1:n
        yes[i, j] || continue
        c = no[i, j] ? expl(i, j) * "; but not, by " * join([nm for (nm, (ys, ns)) in DEMAND if nm in names && (i, j) in ns], "/") :
            (i < j && yes[j, i]) ? expl(i, j) * "; and " * expl(j, i) * " [A]" : nothing
        c !== nothing && (best === nothing || length(c) < length(best)) && (best = c)
    end
    best
end
println("\n## Part 1. The demands")
for (nm, _) in DEMAND; println("  ", rpad(nm, 5), SAYS[nm], ": ", length(DEMAND[findfirst(x -> x[1] == nm, DEMAND)][2][1]), " pairs asked, ", length(DEMAND[findfirst(x -> x[1] == nm, DEMAND)][2][2]), " refused"); end
println("  T    ", SAYS["T"], "\n  A    ", SAYS["A"], " (always asked)")
names = first.(DEMAND); bad = Vector{Any}()
for trans in (false, true), mask in 1:(2^length(names) - 1)
    set = [names[i] for i in eachindex(names) if (mask >> (i - 1)) & 1 == 1]
    ("SUBw" in set && "SUBs" in set) && continue          # the strong form holds the weak one
    ("G62" in set && "G62u" in set) && continue
    w = consistent(set, trans)
    w === nothing || push!(bad, (trans ? [set; "T"] : set, w))
end
minimal = [b for b in bad if !any(o -> o !== b && issubset(o[1], b[1]), bad)]
println("minimal sets that cannot hold together ($(length(minimal)); every other set of the $(length(names)) demands, with or without T, can, unless it holds one of these):")
for (set, w) in sort(minimal; by = x -> (length(x[1]), join(x[1]))); println("  {", join(set, ", "), "}\n      ", w); end
for set in (["CT", "NW", "PL", "G62"], ["CT", "NW", "PL", "G62", "SUBw"], ["CT", "NW", "PL", "SUBs"], ["CT", "NW", "PL", "G62u"])
    for trans in (true, false); println("  {", join(trans ? [set; "T"] : set, ", "), "}: ", consistent(set, trans) === nothing ? "can hold together" : "cannot"); end
end

# === Part 2: what a call gets
# one order of whole signatures: the method before every other one that applies (a direct question), and the one a
# chain of comparisons reaches (the transitive closure among those that apply)
function winner(R, M, v, w; chain = false)
    ap = [m for m in M if applies(v, UNI[m], w)]
    isempty(ap) && return 0
    length(ap) == 1 && return ap[1]
    B = [R[x, y] for x in ap, y in ap]
    if chain
        for k in eachindex(ap), i in eachindex(ap), j in eachindex(ap); B[i, j] |= B[i, k] && B[k, j]; end
    end
    best = [i for i in eachindex(ap) if all(j -> j == i || (B[i, j] && !B[j, i]), eachindex(ap))]
    length(best) == 1 ? ap[best[1]] : -1                      # -1: ambiguous
end
# (c): a union with a trait part is a method at its closed parts and one at each other part; the entries are ordered by
# rule (a), which among them is plain Julia's order, a closed type before a trait, and Hoare's order of unions against
# traits; of two entries that rank the same, the one whose method is narrower as written
entries(m) = (t = UNI[m]; mixed(t) ? Any[(m, length(closedarms(t)) == 1 ? closedarms(t)[1] : (:U, closedarms(t)...)); [(m, a) for a in arms(t) if hastrait(a)]] : Any[(m, t)])
function winner_c(M, v, w)
    es = [e for m in M for e in entries(m) if applies(v, e[2], w)]
    isempty(es) && return 0
    bef(x, y) = x[2] == y[2] ? (dsub(UNI[x[1]], UNI[y[1]]) && !dsub(UNI[y[1]], UNI[x[1]])) : rule_a(x[2], y[2])
    best = [x for x in es if all(y -> y === x || y[1] == x[1] || (bef(x, y) && !bef(y, x)), es)]
    ms = unique(first.(best))
    length(ms) == 1 ? ms[1] : -1
end
println("\n## Part 2. What a call gets: every set of two and three of the $n types as methods, $(length(CONC)) values, $(2^length(SLOTS)) worlds")
ans_(x) = x == 0 ? "no method" : x == -1 ? "ambiguous" : src(UNI[x])
function check(name, win, winchain)
    viol = Dict{String,Int}(); ex = Dict{String,String}()
    note(k, s) = (viol[k] = get(viol, k, 0) + 1; (!haskey(ex, k) || length(s) < length(ex[k])) && (ex[k] = s))
    sets = [[i, j] for i in 1:n for j in i+1:n]; append!(sets, [[i, j, k] for i in 1:n for j in i+1:n for k in j+1:n])
    calls = 0
    for M in sets, v in CONC
        any(m -> hastrait(UNI[m]), M) || continue
        vslots = [i for i in eachindex(SLOTS) if SLOTS[i][1] == v]
        for k in 0:(2^length(vslots) - 1)                        # only v's own memberships matter to a call at v
            w = Set(SLOTS[vslots[i]] for i in eachindex(vslots) if (k >> (i - 1)) & 1 == 1); calls += 1
            x = win(M, v, w); ms = join(src.(UNI[M]), ", "); ws = isempty(w) ? "in no trait" : "in " * join(sort([string(s[2]) for s in w]), " and ")
            here = "methods at $ms; a call at $v, $ws: $(ans_(x))"
            # the lookup's two ways agree (finding 496)
            winchain !== nothing && (y = winchain(M, v, w); y != x && note("a chain and a direct question differ", here * ", by a chain $(ans_(y))"))
            # traits §6.2: a membership never takes a call from a method on the type's own supertypes. The methods that take
            # the value only through a trait are left out: the call must get what it got
            Mt = [m for m in M if traitonly(v, UNI[m], w)]
            if !isempty(Mt)
                x0 = win(setdiff(M, Mt), v, w)
                any(m -> closedsig(UNI[m]) && dapplies(v, UNI[m]), M) && x != x0 && note("G62: a method that takes the value only through a trait changes a call a method at a closed type takes", here * "; without it $(ans_(x0))")
                any(m -> applies(v, UNI[m], w) && closedreach(v, UNI[m]), M) && x != x0 && note("G62u: the same, where the value is under a closed part of a union with a trait part", here * "; without it $(ans_(x0))")
            end
            if length(M) == 2
                for (u, d) in ((M[1], M[2]), (M[2], M[1]))
                    # the named part: the union names a closed type under d, the call is at it: plain Julia, with an abstract type for the trait, calls the union's method
                    if mixed(UNI[u]) && UNI[d] isa Symbol && closedsig(UNI[d]) && any(c -> c != UNI[d] && dsub(c, UNI[d]) && dapplies(v, c), closedarms(UNI[u]))
                        x == d && note("SUBw: the broader closed type's method runs at a part the union names, silently", here)
                        x != u && note("SUBs: the union's method does not run at a part it names", here)
                    end
                    # the narrower as written
                    dsub(UNI[u], UNI[d]) && !dsub(UNI[d], UNI[u]) && applies(v, UNI[u], w) && x != u && note("NW: the narrower signature as written does not run", here)
                end
            end
        end
    end
    println("rule ($name): $calls calls. ", isempty(viol) ? "nothing fails" : "")
    for k in sort!(collect(keys(viol))); println("    ", rpad(k, 118), " ", lpad(viol[k], 6), "   e.g. ", ex[k]); end
end
for (nm, r) in RULES
    R = [r(UNI[i], UNI[j]) for i in 1:n, j in 1:n]
    both = count(i < j && R[i, j] && R[j, i] for i in 1:n, j in 1:n)
    nt = count(R[i, j] && R[j, k] && !R[i, k] && i != k && meet3(UNI[i], UNI[j], UNI[k]) && (hastrait(UNI[i]) || hastrait(UNI[j]) || hastrait(UNI[k])) for i in 1:n, j in 1:n, k in 1:n)
    println("order ($nm): pairs $(count(R)), both ways $both, chains with a trait that are not transitive where a value could be under all three $nt")
    check(nm, (M, v, w) -> winner(R, M, v, w), (M, v, w) -> winner(R, M, v, w; chain = true))
end
check("c", winner_c, nothing)

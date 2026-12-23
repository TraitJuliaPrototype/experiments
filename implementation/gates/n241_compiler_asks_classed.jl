# Gate (finding 572; stage t561; compiler §4.8, "a negative is recorded, or it is not folded"): every place in `Compiler/src` that asks whether two
# types meet (`typeintersect`, `tmeet`, `⊓`, `intersects_now`, the runtime's functions of the same question), and every `<:`, `⊑`, `⊏`, `⋤` whose "no" the
# code goes on with (negated, before `||`, or a condition with an `else`), is named in `../t561/asks-allowed.txt` with its class and the reason:
#     none      no set reaches it, or no membership can change the answer        closed    a closed build, whose memberships are final
#     wide      a "no" that a membership ends only widens or costs, or is blocked before it is used
#     recorded  the frame records the absence, or its caller does               def       the meet itself, or a function made of it
#     wrong     unrecorded and relied on: a program of `../t561` shows it       open      the same form, with no program
# The compiler's `hasintersect` is not among them: its "no" holds in every world (`typeutils.jl`), so whoever asks it may rely on it. Base's own, which
# answers by the members of today, may not be taken (`Base.hasintersect`, or named in a `using`): the gate fails on it.
# A place is <file>:<function>|<question>, with its count: a new one, one more or one fewer, one with no class or no reason fails.
# It reads the source: it sees no question behind another name, none of codegen or of the runtime, and no answer passed on by a function (`x = a <: b`).
#     julia n241_compiler_asks_classed.jl [list | <Compiler/src>]
const MEET = Set(split("typeintersect tmeet ⊓ intersects_now jl_type_intersection jl_type_intersection_with_env jl_has_empty_intersection jl_has_empty_intersection_noenv"))
const SUB = Set(split("<: >: issubtype jl_subtype jl_subtype_declared ⊑ ⊏ ⋤ ⊑ᵢ ⊏ᵢ ⋤ᵢ ⊑ₒ ⊏ₒ ⋤ₒ ⊑ₚ ⊏ₚ ⋤ₚ"))
const CLASSES = Set(split("none closed wide recorded def wrong open"))
name(x) = x isa Symbol ? x : x isa QuoteNode && x.value isa Symbol ? x.value : x isa Expr && x.head === :. && length(x.args) == 2 ? name(x.args[2]) :
          x isa Expr && x.head in (:call, :where, :(::), :curly) && !isempty(x.args) ? name(x.args[1]) : nothing
const SITES = Dict{String,Vector{Int}}(); const LINE = Ref(0)
note(f, w) = push!(get!(Vector{Int}, SITES, "$f|$w"), LINE[])
function walk(x, f, no::Bool, top::Bool)       # `no`: the code goes on where the answer is "no"
    x isa LineNumberNode && (LINE[] = x.line; return)
    x isa Expr || return
    h = x.head
    if h === :function || h === :macro || (h === :(=) && x.args[1] isa Expr && x.args[1].head in (:call, :where, :(::)))
        n = name(x.args[1]); top && n !== nothing && (f = string(f, n); top = false)
        return foreach(a -> walk(a, f, false, top), x.args[2:end])
    end
    h in (:struct, :abstract, :primitive, :where, :curly, :quote, :(::)) && return
    s = h in (:<:, :>:) && length(x.args) == 2 ? string(h) : ""
    if h === :call
        n = name(x.args[1]); n === :ccall && (n = name(x.args[2])); s = n === nothing ? "" : string(n)
        n === :! && return foreach(a -> walk(a, f, true, top), x.args[2:end])
    end
    (s in MEET || (no && s in SUB)) && note(f, s)
    if h in (:if, :elseif)
        walk(x.args[1], f, length(x.args) > 2, top); return foreach(a -> walk(a, f, false, top), x.args[2:end])
    elseif h === :||
        walk(x.args[1], f, true, top); return foreach(a -> walk(a, f, no, top), x.args[2:end])
    end
    foreach(a -> walk(a, f, h === :&& && no, top), x.args)
end
function sites!(srcs)
    empty!(SITES)
    for (file, s) in srcs; LINE[] = 0; walk(Meta.parseall(s; filename = file), file * ":", false, true); end
end
function faults(srcs, allow)
    sites!(srcs); bad = String[]
    for (k, v) in sort!(collect(SITES); by = first)
        a = get(allow, k, nothing); n = a === nothing ? 0 : sum(first, a)
        why = a === nothing ? "not named in the allow list" : length(v) != n ? "$(length(v)) places, the allow list has $n" :
              any(x -> !(x[2] in CLASSES) || isempty(x[3]), a) ? "named with no class or no reason" : continue
        push!(bad, "$k: $why (lines $(join(v, " ")))")
    end
    for k in sort!(collect(keys(allow))); haskey(SITES, k) || push!(bad, "$k: in the allow list, not in the source"); end
    return bad
end
dir = !isempty(ARGS) && ARGS[1] != "list" ? ARGS[1] : joinpath(Sys.BINDIR, "..", "..", "Compiler", "src")
srcs = [relpath(joinpath(d, p), dir) => read(joinpath(d, p), String) for (d, _, fs) in walkdir(dir) for p in fs if endswith(p, ".jl")]
if ARGS == ["list"]
    sites!(srcs); foreach(((k, v),) -> println(k, " ", length(v), "  lines ", join(v, " ")), sort!(collect(SITES); by = first)); exit()
end
allow = Dict{String,Vector{Tuple{Int,String,String}}}()
for l in eachline(joinpath(@__DIR__, "..", "t561", "asks-allowed.txt"))
    (isempty(l) || l[1] == '#') && continue
    a = split(l, ' '; limit = 4); push!(get!(Vector{Tuple{Int,String,String}}, allow, a[1]), (parse(Int, a[2]), get(a, 3, ""), strip(get(a, 4, ""))))
end
# the controls: a question added to the source, of each form, is found
ok = true
for (what, line) in ("intersects_now" => "control_ask(a, b) = intersects_now(a, Bool) || return b", "tmeet" => "function control_ask(𝕃, a, b)\n    r = tmeet(𝕃, a, b)\nend",
                     "jl_type_intersection" => "control_ask(a, b) = ccall(:jl_type_intersection, Any, (Any, Any), a, b)",
                     "<:" => "control_ask(a) = (if !(Int <: a); return 1; end; 2)", "⊑" => "control_ask(a) = a ⊑ Bool || return 1", "<:" => "control_ask(a) = a <: Bool ? 1 : 2")
    n = count(startswith("control.jl:control_ask|$what:"), faults([srcs; "control.jl" => line], allow))
    n == 1 || (println("the control ", what, ": found ", n, " times"); global ok = false)
end
bad = faults(srcs, allow)
# Base's question under its own name
takes(x) = x isa Expr && ((x.head === :. && length(x.args) == 2 && x.args[1] === :Base && name(x.args[2]) === :hasintersect) ||
    (x.head === :(:) && x.args[1] == Expr(:., :Base) && Expr(:., :hasintersect) in x.args) || any(takes, x.args))
for (what, line) in ("a qualified name" => "f(a, b) = Base.hasintersect(a, b)", "a using" => "using Base: isType, hasintersect")
    takes(Meta.parseall(line)) || (println("the control ", what, " is not seen"); global ok = false)
end
append!(bad, ("$f: takes Base's `hasintersect`" for (f, s) in srcs if takes(Meta.parseall(s; filename = f))))
foreach(x -> println("! ", x), bad)
count_of(c) = sum(x -> x[2] == c ? x[1] : 0, Iterators.flatten(values(allow)); init = 0)
println(length(SITES), " kinds of places, ", sum(length, values(SITES)), " places (", join(("$c $(count_of(c))" for c in split("none closed wide recorded def wrong open")), ", "), "), ", length(bad), " faults")
ok &= isempty(bad)
println("n241: ", ok ? "OK" : "FAIL"); exit(ok ? 0 : 1)

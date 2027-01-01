# The equalities of types: every `==`, `!=`, `isequal`, `in`, and lookup in a table keyed by them, whose operands can be types, in the compiler, in
# Base and in the system image's standard library. `==` of types is a subtype question asked both ways, so it also holds by a membership
# (`Union{X,S} == X` while S is in X). Code that means "the same type" asks `same_type` (compiler §4.5). Found by inferring each method at its own
# signature: a text search cannot tell which operands are types.
#     julia type_equalities.jl [--all]      about a minute, on a compute node; exit 1 if a place has no verdict in type_equalities.tsv
# A verdict is by file and text of the line, not its number. Outside the compiler only what is known to be a type on one side is listed: `a == b`
# of two unknown values is the caller's `==`. Not listed: a table kept by identity (`IdSet`, `IdDict`), and a comparison with a constant type that is
# concrete or `Union{}`, which no other type equals by a membership.
const CC = Base.Compiler
const NAMES = (:(==), :!=, :isequal, :in, :∈, :∉, :≠)
const TREE = rstrip(normpath(Sys.BINDIR, "..", ".."), '/')
const SRC = Dict{String,Vector{String}}()
settled(@nospecialize(t)) = (T = t isa CC.Const ? t.val : CC.isconstType(t) ? t.parameters[1] : Any; T isa Type && (T === Union{} || isconcretetype(T)))
maybe_type(@nospecialize(t)) = typeintersect(CC.widenconst(t), Type) !== Union{}
# what holds types, where it is compared or looked up as a whole: a vector or a table of them
function holds_types(@nospecialize(t))
    t = CC.widenconst(t)
    t isa DataType || return false
    t <: Core.SimpleVector && return true
    t <: Base.IdSet && return false
    t <: Union{AbstractArray, AbstractSet, Tuple} && return any(p -> p isa Type && p !== Union{} && typeintersect(p, Type) !== Union{}, t.parameters)
    t <: AbstractDict && !(t <: IdDict) || return false
    K = eltype(t); return K isa DataType && K <: Pair && length(K.parameters) == 2 && K.parameters[1] isa Type && maybe_type(K.parameters[1])
end
is_type(@nospecialize(t)) = (t = CC.widenconst(t); t !== Union{} && t <: Type)
function source_line(file, line)
    for d in ("base", "")
        f = startswith(file, "/") ? file : normpath(joinpath(TREE, d, file))
        isfile(f) || continue
        ls = get!(() -> readlines(f), SRC, f)
        line in eachindex(ls) && return replace(f, TREE * "/" => "", "usr/share/julia/" => ""), join(split(ls[line]), ' ')
    end
    return file, "?"
end
function visit!(found, m::Method, strict::Bool)
    cts = try
        Base.code_typed_by_type(m.sig; optimize=false, debuginfo=:source)
    catch
        return false
    end
    for (src, _) in cts
        src isa Core.CodeInfo || continue
        argt(@nospecialize(x)) = x isa Core.SSAValue ? src.ssavaluetypes[x.id] : x isa Core.SlotNumber ? src.slottypes[x.id] :
            x isa Core.Argument ? src.slottypes[x.n] : x isa QuoteNode ? CC.Const(x.value) : x isa GlobalRef ? (isdefined(x.mod, x.name) ? CC.Const(getglobal(x.mod, x.name)) : Any) :
            x isa Expr ? Any : CC.Const(x)
        for (pc, st) in enumerate(src.code)
            st isa Expr && st.head === :(=) && (st = st.args[2])
            (st isa Expr && st.head === :call && length(st.args) >= 2) || continue
            f = argt(st.args[1]); f isa CC.Const || continue
            n = f.val isa Function ? nameof(f.val) : nothing
            ts = Any[argt(a) for a in st.args[2:end]]
            hit = if n in NAMES && length(ts) == 2 && any(settled, ts)
                false
            elseif n in NAMES && length(ts) == 2
                x, y = ts
                if n in (:in, :∈, :∉)
                    maybe_type(x) && (holds_types(y) || CC.widenconst(y) === Any) && (!strict || is_type(x))
                else
                    (maybe_type(x) && maybe_type(y) && (!strict || is_type(x) || is_type(y))) ||
                        (!strict && (holds_types(x) || holds_types(y)) && typeintersect(CC.widenconst(x), CC.widenconst(y)) !== Union{})
                end
            elseif n in (:get, :get!, :haskey, :getindex, :setindex!, :delete!, :push!) && !isempty(ts)
                t = CC.widenconst(ts[1])
                t isa DataType && (t <: Union{AbstractDict, AbstractSet} && holds_types(t))
            else
                false
            end
            hit || continue
            locs = Base.IRShow.buildLineInfoNode(src.debuginfo, m, pc)
            isempty(locs) && continue
            file, text = source_line(String(locs[1].file), Int(locs[1].line))
            push!(get!(() -> Set{String}(), found, (file, Int(locs[1].line), text)), string(n, "(", join(string.(CC.widenconst.(ts)), ", "), ")"))
        end
    end
    return true
end
function main()
    found = Dict{Tuple{String,Int,String},Set{String}}(); n = failed = 0
    todo = Tuple{Method,Bool}[]
    under(m::Module, root) = (while true; m === root && return true; p = parentmodule(m); p === m && return false; m = p; end)
    Base.visit(Core.methodtable) do m
        push!(todo, (m, !under(m.module, CC))); return true
    end
    lk = ReentrantLock()
    for (m, strict) in todo
        n += 1; visit!(found, m, strict) || (failed += 1)
    end
    verdicts = Dict{Tuple{String,String},String}()
    tsv = joinpath(@__DIR__, "type_equalities.tsv")
    isfile(tsv) && for l in eachline(tsv)
        (isempty(strip(l)) || startswith(l, "#")) && continue
        f, t, v = split(l, '\t'; limit=3); verdicts[(f, t)] = v
    end
    tally = Dict{String,Int}(); new = 0
    for (k, calls) in sort!(collect(found); by=first)
        v = get(verdicts, (k[1], k[3]), nothing); new += v === nothing
        c = v === nothing ? "NO VERDICT" : first(split(v, ':')); tally[c] = get(tally, c, 0) + 1
        (v === nothing || "--all" in ARGS) && println(k[1], ":", k[2], "\t", first(k[3], 150), "\t", something(v, "NO VERDICT"), "\t", first(join(calls, "; "), 160))
    end
    gone = count(k -> !any(f -> (f[1], f[3]) == k, keys(found)), keys(verdicts))
    println(n, " methods (", failed, " not inferred), ", length(found), " places: ", join(("$k $v" for (k, v) in sort!(collect(tally))), ", "), "; ", gone, " verdicts name a line that is gone")
    return new == 0
end
exit(main() ? 0 : 1)

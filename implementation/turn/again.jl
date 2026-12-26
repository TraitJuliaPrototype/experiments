# is a verdict kept over an edit the one a check from nothing gives? (finding 1026, `read_again!`) Checked modules, then edits one after another in the session, harmless and
# harmful; after each, every module's kept verdicts (what its entries' first faults are, what they rest on, the calls they leave open) against a check of it in a world of its own.
using TraitWorld
const B = TraitWorld.Bounds
Base.CoreLogging.disable_logging(Base.CoreLogging.Warn)
mods = ["public f\n(f(v::Vector{K})::Vector{K}) where {K} = sort(v)",
        "public f, g\n(f(v::Vector{K})::Vector{K}) where {K} = sort(v; rev = true)\n(g(v::Vector{K})::Vector{K}) where {K} = reverse(v)",
        "public f, g, h\n(f(a::K, b::K)::Bool) where {K <: Base.Equatable} = a == b\n(g(v::Vector{K})::Int) where {K} = (n = 0; for x in v; n += 1; end; n)\n(h(v::Vector{K}, i::Int)::K) where {K} = v[i]",
        "public f, g\nstruct P{T}; x::T; end\n(f(p::P{T}, v::Vector{T})::P{T}) where {T} = (push!(v, p.x); P{T}(v[1]))\n(g(v::Vector{T})::T) where {T <: Real} = (s = v[1]; for x in v; s = ifelse(x < s, x, s); end; s)",
        "public f, g\nf(v::Vector{Float64})::Float64 = sum(v)\ng(v::Vector{String})::Dict{String,Int} = (d = Dict{String,Int}(); for x in v; d[x] = get(d, x, 0) + 1; end; d)"]
Ms = Module[]
for (i, s) in enumerate(mods)
    include_string(Main, "module M$i\nusing TraitWorld\n@warn_not_fully_typed @trait_module\n$s\nend"); push!(Ms, getglobal(Main, Symbol(:M, i)))
end
edits = ["Base.isless(a::T, b::T)::Bool = a.x < b.x", "Base.isless(a::T, b::T) = Base.inferencebarrier(a.x < b.x)", "Base.isless(a::T, b::T) = \"no\"", "Base.isless(a::T, b::T) = error(\"no\")",
         "Base.isless(a::T, b) = true", "Base.isless(a, b::T) = 1", "Base.lt(o::Base.Order.ForwardOrdering, a::T, b::T) = a.x < b.x", "Base.Order.lt(o::Base.Order.ForwardOrdering, a::T, b::T) = 1",
         "Base.isless(a::Vector{T}, b::Vector{T}) = nothing", "Base.isless(a::T, b::T) = a.x + b.x", "Base.:(==)(a::T, b::T) = 1", "Base.:(==)(a::T, b::T)::Bool = a.x == b.x", "Base.convert(::Type{T}, x::Int) = 3",
         "Base.convert(::Type{T}, x) = x", "Base.getindex(v::Vector{T}, i::Int) = 1", "Base.push!(v::Vector{T}, x::T) = 1", "Base.iterate(v::Vector{T}) = nothing", "Base.iterate(v::Vector{T}, i::Int) = 1",
         "Base.length(v::Vector{T}) = \"x\"", "Base.:<(a::T, b::T) = 1", "Base.hash(a::T, h::UInt) = 1", "Base.similar(v::Vector{T}) = 1", "Base.copy(v::Vector{T}) = 1", "Base.reverse(v::Vector{T}) = 1",
         "Base.sort!(v::Vector{T}; kw...) = 1", "Base.setindex!(v::Vector{T}, x::T, i::Int) = 1", "Base.isless(a::Main.Two{T}, b::Main.Two{T}) where {T} = 1", "Base.isless(a::T, b::T)::Int = 1", "Base.isless(a::Any, b::Any) = 1"]
struct Two{T}; x::T; end
show_(fs, n, o) = string(isempty(fs) || fs === nothing ? "passes" : "refused", ", rests on ", n, ", open ", length(o))
bad = same = held = again = changed = 0; last_ = Dict{Module,Any}()
for (k, e) in enumerate(edits), rep in 1:2
    n = Symbol(:T, k, :_, rep); @eval struct $n; x::Int; end
    c = B.RECHECKED[]
    t = @elapsed try include_string(Main, replace(e, r"\bT\b" => string(n))) catch err; println("   (the edit raised: ", first(sprint(showerror, err), 160), ")") end
    global again += B.RECHECKED[] - c
    @eval dummy() = $k + $rep                 # (a world of its own for the check from nothing)
    for M in Ms
        root = TraitWorld._package_root(M)
        B.decide!(root)
        kept = Dict{Symbol,String}(x.method.name => string(x.fault === nothing ? "passes" : "refused", ", rests on ", x.residuals, ", open ", length(x.open)) for x in B.KEPT[root].entries if x.method.module === M)
        claimed = B.passed(M)
        @eval dummy2() = $k
        r = Base.invokelatest(B.check_bounds, M)
        new = Dict{Symbol,String}(v.method.name => string(v.verdict === :pass ? "passes" : "refused", ", rests on ", length(v.residuals), ", open ", length(B.open_calls((v,), root))) for v in r.verdicts)
        haskey(last_, M) && last_[M] != new && (global changed += 1); last_[M] = new
        # wrong: what is kept says less than a check from nothing. Held: a refusal stands until an answer it rests on changes (Julia keeps no edge under a result of `Any`), and
        # a module refused at its own end keeps no pass
        wrong = [n for (n, s) in new if startswith(s, "refused") && (claimed || startswith(get(kept, n, "refused"), "passes")) || startswith(s, "passes") && startswith(get(kept, n, "refused"), "passes") && kept[n] != s]
        kept == new ? (global same += 1) : isempty(wrong) ? (global held += 1) : (global bad += 1; println("DIFFERS after `", e, "` (", n, "), ", M, "\n   kept ", kept, "\n   new  ", new))
    end
end
println("edits ", 2length(edits), ", modules' verdicts compared ", same + bad + held, ", the same ", same, ", a refusal held ", held, ", changed by an edit ", changed, ", entries checked again in full ", again, ", different ", bad)
println(bad == 0 ? "again: OK" : "again: FAILED")

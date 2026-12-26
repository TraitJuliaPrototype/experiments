# join.jl (E-1002): why `typejoin` cannot be evaluated at compile time by facts, and whether a copy in Base with its element writes at the method's own signature
# can; and what the loss does to keyword arguments of mixed types.
const CC = Base.Compiler
src = read(joinpath(Sys.BINDIR, "..", "..", "base", "promotion.jl"), String); a0 = findfirst("function typejoin(@nospecialize(a), @nospecialize(b))", src).start
text = src[a0:a0+first(findfirst("\nend\n", src[a0:end]))+3]; ren(s, n) = replace(s, "function typejoin(" => "function $n(", "invoke(typejoin," => "invoke($n,", r"\btailjoin\(" => "tail$n(")
t0 = findfirst("function tailjoin(", src).start; tail = src[t0:t0+first(findfirst("\nend\n", src[t0:end]))+3]
w(s) = replace(s, r"(?m)^(\s*)(c|vars)\[([^\]]+)\] = (.*)$" => s"\1invoke(setindex!, Tuple{Vector{Any}, Any, Int}, \2, (\4), \3)")
sp(s) = replace(s, "return Tuple{c...}" => "return Core._apply_iterate(iterate, Core.apply_type, (Tuple,), c)")
for (n, t) in (:joina => text, :joinb => w(text), :joinc => sp(w(text))); Core.eval(Base, Meta.parse(ren(tail, n))); Core.eval(Base, Meta.parse(ren(t, n))); end
println(tail)
println(count("invoke(setindex!", w(text)), " writes at the method's own signature")
k1(a, b) = pairs((; x = a, y = b)); kw(; kws...) = values(kws); k2(a, b) = kw(; x = a, y = b); k3(a) = kw(; x = a, y = a)
const I = CC.NativeInterpreter(Base.get_world_counter(); facts = true)
for f in (Base.typejoin, Base.joina, Base.joinb, Base.joinc); println(f, ": ", Base.infer_effects(f, (Any, Any); interp = I)); end
for (f, t) in ((k1, (Int, Float64)), (k2, (Int, Float64)), (k2, (Int, Int)), (k3, (Int,))); println(f, " ", t, " → ", last(Base.code_typed(f, t; interp = I)[1])); end
val(src, g) = g isa GlobalRef ? getglobal(g.mod, g.name) : g isa Core.SSAValue ? val(src, src.code[g.id]) : g
function sites(f); src = Base.code_typed(f, (Any, Any); interp = I)[1][1]; println("left in ", f); for (i, st) in enumerate(src.code); st isa Expr && st.head === :call || continue; g = val(src, st.args[1]); g isa Core.Builtin && g !== Core._apply_iterate && continue; g isa Core.IntrinsicFunction && continue; println("   ", i, ": ", st); end; end
sites(Base.joina); sites(Base.joinb)
# the callees, which must be free of sites too
for (f, t) in ((Base.tailjoin, (Core.SimpleVector, Int)), (Base.full_va_len, (Core.SimpleVector,)), (Base.unwrapva, (Any,)), (UnionAll, (TypeVar, Any)), (getindex, (Core.SimpleVector, Int)), (setindex!, (Vector{Any}, Any, Int)), (Base._growbeg!, (Vector{Any}, Int)))
    println(f, " ", t, ": ", Base.infer_effects(f, t; interp = I), "  site-free ", CC.is_nortsite(Base.infer_effects(f, t; interp = I))); end

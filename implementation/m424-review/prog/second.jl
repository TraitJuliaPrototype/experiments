# m424-review (E-824): a call that inference proved foldable but whose method the running value decides: the value sits
# behind an abstract field or parameter. The first evaluation asks the membership in dispatch, the second finds the
# method in dispatch's cache. `old` is the caller compiled before the change, `new` a body compiled then; each has a
# process.      second.jl <case> | list
using TraitWorld
const C = Dict{String,Tuple{String,String,Vector{String}}}()
const N = ["1", "2", "1", "2"]
c(n, d, b, e = N) = (C[n] = (d, b, e))
const KK = "@noinline kk(@nospecialize y) = 1; @noinline kk(@nospecialize y::Q) = 2; "
const KS = "kk(y) = 1; kk(y::Q) = 2; "
const KT = "@noinline kt(@nospecialize y::Type) = 1; @noinline kt(@nospecialize y::Type{<:Q}) = 2; "
const BOX = "struct Box; v::Any; end; "
# the value, behind a field of type Any
c("box", BOX * KK * "@noinline h(b) = kk(b.v)", "h(Box(x))")
c("box_small", BOX * KS * "h(b) = kk(b.v)", "h(Box(x))")
c("box_spec", BOX * KS * "@noinline h(b) = kk(b.v)", "h(Box(x))")
c("box_two", BOX * KS * "@noinline g(b) = kk(b.v) + 0; @noinline h(b) = g(b)", "h(Box(x))")
c("box_const", BOX * KS * "const B1 = Box(HT(1)); @noinline h(b) = kk(b.v)", "h(B1)")
c("some", KS * "@noinline h(b) = kk(something(b))", "h(Some{Any}(x))")
c("pair", KS * "@noinline h(b) = kk(b.second)", "h(Pair{Symbol,Any}(:a, x))")
c("pair_const", KS * "const P1 = Pair{Symbol,Any}(:a, HT(1)); @noinline h(b) = kk(last(b))", "h(P1)")
c("nt_any", KS * "@noinline h(b) = kk(b.a)", "h(NamedTuple{(:a,),Tuple{Any}}((x,)))")
c("union_field", "struct HU end; struct Box; v::Union{HT,HU}; end; " * KS * "@noinline h(b) = kk(b.v)", "h(Box(x))")
c("abs_field", "abstract type Ab end; struct HA <: Ab end; struct Box; v::Ab; end; " * KS * "@noinline h(b) = kk(b.v)", "h(Box(HA()))")
c("box_try", BOX * KS * "@noinline h(b) = (try; kk(b.v); catch; 0; end)", "h(Box(x))")
c("box_user", BOX * "@noinline h(b) = (y = b.v; y isa Q ? 2 : 1)", "h(Box(x))")
c("box_throw", BOX * "kk(y::Q) = 2; kk(y::Int) = 3; @noinline h(b) = kk(b.v)", "h(Box(x))", ["raises", "2", "raises", "2"])
c("box_three", BOX * KS * "kk(y::Int) = 3; @noinline h(b) = kk(b.v)", "h(Box(x))")
# a type, behind an abstract parameter
c("typ", KT * "@noinline h(b) = kt(b.v)", "h(Box(HT))"); C["typ"] = (BOX * C["typ"][1], C["typ"][2], N)
c("typ_field", "struct Box; v::Type; end; " * KT * "@noinline h(b) = kt(b.v)", "h(Box(HT))")
c("typ_nospec", KT * "@noinline h(@nospecialize T::Type) = kt(T)", "h(HT)")
c("typ_param", KT * "@noinline h(@nospecialize T::Type) = kt(T.parameters[1])", "h(Vector{HT})")
c("typ_eltype", KT * "@noinline h(@nospecialize T::Type) = kt(eltype(T))", "h(Vector{HT})")
# not specialized on the value
c("nospec", KS * "@noinline h(@nospecialize b) = kk(b)", "h(x)")
c("nospec_wrap", BOX * KS * "@noinline h(@nospecialize b) = kk(b)", "h(Box(x).v)")
c("tuple_any", KS * "@noinline h(@nospecialize(b::Tuple)) = kk(b[1])", "h((x, 1))")
c("svec", KS * "@noinline h(b) = kk(b[1])", "h(Core.svec(x))")
c("varargs", KS * "@noinline h(@nospecialize(b...)) = kk(b[1])", "h(x, 1, 2.0)")
c("closure", BOX * KS * "mk(b) = () -> kk(b.v); @noinline h(b) = mk(b)()", "h(Box(x))")
# the method table's own questions
c("applicable", BOX * "ap(y::Q) = 2; @noinline h(b) = applicable(ap, b.v) ? 2 : 1", "h(Box(x))")
c("hasmethod", BOX * "ap(y::Q) = 2; @noinline h(b) = hasmethod(ap, Tuple{typeof(b.v)}) ? 2 : 1", "h(Box(x))")
c("hasmethod_f", BOX * "ap(y::Q) = 2; Base.@assume_effects :foldable h(b) = hasmethod(ap, Tuple{typeof(b.v)}) ? 2 : 1", "h(Box(x))")
c("applicable_f", BOX * "ap(y::Q) = 2; Base.@assume_effects :foldable h(b) = applicable(ap, b.v) ? 2 : 1", "h(Box(x))")
c("rtype_f", BOX * "rt(y) = 1; rt(y::Q) = 2.0; Base.@assume_effects :foldable h(b) = Base.promote_op(rt, typeof(b.v)) === Float64 ? 2 : 1", "h(Box(x))")
c("invokelatest", BOX * KS * "@noinline h(b) = Base.invokelatest(kk, b.v)", "h(Box(x))")
c("constprop", BOX * KS * "@noinline h(b, n) = n == 1 ? kk(b.v) : n", "h(Box(x), 1)")
c("invoke_ci", BOX * KS * "@noinline g(b) = kk(b.v); h(b, c) = c ? g(b) : 0", "h(Box(x), true)")
c("array_type", BOX * "@noinline h(b) = Vector{b.v} <: Vector{<:Q} ? 2 : 1", "h(Box(HT))")
c("promote", BOX * "Base.promote_rule(::Type{<:Q}, ::Type{Int}) = Float64; @noinline h(b) = promote_type(b.v, Int) === Float64 ? 2 : 1", "h(Box(HT))")
c("convert_sup", BOX * KS * "@noinline h(b) = kk(b.v)::Int + kk(1)", "h(Box(x))", ["2", "3", "2", "3"])
word(v) = string(v)
call(g) = try word(g()) catch e; e isa Union{MethodError,TypeError,ErrorException} ? "raises" : "?" * string(typeof(e)) end
function run1(n)
    M = Module(gensym(:case)); Core.eval(M, :(using TraitWorld)); run(s) = Base.invokelatest(include_string, M, s)
    d, b, e = C[n]; run("@trait Q\nstruct HT; x::Int; end"); run(d)
    # x is made in the caller, so that it is a constant there
    b = replace(b, r"\bx\b" => "HT(1)")
    run("f() = $b"); f = run("f"); ok = true; print(rpad(n, 14)); flush(stdout)
    for (i, (p, act)) in enumerate(["none" => "", "member" => "@implement Q HT" * (n == "abs_field" ? "; @implement Q HA" : ""), "ended" => "delete_membership(Q, HT)" * (n == "abs_field" ? "; delete_membership(Q, HA)" : ""), "again" => "@implement Q HT" * (n == "abs_field" ? "; @implement Q HA" : "")])
        run(act); a = call(() -> Base.invokelatest(f)); g = run("() -> $b"); w = call(() -> Base.invokelatest(g))
        ci = Base.invokelatest(code_typed, g, ())[1][1]; r = ci.code[end]
        print(" ", p, " old=", a, w == a ? "" : " new=" * w, r isa Core.ReturnNode && isdefined(r, :val) && !(r.val isa Core.SSAValue) ? "(folded)" : ""); flush(stdout)
        a == e[i] && w == a || (ok = false; print(" [", e[i], "]")); flush(stdout)
    end
    println(ok ? "  right" : "  WRONG")
end
ARGS[1] == "list" ? print(join(sort!(collect(keys(C))), " ")) : run1(ARGS[1])

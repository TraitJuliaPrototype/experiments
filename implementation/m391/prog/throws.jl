# m391 (E-847): throws that are no interrupt, and the same call again; then the state and another task. One line a case: the same
# lines are expected of every build.   julia -t 2,0 throws.jl
using RP
using RP: run1, nspf, nspg, FW, GW
using TraitWorld
const HOOK = TraitWorld._member_hook
const ACT = Ref{Any}(nothing); const CALLS = Ref(0)
deep(x) = x > 0 ? 1 + deep(x + 1) : 0
function hook(@nospecialize(T), @nospecialize(X))
    a = ACT[]
    if a !== nothing && T === a[1]
        CALLS[] += 1
        a[2] === :error && error("the hook's own error")
        a[2] === :overflow && return deep(1)
        a[2] === :late && (r = HOOK(T, X); error("after the check"))
    end
    return HOOK(T, X)
end
short(e) = "raised " * string(nameof(typeof(e))) * ": " * first(replace(sprint(showerror, e), '\n' => ' ', r"0x[0-9a-f]+" => "0x"), 90)
try_(f) = try; string(Base.invokelatest(f)); catch e; short(e); end
line(what, f) = println("throws: ", what, ": ", try_(f), " | again: ", try_(f), " | another task: ", (t = Threads.@spawn try_(f); timedwait(() -> istaskdone(t), 20.0) === :ok ? fetch(t) : "NO END"))
blk(g, k) = () -> Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1($g, Val($k)); end))
run1(nspg, Val(1)); run1(nspf, Val(1))
ccall(:jl_set_member_hook, Cvoid, (Any,), hook)
for (i, how) in enumerate((:error, :overflow, :late))
    ACT[] = (GW{Val{100i}}, how); CALLS[] = 0
    line("the hook $how, a function's use", () -> run1(nspg, Val(100i))); println("throws:   asked ", CALLS[])
    ACT[] = (GW{Val{100i+1}}, how)
    line("the hook $how, a block's use", blk(nspg, 100i + 1))
    ACT[] = nothing
end
line("a failing member", blk(nspf, 900)); line("a passing member", blk(nspg, 901))
@generated ge(::Val{k}) where {k} = error("generator ", k)
@generated go(::Val{k}) where {k} = deep(1)
usege(v) = ge(v); usego(v) = go(v)
line("a generator's error", () -> usege(Val(1))); line("a generator's overflow", () -> usego(Val(1)))
line("reflection on a generator's error", () -> Base.return_types(usege, (Val{2},)))
line("reflection on a generator's overflow", () -> Base.return_types(usego, (Val{2},)))
Base.@assume_effects :foldable @noinline ff(x::Int) = x > 2 ? error("folded") : x
usef() = ff(3); line("an evaluated call's error", usef)
line("a block with a generator's error", () -> Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; ge(Val(3)); end)))
# inference itself fails: a method of the compiler's own world cannot be broken from here; a missing source can
struct Bad end
line("inference of a call that cannot be", () -> Base.return_types(Bad(), (Int,)))
line("a failing member at the end", blk(nspf, 902)); line("a passing member at the end", blk(nspg, 903))

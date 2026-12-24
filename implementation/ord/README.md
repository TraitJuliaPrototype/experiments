# ord: what is inferred first decides whether a right call runs (finding 661)

**The question.** Two fully typed packages pass their checks, and `f(xs, ms) = linefit(xs, ms)` raises in a session or runs, by what was inferred before. Which rule makes the answer depend on the order, and what repairs it?

**Builds.** julia 989ee30f56 (`wt/ftb-julia2`, "before"), julia `ord` 17dce5bbe1 (`wt/ord-julia`, "after"), v1.13.2, TraitWorld a431829. The packages are stage `comp`'s, at bb4e1385.

# The mechanism

1. Code is inferred under one of two policies: a trait module's by facts, Base's and a program's plainly. Compiler §2.4 has a callee of the other policy inferred "in an inference of its own". Those inferences nested, on separate call stacks,
   so Julia could not see a recursion across them. A bound of four (`MAX_POLICY_CROSSINGS`, `Compiler/src/facts.jl`) stood in for that.
2. **Past the bound the call was answered `Any`, left to dispatch, and the caller's code was cached with that answer.** Julia keeps no result it limited; this one was kept, though it said only how deep the inference was when it got there.
3. In the case: plain `f`, `linefit` by facts, plain `sum`, `abs2` of Uncertain by facts, plain `Base.literal_pow`, and `^` is the fifth. So `abs2(::Measurement{Float64})` was cached as `Any`. A plain caller is one level more than a direct call, which is why global scope is right.
4. The membership `Measurement{Float64} <: FloatLike` is checked at its first use, after that inference, and reads it: "`abs2`'s method infers its result as `Any`, wider than the declared `Self`". **The right `@implement` is refused for the rest of the session** (`logs/lib.log`).
5. With the membership refused, `fitted(::Vector{T}, …) where {T<:FloatLike}` is no settled call. The library's hook does ask again, by a check whose inference has no policies and no bound. That check reads the refused membership too, and says 1 call is left to run time.

`Base.return_types` first is right because outside the runtime's inference the membership is checked at once, which infers `abs2` from the top.

**Evidence**
- `logs/orders.log`: the cached results by order; only `abs2` differs below `fitted`.
- `bound.jl`: the session's compiler with the bound as a parameter. At 4 it prints each answer of the bound (`logs/min-bound4.log`: "AT THE BOUND `f0` called from `call(f0, …)`"). At 12 every case without a recursion is right (`min-bound12.log`). At 1000 the recursions
  overflow the stack (`min-bound1000.log`): the bound cannot just be raised.

**The smallest program** (`min.jl`; no package): `f0(x) = x + 1; f1(x) = Q.call(f0, x); f2(x) = Q.call(f1, x)` in a module in fully typed mode, `Q.call(f, x) = f(x)` in a plain one. A plain caller of `f2` raises; `f2` called itself first is right. The same through Base: a sum of sums.
A recursion through a plain function (`total(t) = t.v + sum(total, t.kids; init = 0)`) raises in every order.
These raise with the compiler's own check. With the library loaded its hook asks the independent check, which passes, so they run (`logs/lib.log`) but are typed `Any` and dispatch, and nothing says so.

**The bounds engine** passes `linefit` and all 61 entries of Numerics (`../comp/logs/check-final.log`). It infers with an interpreter of its own, which has no policies (read in `bounds.jl`), so it never meets the bound. Its verdict is right; the session's inference was wrong.

# Plain Julia

`permute.jl`: 30 calls across the five packages, in 10 orders, and each alone; 40 sessions an arm (`logs/permute.log`, `permute-ord.log`).

| Arm | Callers and instances | With more than one answer | Of the 30 callers |
|---|---|---|---|
| typed, before | 204 | 35 | 16 |
| typed, after | 204 | 0 | 0 |
| plain twins, our julia | 158 | 0 | 0 |
| plain twins, v1.13.2 | 158 | 0 | 0 |

The fault is ours alone, on these calls. Julia's inference can depend on order where it limits a recursion; none of these calls shows it.

# The repair (built)

**A callee is inferred under its own policy as a frame of the caller's inference, on one call stack.** Julia's inference already runs each frame under the frame's own interpreter. A recursion across the policies is then a cycle, which Julia finds, converges and limits by its own rules, and a limited result is not kept.
The bound and the two functions around it are gone: 6 files, 39 lines added, 71 removed, no change to the library.
- An instance can have code of both policies in one cycle (a boundary). A frame is the same frame only under the same policy; the inliner takes the code of the policy the caller reaches.
- It keeps compiler §2.3 and §2.4's rule that a callee is compiled under its own policy, and what the caller records. It changes §2.4's words "in an inference of its own" and "in a call stack of its own".

| | before | after |
|---|---|---|
| comp's pairs with callers, each alone: differ from plain | 5 (3 wrong) | 2 (plain raises there too) |
| the same, all in one session | 8 (6 wrong) | 2 (the same) |
| `min.jl`, 15 cases: raise | 10 | 0 |
| gates, 242 | n258 and n75 fail | n75 fails (no CSV in the gate's environment) |
| Julia's tests of inference, effects, inliner, passes, invalidation, worlds | 3 fail | the same 3 |
| the six packages' compile, 3 runs | 66.1 to 69.8 s | 65.3 to 76.2 s |
| the program's first result, reports off, 3 runs | 0.133 to 0.143 s | 0.063 to 0.066 s |
| the same, with the reports | 14.9 to 15.4 s | 13.8 to 14.6 s |

The "before" pairs are comp's own log (`../comp/logs/callers.log`). Logs: `pairs-ord.log`, `min.log`, `min-ord.log`, `ctests-*.log`, `ttfx.log`.

# The alternatives

- **Raise the bound.** One number. The dependence stays, further out; a recursion costs one inference per level and is still never typed.
- **Keep the bound, do not cache what rests on it.** Right for the callees, but every caller up to the top is inferred again, the top still gets `Any`, and a recursion is never typed.
- **Do not raise in a session, only report.** It hides the raise of case 661 and leaves the cause: the membership is still refused (an `ImplementError` where it is next used), and the code stays untyped. Not a repair of this fault.

# Should a session raise at an entry whose check passed?

Not decided here; it is a choice of its own. The hook already asks an inference that does not depend on the session's order. What made it wrong was a refused membership, not the asking.
- What a session's raise gives: the program learns at the call that a build would refuse it, where it puts a type that is no declared type for a package's variable (traits §14).
- What it costs: a call that could dispatch stops a program. For an entry of a module whose package check passed, a refusal at declared types is either a fault of the check or of the inference, never the caller's.
- Proposal: keep the raise for a method's own mode and for instances with undeclared types; at an entry that passed, at declared types, warn once and name it a fault of the check. The build refuses in any case.

# Findings

- **675.** A result that rests on the bound of nested inferences is cached as final, so the order of inference decides types, memberships and refusals. The pattern: *an answer limited by where it was asked, kept as if it were the call's*. Repaired on `ord`. It can have moved earlier measurements of sessions with nested higher-order code.
- **676.** `depth(t) = 1 + maximum(depth, t.kids)` (no `init`) leaves a call to dispatch in every order, after the repair too, and on v1.13.2 (`recursions.jl`): Julia widens the recursion's function argument. The compiler's own check raises; with the library its hook passes it.
- **677.** Where a membership was refused, `fully_typed` says of the call "its argument types are not known when compiled", though they are concrete. It should name the refused membership and its reason.
- Open beside this, the same in every order: 52 instances and 7 of the 30 callers still leave a call to dispatch in a session (`groupby`, `median` of floats, `integrate`, `section!`; finding 662 is of this kind). Their reports are what the 14 s to the program's first result are. Not looked into.

# Run

`tools-local/onnode.sh -c 16 -m 100G -t 1:00:00 -- bash <script>`: `min.sh` (`TREES`, `PATCH`, `BOUND`, `OUT`), `orders.sh`, `lib.sh`, `permute.sh` (`JT`, `ARMS`, `DSUF`), `pairs.sh` (`JT`, `OUT`), `gate.sh <tree> '<pattern>'`, `ctests.sh <tree>`, `ttfx.sh`. `seed.sh` made the tree `wt/ord-julia`.

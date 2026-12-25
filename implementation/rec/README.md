# rec: a nested call is no recursion, and a verdict depends on no order (E-981)

**Builds.** Needs both together: julia branch `rec` (on `next` 308e704cce; two commits, `inference: …`) and TraitWorld branch `rec` (on `unified` 8a2a157). "Before" is julia 308e704cce with TraitWorld 8a2a157. Findings 759, 733, 739. Every log's first line names its builds.

**The registry's question (E-981).** In code by facts and in closed builds: do inferred types, and the verdict of `fully_typed`, depend on what was inferred before, and is `map(x -> map(g, x), xs)` taken for a recursion? Baseline: v1.13.2 and julia 308e704cce. What would change the design: that nested calls cannot be told from recursions without a list of functions, without changing plain code, or without inference that does not end.

# What was wrong

Two things, and the second hides the first.

1. **The key.** `map` calls the handed-over closure, which calls `map` again with another function. Inference sees `map` inside `map` with larger types, takes it for a recursion that may not end, and widens the call. The element type is lost. The key is upstream's: the method, not the function handed over.
2. **The cache.** Code between the recursion's frame and the widened call is not cached. But where the inner call was asked first, its code is there, inference does not go into it, and nothing is widened. So the answer depends on what was asked before (finding 733).

`total(vs) = sum(map(v -> sum(s(v)), vs))` of the plan: refused in a fresh session, passed after `fully_typed(center, …)`, refused after `code_typed` or a call of `center` (`logs/surf.log`, base).

# The rules

## Half 1: a call is a recursion of a frame only where it holds what the frame holds

`Compiler/src/abstractinterpretation.jl`, beside `edge_matches_sv`. A call that Julia would widen passes over a frame of its method, and is judged by the next one above, where all of this holds:

- **its types lack a definition that the frame's types are made of** (a `TypeName`, at any depth: a closure, a function, a wrapper, a struct). `map(g, x)` inside `map(x -> map(g, x), xs)` lacks the outer closure. `f(x -> g(x))` inside `f(g)` holds `g`; `f(Generator(b, itr))` inside `f(itr)` holds `itr`'s; a tuple that grows holds the shorter one's parts. These stay recursions.
- **the build is closed, or a frame between the two is by facts.** A recursion of plain frames alone is judged as v1.13.2 judges it.
- **the frames and the call are at concrete types** (`Type` and `DataType` count: a type handed over that Julia does not specialize on).
- **the method does not call itself.** A direct self-call is a recursion whatever it hands on.
- **it passed over fewer than three frames.**

Why it ends: a program has finitely many definitions. A chain without end repeats one, and there the call holds what an earlier frame holds. The bound of three is for time, not for termination: without it a function that hands itself on with k closures is inferred in each order of them.

No function is named in the rule.

## Half 2: a question is asked again from nothing where kept code hid a recursion from it

The library keeps one check between questions (`_CHECKS_KEPT`), and a build starts from nothing. The two answers differ only where kept code hid a call that inference would have widened below the question's own frames. After a question that used kept code, the library looks for exactly that (`_recursion_grows` in `src/fullytyped.jl`): a call in kept code whose nearest frame of the same method, by the compiler's own rule, is one the question made, and whose types that frame would have widened. Then the question is asked again in an empty check of its own. The kept check keeps what it had before, and nothing of that question.

- The compiler notes the frames that got no code of their own (`ClosedCheck.uncached`): those at a call's constants, and those below a widened call. Without them the test missed a case (gate n281).
- The frame that an inference began with is judged as no recursion by upstream's rule (it has no parent). In another question the same frame has one. The test counts it as the question's own.

**In a session, half 2 is not solved.** The session's own inference has one cache and v1.13.2's rules for it. Where types grow without a bound, the session's types still depend on the order, as in v1.13.2 (below).

## In the library, two small ones that follow

- The errors' printer (`src/build_errors.jl`, `_built_show`, `_built_type`) called itself at `IOContext{T}` from `T`: a recursion whose stream grows. It now starts with an `IOContext`.
- The report's walk of the session's records stopped at 400 records. On a recursion without end it followed the chain that far, at ever larger types. It now stops where a recursion grows, and says that it did.

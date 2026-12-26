# Does today's performance advice still work? (E-1008)

The user, 2026-12-26: "A bigger issue is if performance advice given today stops working, e.g. put it in a function is common advice." (a soft rule; `CLAUDE.md`, "Which slowdowns matter").
Baseline: v1.13.2. Build: julia 52cd2771f3 (stage `sites`), TraitWorld 60ffa2a. Everything is written in `Main`, as in a script.

**Yes, for plain code and for functions at a trait. No for one annotation of our own: `f::Callable{A, S}`.**

## Plain code (`tips.jl`, `logs/tips.log`)

- **The function barrier works.** A call into a typed function from code that does not know the type costs up to 3 ns more in the product setting and 6 ns more by facts (10 calls: 247, 275, 305 ns).
  From an inner loop of about 100 elements on it is within 3 to 16 %, at 1000 elements within 3 %. Twelve forms: a container of `Any`, an untyped field, an untyped global, a `Dict{String,Any}`, a closure, `Val(n)`, a keyword, a `do` block, the manual's `strange_twos`.
- **The other tips of the manual** are within 5 % in both settings, but fused broadcast in place by facts (1.11 times). Two are faster.
- **What the advice warns of** can be slow: a loop that dispatches over a `Vector` of an abstract type, 40 times by facts (32 ns a call), 1.0 in the product setting.

## Functions at a trait (`traits.jl`, `logs/traits.log`; ns, a loop of 1000, product setting; by facts the same)

| The value of unknown type is given to | ns |
|---|---|
| a function without a trait | 756 to 797 |
| `l::Law`, a trait as it is by default | 798 |
| `x::Iterable{Float64}` | 781 |
| `l::ErasedLaw`, a trait whose author wrote `@default_dynamic` | 5,619 |
| the same with `compiled_for(l)` | 825 |
| **`f::Callable{Tuple{Float64}, Float64}`** | **20,154** |
| the same with `compiled_for(f)` | 836 |

- **`Callable` boxes a function by default,** so a loop in the function dispatches at each call: 25 times slower than `f::F where {F}`. Its box costs 20 ns a call, another trait's 5.6. Why is not looked into.
- A trait of one's own takes the value as it is unless its author says otherwise. `Callable` is the exception, chosen so that a library is compiled once for all the functions it is given (traits §7.8, §9).

Run: `tools-local/onnode.sh -c 4 -m 20G -t 15:00 -- bash tips.sh`, `-c 8 -m 30G … traits.sh`; under a minute each.

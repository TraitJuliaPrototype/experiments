# mixedt (E-1019): a small union held in one type

Questions for the note `writeup/plans/2026-12-26-unions.md`. Does Julia's fast path for small unions survive when the union is a field of one type that values have (`struct OneOf{U}; held::U; end`)? Is the check of a membership at that type the proof that a union satisfies a trait? Main session; small scripts, one run each, compute node at half load. Nothing here is in the library.

## Speed (`speed.jl`, `logs/speed-*.log`; Julia 1.13.2, 10^6 elements, ms, least of 5)

"View": the array of the union, unchanged, seen as an array of `OneOf` without a copy.

| | `Vector{Union{Int,Float64}}` | `Vector{OneOf{…}}` | the view | `Vector{Any}` |
|---|---|---|---|---|
| bytes an element | 9 | 16 | 9 | |
| keep half, into a new `Vector{T}` | 2.1 | 3.4 | 2.9 | 1.1 |
| reverse | 0.9 | 1.6 | 0.9 | 0.8 |
| a test an element, a sum | 1.3 | 1.2 | 1.3 | 14.5 |
| the total, by `+` of two elements | 2.4 | 2.4 | 2.4 | 15.1 |
| the largest, by `isless` | 1.9 | **20.8** | **21.1** | 10.2 |
| sort | 58 | 141 | 65 | 635 |

With `Union{Missing,Float64}`: a test and a sum 0.7, 1.1, 1.1; the largest 1.0, 20.4, 20.4; sort 19, 144, 59.

- **"The largest" is no matter of unions** (`largest.jl`, `logs/largest-*.log`, on 1.13.2 and on `next` 6ae09a5637): a plain struct of a flag and a number is as slow (20.4), nothing is allocated, and the same loop that keeps the index takes 0.3, or that keeps what is inside 0.85. A struct of two parts carried through a loop is slow. The cause in the machine code was not looked for.
- **Sorting:** Julia sorts a `Union{Missing,T}` by its missing values apart. An array of `Option` copied to the union, sorted and copied back takes 16 ms, where sorting it as it is takes 138.

## The proof (`proof.jl`, `logs/proof-*.log`; `next` 6ae09a5637, TraitWorld 4a29fc0)

A trait `Addable` (`plus(a, b::Self)::Self`, `neg(a)::Self`) in a fully typed module, and `OneOf{U}` made a member by forwarding to what it holds.

| Stated in the module | The check |
|---|---|
| for `OneOf{Union{Int,Float64}}` | passes: every pair has a `plus`, and each result is in the union |
| for `OneOf{Union{Meters,Seconds}}` | refused: "no method takes the call: `plus(::Seconds, ::Meters)`" |
| for every `OneOf{U}` at once | refused: nothing is known of `U`. So it is stated union by union |

By run, two elements of a vector:

| | `Vector{Union{Int,Float64}}` | `Vector{OneOf{Union{Int,Float64}}}` |
|---|---|---|
| `first_two(v::Vector{T}) where {T} = pick(v[1], v[2])`, `pick(a::T, b::T)` | `MethodError`, though the module passed | runs |
| the same behind a bound `T <: Addable` | `MethodError` | runs |
| `plus(v[1], v[2])` behind the bound | runs | runs |

Not tried: storing through the view in a checked package; a program built from it; three and more parts; `OneOf` with `String`.

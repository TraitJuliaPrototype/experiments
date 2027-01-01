# jl114 (E-1022): is the hole that Julia 1.14 closes in `Type{T}` wider with traits?

Julia 1.14 (release notes; #33136, #62141): `Type{T} <: S` holds only where every type `==` to `T` is an instance of `S`. Until then `Type{Tuple{Int}} <: DataType` held, though `Tuple{S} where S<:Int` is `==` to `Tuple{Int}`, is a `Type{Tuple{Int}}`, and is a `UnionAll`.

**Why it might be worse here.** While `S` is in the trait `X`, `Union{X,S} == X` holds, and `Union{X,S}` is a `Union` where `X` is a `DataType`. If `Type{X}` held `Union{X,S}`, an odd spelling in plain Julia would be an everyday case here.

**Setting.** v1.13.2 (45b6d15e34); julia `next` f8d7124bbc with TraitWorld eee5c84, by default and with `--compile-by-facts=all`. One run each; the answers, no times.

| Question | Answer | Log |
|---|---|---|
| Does v1.13.2 have the hole in compiled code? | Yes. `U = Tuple{S} where S<:Int`, passed to a method at `Type{Tuple{Int}}`: `x isa DataType` is `true`, a call on `x` runs the `DataType` method, and `x.name` reads `Tuple{Int}`'s field. `x isa Type{Tuple{Int}}` in compiled code is false for it, at top level true. `Vector{S} where Int<:S<:Int` the same. | `logs/plain-v1.13.2.log` |
| Is our build the same there? | Yes, line for line | `logs/plain-tjoin.log` |
| Does a membership put `Union{X,S}` into `Type{X}`? | No. `Union{X,S} isa Type{X}` is false, and a method at `Type{X}` is not called with it: `isa` asks the declared types (E-1017). Before, with and after a membership the same method runs. | `logs/traits-default.log`, `logs/traits-all.log` |
| A trait whose member is a type value, `@implement C Type{Tuple{Int}}` | `U isa C` is true, at top level and compiled | the same |

**So the hole is plain Julia's, and traits do not widen it.** Not run: the build before `tjoin` (a7867d742d), where `isa` of types asked memberships; Julia 1.14 itself.

**What does not fit together:** `Union{X,S} == X` is true and `Union{X,S} isa Type{X}` is false. In 1.14 `Type{T}` is by definition every `U` with `U == T`. Finding 1227 has the same root.

Run: `tools-local/onnode.sh -c 16 -t 0:30:00 -- bash run.sh` (logs to `/p/tmp/$USER/tw/jl114/`); `plain.jl` alone on v1.13.2.

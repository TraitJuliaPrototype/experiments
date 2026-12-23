# s475: the order of methods at sets (findings 475, 476, 477, 496; E-887 to E-891)

One rule for four defects of the triaged class: a method replaced silently, an answer that outlives what it rests on, a
wrong method where an ambiguity error is due. Written while the design documents are paused: the findings and the rule
choices are in the last two sections.

## 1. The rule, as a user reads it

Written before the code was changed.

**Which method comes first.** Two methods are compared argument by argument, as in plain Julia. Where neither argument
type is a trait, or has one in its union, nothing differs from plain Julia. Where one is or has:

1. A closed type comes before a trait. `f(::Real)` comes before `f(::Shape)`, whoever is a `Shape`.
2. A subtrait comes before its supertrait. Two traits that are not so related are unordered.
3. **A union is as specific as its least specific part:** it comes before a type only where every part does.
   - `f(::Union{RowTable, Circle})` and `f(::Shape)` are unordered, because `RowTable` and `Shape` are. A `Circle` that is
     a `Shape` is ambiguous there.
   - `f(::Union{Circle, Shape})` ranks as `f(::Shape)` does. So `f(::Real)` comes before `f(::Union{Int, Shape})`, as it
     comes before `f(::Shape)`.
4. An intersection is as specific as its most specific part: `All{X, Y}` comes before `X` and before `Y`.
5. Where two types rank the same, the narrower one as written comes first: `Shape` before `Union{Int, Shape}`.

**The same method.** Two definitions are one method, the later replacing the earlier, only where their signatures are the
same as written (the same types by their declared supertypes). `f(::Union{Shape, Circle})` and `f(::Shape)` are two methods,
and the second comes first, whether or not `Circle` is a `Shape`.

**When a membership comes or goes.**
- A *type* that joins or leaves a trait changes which methods apply to it. It never changes the order of two methods, and it
  never makes two methods one.
- A *trait* that joins or leaves a trait orders the methods at the two, or takes that order back, as if the methods had been
  defined after it.

**What follows:** wherever the order involves a trait it is transitive. So a chain of comparisons and a direct one agree, and
dispatch, an insertion, inference and compiled code can each ask in its own way.

# turn (E-1005): what must hold before the bounds engine becomes the default

Two engines answer "does this package pass the fully typed check": the present check (at stand-ins; the default) and the bounds engine (`TraitWorld/src/bounds.jl`, behind the preference `bounds_engine`). Stage `switch` (`../switch/README.md`) found what stands in the way. This stage takes it away. It does not switch and deletes nothing of the present check.

**Base:** julia `sites` 52cd2771f3, TraitWorld `switch` 60ffa2a, experiments a8c4cda50's parent on `main`; merged meanwhile: julia `next` 66b587267b, experiments `main` 938e67028. **Built:** @@HEADS@@

"Engine on": the preference `bounds_engine`, by the load path `../ne8b/prefs-on`. "base": the base of stage `switch` (julia 0b4faef7e2, TraitWorld 4e093c2), whose times the conditions name.

# Results

| Condition | Result | Logs |
|---|---|---|
@@RESULTS@@

# What was built, by part

**1. The library's load ends none of the compiler's code** (open issue 322, finding 1020). The library adds methods of the compiler's functions at its interpreter, and each ended the compiler's code that had been inferred on there being none. Stage `sites` stopped inference from following such a call at an unknown interpreter (`at_interp`). What it left were 3 reads: `closed_program` of a frame, and what `compile!` and its queue ask of the queue's interpreter. They are called through `at_interp` too. One question needs no interpreter any more: whether an image keeps plain machine code of an instance is asked of the code just made (`holds_plain_code`). No method moved into the compiler: list 3 of `switch` proposed 80 to 150 lines for it. Gate n351.

**2. An edit in a session costs what it changed** (finding 1026).
- *A verdict is asked where it is used,* once in a world: where a check asks for the package's pass, never at a load or at the check of another module (`decide!`).
- *First the questions, then the code.* A kept verdict holds the lookups, tests and intersections it rests on. After an edit those are asked first.
- *An answer that changes nothing ends no verdict* (`read_again!`). A package that sorts at an open element rests on what methods `isless` has, and each new type brings one. The frames that asked the changed question are read again, each alone. Where each says what it said, its callers read what they read before, and the verdict holds. Else the entry is checked again, and it alone.
- *What does not depend on the world is kept across worlds:* a fresh stand-in's number is its place's; what Julia infers at known arguments holds while its edges stand (`KNOWN`).
- *Once per question.* A verdict keeps each question once, in one walk of the code it rests on. Whether a type holds a stand-in is one walk in C (`jl_holds_standin`). A residual's text is made where a finding prints it.
- Gate n352. `again.jl`: random edits, each kept verdict against a check from nothing.

**3. Rule 5, with the engine on** (finding 584). A public function states its result; the refusal proposes the line. A constructor `T(…)` states it by its name where every reading of it returns a `T`; one that returns anything else needs it written. Gate n353. With it:
- *A result written on a definition with keywords or default values is every method's of it* (deviation T-167). Julia makes several methods of such a definition, and the result stood on one. `_stated` follows their code to the method with the body. The implicit declaration has the keywords. Gate n356.
- *The proposal can be written as it stands:* in brackets, `(f(x::T)::R) where {T}` (the short form without them is another program in Julia), with the variable no call binds left out, and only where the signature is one a declaration may have (rule 6).
- comp's packages and CSVCore's `Fields(::String)` have their results written.

**4. A method that is not public is no entry** (finding 1025). A call to it from outside its module is asked at the call, as the present check does. The check says of every method of a checked module whether it was read (`jl_set_method_checked(m, read)`); one that no entry reaches asks. `Strict.mtotal` raises `NotFullyTypedError`. Gate n354.

**5. Rule 10's judge after a definition is the engine's** (finding 1021): `read_meetings!` reads the method at the meeting as an entry at its own signature. Gate n355 makes the present check's four doors raise. `raise.sh` does the same to a copy of the library and runs the oracles `gates` and `lib` on it.
- *Julia's own code is read at an abstract type where its module is asked too.* The judge at a method of `LinearAlgebra` took that module for the package under check, whose methods are read at each struct they name: `convert(::Type{T}, m::AbstractMatrix) where {T<:SymTridiagonal}` read 61,652 frames in 45 s and did not end. It reads 830 now (gate n86).

**6. The oracles with the engine on.** The corpus oracle takes `../ne6/corpus.jl`, one process per row.
- *1027 explained: two runners, two checkouts of TraitTables.* The oracles set `TW_ROOT` to the stage's root, whose TraitTables says `@enforce_fully_typed @trait_module check = bounds` (658c5e6); the other run took the workspace's own checkout, which was then at 7b849fd, before that line. `check = bounds` puts a module in the mode only where the library has the engine. So with the engine a call that can only raise in TableCore's code is refused at TableCore's line, and without it it is counted as Base's. Both are right by rule 15; the gate expects each where it is due.
- *1028 repaired.* A refusal is a `PackageCheckError` with both engines, and names the method's variables in place of the stand-ins. The declared signature is asked before the entries of a checked module, so a result outside it is a `DeclarationError` with both.
- *A stand-in in a variable's bound* (julia 3b3b895df3). The compiler had a second walk of its own that did not look there, so a build ahead was asked at `ReinterpretArray{UInt64,1,S,A} where {A<:WithoutMissingVector{S,Vector{Opaque}}}` and did not end (comp's Numerics, `quantile`). There is one walk now.
- The generated programs of the gates state their results by the check's own proposals (`stated.jl`), so that a program written to be wrong in one way is refused for that alone.

# Mine

- **A constructor's arguments follow rule 6 though its result needs no words.** The alternative exempts it. Then a declaration made from it could name a type no declaration may.
- **A method whose result is what a function given to it returns is exempt from rule 5** (`roll(f::Callable{A,R}, v)::R`): no call's types bind `R`, so Julia refuses the written result at the definition. It is listed in the report under `exempt`. The alternative: a declared result may name such a variable, a promise the check proves. (Corpus rows CD11, CD12.)
- **An edit's answers are compared frame by frame, not entry by entry.** The alternative, one step coarser, checks an entry again whenever an answer differs: it is what `switch` had, and costs a sort's check for each new type with an `isless`.
- **Julia's own module, asked itself, is read as Julia's code is elsewhere.** The alternative, a limit on the frames, would make the verdict depend on the limit.
- **`go`, the program of the ode gates, is no public function,** so its call is asked as a build is. The one program whose set of boxes grows without end makes it public: the module's end takes it, a build refuses it.
- Gate n301's `half(x::T)::T where {T}` had been an `UndefVarError`, and tested nothing. Written as meant it is right: the contract's `convert` makes the wider result the member's. Its wrong twin asks for a `Float64`.
@@MORE@@

# What the deletion of the present check takes

@@DELETE@@

# How to run

`common.sh` sets the trees (`STAGE=base|switch|sites|rule|turn`, `ENGINE=on|off`, `TW2=<library>`, `DSET=<depot>`). `load.sh`, `load-sites.sh`, `infer.sh` (part 1); `edits.sh`, `sortedit.sh`, `kinds.sh`, `times2.sh`, `rows178.sh`, `prof.sh`, `again.jl` (part 2); `path.sh`, `comp.sh` (part 3); `raise.sh` (part 5); `sw.sh <kept|list|rows>` runs a script of `../switch` on these trees. The oracles: `cd wt/turn-root; ENGINE=on bash experiments/tools/oracles/oracles.sh wt/turn-julia turn-on gates lib corpus`.

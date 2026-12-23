# s550: the named-part report, and who may break a tie (findings 550 and 609; E-942, E-943, E-947; gates n244, n245)

Two things a user needs where the order of methods surprises: a message where a closed type that a method names loses its
calls, and the right to write the method that ends an ambiguity. Written while the design documents are paused: the findings
and the rule choices are in the last sections.

Heads: TraitWorld branch `s550`, fb7d288, on 0624bcd. Julia `next` 09a15b530a, not changed. "Without" below is 0624bcd.
`logs/dispatch-*.log` and `logs/fuzz357-*.log` ran on 183971c, an earlier head of the
stage: the two commits after it change types, precompile lines and where one filter is written, not what is said.

## 1. The named-part report (finding 550)

**The case.** `f(::Union{Int, Shape})` ranks as `f(::Shape)` does, so `f(::Number)` takes `f(1)`, though the union names `Int`.
The order is right (`../s475/README.md`; the review `writeup/reviews/2026-12-23-s475-order-rule.md`). The report says it:

    Warning: a type that a method names loses its calls to another method (traits §6.3):
      f(::Number) (a.jl:3) takes Int64 before f(::Union{Int64, Shape}) (a.jl:4), which names it; a method at f(::Int64) would decide it

Where the two methods are unordered, it says "is ambiguous with … at …" in place of "takes … before".

**When it is said:**

| What brings the case about | When | Under strict mode |
|---|---|---|
| a definition in `Main` or in a closed module | at once | `NamedPartError`; the method is not defined |
| definitions in a module that is still open | at the end of the outermost open module, so a deciding method written later in the module is seen | `NamedPartError`; the module (a package's build) fails |
| a membership, of a type or of a trait | at the membership, ordered pairs only: an ambiguity there has the runtime's report | `ImplementError`; the membership is taken back |
| two packages that did not see each other, or a membership from an image | after the load, once | logged as an error; both are loaded |

A package's own case is said by its build and not again at its loads. A case across two packages that is an ambiguity is left
to rule 17's report, which says it already.

**It needs no change to Julia.** The library has the hooks (before and after a definition, a module's end, an image's methods,
after a load) and asks the runtime's own order. The code: `src/namedparts.jl`.

### What it prints (E-942)

- **By shape** (`prog/shapes.jl`; `logs/shapes-with.log`, `logs/shapes-strict-with.log`): the review's list and the forms beside
  it, each as the review's §7 says, 0 rows not as expected, normal and strict.
- **By loads** (`prog/loads.jl`, `pkgs/NP*`; `logs/loads.log`, `logs/loads-strict.log`): each case once, in every order of loads.
- **The library, the ports, the forks, the four demonstrators' programs: nothing,** normal and strict (`logs/ports/`). They hold
  4 methods with a closed twin, all constructors with an optional argument (`Union{Nothing, SomeTrait}`): 1 in the fork of CSV
  (`ColumnDecision`), 3 in TraitDifferentialEquations. No other method meets their closed part.
  - So the ports say nothing about whether the message is useful, only that it is not in the way.
- **Random programs** say it often: `fuzz357`, whose methods are random unions, 3317 messages (`logs/fuzz357-with.log`);
  `dispatch` none (`logs/dispatch-with.log`). Neither changes an answer: no mismatch and no error, with and without the report.

### When it is silent though the call moves

1. **An arm that is an intersection:** `z(::AV)` beside `z(::Union{A1, All{AV,PP}})`. The case the review leaves out.
2. **The deciding method is deleted later** (`d1`): a deletion is not asked about.
3. **The closed twin does not come first either** (`x7`): then a method at the closed part would not decide it, or it is an
   ordinary ambiguity of the arguments.
4. **At the load of a package whose build said it.** Who installs a built image reads nothing.
5. **An ambiguity between two packages** has rule 17's words, which do not say that a union names the type.
6. A keyword method: said once, at its positional method.

An invariant parameter (`Vector{Union{Int,Shape}}`) is silent and no call moves there.

**One message too many,** as the review names it: `n(::Union{Nothing,Missing})` beside `n(::Union{Nothing,Shape})`. Kept.

## 2. What it costs (E-943)

User instructions, 10^9, the least of five runs (`cost.sh`; `logs/cost.log`). Both parts of the stage are in "with".

| | without | with | |
|---|---|---|---|
| `using TraitWorld` | 1.664 | 1.678 | +0.9 % |
| the four demonstrators' packages | 5.312 | 5.408 | **+1.8 %** |
| the table program | 2.794 | 2.814 | +0.7 % |
| 300 plain definitions (`plain 300`) | 5.886 | 5.922 | +0.6 % |
| 300 functions with the closed method written (`closed 300`) | 6.612 | 6.279 | -5.0 % |
| 300 functions with a twin (`twins 300`) | 7.124 | 6.822 | -4.2 % |
| 300 memberships (`member 300`) | 34.68 | 35.62 | **+2.7 %**; the runs of one build differ by 2.0 to 2.5 %, and two earlier heads gave +1.5 and +1.9 % |

The two falls are not explained: they are at definitions at traits, and I did not look for their cause.

**At a membership** the report walks the methods at the trait and at the traits it joins, once more after the runtime's own walk
for ambiguities: about 3 M instructions of 100 M per membership, at a trait with 20 such methods. I did not split it further.

**Where the 1.8 % at the demonstrators' load goes** (`ablate.sh`; `logs/ablate.log`: a copy of the library with parts left out;
5.404 with all, 5.312 without the stage; about 7000 methods and the memberships of all the packages):

- the hook after a load, 47 M: 23 M of it the memberships that images bring (asked against the methods with a twin), the rest
  the images' methods asked once;
- the walk over each image's methods, 45 M, which feeds that hook and finds a tie broken twice (part 2). The two together 75 M,
  since the hook has less to ask without the walk;
- 17 M remain with both left out: the larger image of the library.

It is work per method and per membership of an image, not a compilation at the load. It was 3.7 % (a run whose log was not kept) before four changes: a loop
in place of a closure compiled at each load, functions asked once, constructors by their type, three instances that were compiled
at the load. The forks' load compiles the same 8 instances with and without the stage (`n75.sh`; `logs/n75-*.log`). What would remove most of the rest:
the image keeping that its own methods hold no twin, so that a load asks only across packages. Not done.

## 3. Who may break a tie (finding 609, E-947)

**The rule, as a user reads it:** a method that takes only calls that were ambiguous before it is no pirate, whoever defines it.
It changes no call that worked.

**"Only", exactly** (`_only_ambiguous`, `src/ownership.jl`). In the world before the definition, for the method's signature `s`:

1. two methods `a` and `b` of the function each take all of `s`, and neither comes before the other;
2. no third method that meets `s` comes before both, unless it also comes before `s` (then it keeps its calls).

- A wider signature is judged as before: one that takes a call that worked, or a call that no method took.
- It is one pair for all of `s`. A signature whose parts are tied by different pairs is refused: undecided, as the task asks.
- An owner-only function is left out: its calls are settled at any signature (facts §1), so nobody but its owner adds to it.
- A package that writes its own method again is judged as it was the first time.

**It is asked wherever a pirate is refused or reported:** `@enforce_fully_typed` and `no_pirates`, strict mode, the report of code
ended by a pirate, `@declare`'s owner check, a package's check.

**Checked against every call** (`prog/tiefuzz.jl`; `logs/tiefuzz-*-with.log`): 6000 random functions over two arguments, one more
method each. Of the 1164 that the test lets pass, 0 changed a call that worked or gave an answer to a call without a method. 15
were refused though every call they take was ambiguous (the undecided case). By hand: `prog/tie.jl` (`logs/tie-with.log`,
`logs/tie-strict-with.log`), 0 rows not as expected.

### Does the lemma still hold

Lemma O (facts §1) says that only a stakeholder or a pirate can change a fact. **As written it does not hold any more; amended, it
does:** *only a stakeholder, a pirate, or a method that breaks a tie can change a fact, and the last changes only a fact whose
answer is "ambiguous".*

- **G1 holds.** "Ambiguous" is recorded as an edge, so code compiled with it is compiled again when the tie is broken. Run in
  both orders, from images: `logs/tieloads.log`.
- **G2 needs the same words:** code compiled with "ambiguous" for a call can be ended by a third package. That code raised at that
  call. Code without such a call is ended by whom it was before.
- **A fully typed package's verdict is safe:** its check refuses an ambiguous call, so no kept verdict rests on one.
- **The runtime has no pirate rule of its own.** It records what a definition ended and the library judges it. So nothing changes
  in Julia.

### The order of loads (`prog/tieloads.jl`, `pkgs/TB*`; gate n245)

`TBDiag` and `TBSparse` tie at `mul(::DiagA, ::SparseB)`; `TBGlue1` and `TBGlue2` break it, differently.

| Loads | What happens |
|---|---|
| `TBGlue1` alone, which brings the two | loads; the tie is not reported; the call answers |
| the two, the call, then `TBGlue1` | the tie is reported at the second load; after `TBGlue1` the call answers; no pirate is reported |
| `TBGlue1`, then an image compiled with the tie | the image loads, its code is compiled again; no pirate is reported |
| `TBGlue1` and `TBGlue2` | the later one is in force, as today. It was silent; now a warning names both methods and says that the answer depends on the order of the loads |
| the same, strict mode | the later one is refused where compiled code rests on the first; else as above |
| a third package's method built where only one of the two was loaded (`TBEarly`) | no tie in its world: a pirate, as before |

In a session, a second package's method at the same signature takes a call that works by then: it is a pirate, as before.

### The words of the ambiguity report

Rule 17's last sentence says where the method may be written:

> Any module that loads both may define that method, a script or a package of your own: it takes only calls that are ambiguous
> without it, so it is no pirate's (traits §12.2).

Where the rule does not cover the signature: "The owner of the function, or of a type in the signature, can define that method."
While a package is built, the report waits for the package's end, so the package that breaks the tie builds without it. The first
`using` that also builds that package still shows the tie once (`logs/tieloads.log`, "the build of TBGlue1"); later sessions are
quiet. I did not look for the cause.

## 4. What was checked

- The library's tests, `test/named_parts.jl` and `test/ties.jl` with them. Gates n244 and n245 pass; both fail on 0624bcd
  (`logs/n244-*.log`, `logs/n245-*.log`).
- The earlier reviews' random programs, with and without: `dispatch` 640 trials, the same rows; `fuzz357` 16 processes, 0
  mismatches in either (its trials are bounded by time: with the report's messages it runs fewer).
- The full oracles and the four trimmed builds: §7.

Not checked:

- a package outside the ports, so no code whose author did not know the rule;
- the cost of a session that defines many methods at unions in a hot loop of definitions, beyond `twins 300`;
- threads: two loads at once (the twins' table has a lock; the rest runs in the load's own lock);
- precompilation of packages in parallel beyond what the ports do.

## 5. Findings

- **550, 609:** closed.
- **597** (older): `_method_in_table` (`src/declared.jl`) says that a method is gone where another method covers it by a
  membership, since it asks a lookup and not the table. Its callers then skip a method that is there. Seen while building the
  report, which has its own test (`_live`). No wrong result looked for.
- **598:** the runtime's warning at a membership that makes two methods ambiguous names the method to write, not who may write
  it: the third package reads it and does not learn that it may (part 2). It is a string in Julia (`src/gf.c`, `src/datatype.c`).
- **599** (the scan's, no defect): the φ-type scan (E-615) calls a φ "wider" where a loop carries a value that a branch has
  tested: `none = isempty(x)` with `x::Any`, then `none && continue`. After the branch the value is a `Bool`, and the scan's tests
  of a value do not count a branch. Seen at three places of this stage's code, whose flags are now typed.
- Older, seen again: strict mode refuses four memberships of the fork of CSV at its load beside DataFrames
  (`logs/ports/forks-strict.log`), as pirates' memberships. Not of this stage.

## 6. Rule choices (mine)

1. In a module still open, the report waits for the module's end. The review's §7 says "at a method's definition".
2. At a membership, only ordered pairs; the ambiguous ones have the runtime's report.
3. A variable bounded by a trait counts as a trait's arm (`Union{Nothing, T} where T<:Shape`).
4. Under strict mode a case between two loaded packages is logged as an error and both are loaded, as for rule 17.
5. The tie rule leaves owner-only functions out, and refuses what one pair does not decide.
6. Two packages that break one tie: the later's is in force, as before, and it is said. This covers every replacement of another
   package's method by a non-owner at a load, not only at a tie, for the functions rule 17's report covers (those with a method at
   a trait or in a module in a fully typed mode).
7. A non-owner still may not write the method for a named part that is *ordered* (part 1): that call works, and the method would
   change it. The report's "would decide it" is then for the owner of the function or of the type.
8. Deleting such a method under strict mode is judged as before.

## 7. The oracles

`../oracle-runs/s550/verdicts.txt`, on julia 09a15b530a, TraitWorld fb7d288, experiments e1c7382b; one job each, side by side.
**Only known failures,** and in every oracle the same items as in the run of b5s1's merge (`../oracle-runs/merge-b5s1-m1`):

- corpus 259 of 317, 58 known; gates 237 pass, 1 known (n75); the library's files 27 pass, 1 known (309); suites 2 known; Base 2
  known; the φ scan 4 known; the record 755 known; the check of GC roots passes.
- The four trimmed builds (`../oracle-runs/s550-mb`): 0 errors, outputs and PNGs equal to a session's. The builds of table and plot
  were stopped once and run again: both hung on one node in the file system (`cxiWaitEventWait`, no processor time used). The line
  `mbuilds: not finished` in `verdicts.txt` is of the run that does not hold them.

An earlier round, on 183971c, found two faults of the stage: the image hook's instance had left the deep class (gate n36), and
three φs the scan counts (finding 599). Gate n75, known to fail from a worktree, hid a third: the load compiled three instances of
the report (`n75.sh`). All are fixed in the head above.

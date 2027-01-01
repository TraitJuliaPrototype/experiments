import Formal.Options
/-!
# Option C, with a membership that covers a union where its methods do (E-1033)

The unions note, §9. C repaired binds a membership's variable to one type, so `Vec{T}` leaves each trait at `Union{M,S}`. Here
the membership takes a union where the member's methods take it: `World.decide` in `Formal/Check.lean`.
-/
namespace TraitBound
open Known

/-- **C with the rule for families:** decided where the membership is stated. -/
def Cf : Rule := { C' with memberOneType := .annotated, families := .stated }
/-- The same, and every membership is decided again at each later definition. -/
def Cg : Rule := { Cf with families := .again }
/-- **C, where a method needs it:** a checked method's variable is one type only where its own check fails with the variable open. -/
def Ci : Rule := { Cf with oneType := .annotated, inferred := .always, keepOpen := true }
/-- The same for the methods in an `@implement`'s block alone; any other named variable is one type. -/
def Ck : Rule := { Ci with inferred := .inBlocks }

end TraitBound

namespace TraitBound.Known
open TraitBound

/-- The same definition by plain code. -/
def plainly : Item → Item
  | .method m => .method { m with plain := true }
  | i => i
def fam (trait : String) (bound : Ty := .any) : Item := .implement { trait, member := vec T, vars := [{ name := "T", bound }] }
/-- `both(v::Vec{T})::Any where {T} = e` -/
def bothAt (t : Ty) (vars : List Var) (e : Ex) (plain := false) : Item := .method { fn := "both", vars, params := [("v", t)], body := e, plain }
def one (bound : Ty := .any) : List Var := [{ name := "T", bound }]
def colTrait : Item := .trait "Col" [("both", [Self], .any)]

/-! ## The wrong programs with a family stay wrong nowhere, and a family of plain methods covers the union -/

def familyWrong : List (List Item × String × List Val) := [(col ++ [usetwo], "usetwo", [mixed]), (forgotten, "through", [mixed]), (ann, "ann", [mixed])]
#guard (wrong ++ [(handon, "handon", [mixed])]).all fun (p, fn, args) => [Cf, Cg].all fun r => !against r (base ++ p) fn args 100
#guard familyWrong.all fun (p, fn, args) => [Cf, Cg].all fun r => fate r p fn args == .noSuchMethod || fate r p fn args == .right
/-- `Col` with a plain method, as Base's `iterate` is. -/
def plainCol : List Item := [colTrait, bothAt (vec T) one (v "a") (plain := true), fam "Col"]
#guard [Cf, Cg].all fun r => fate r (plainCol ++ [usetwo]) "usetwo" [mixed] == .right
#guard fate C' (plainCol ++ [usetwo]) "usetwo" [mixed] == .noSuchMethod
/-- A checked method whose variable has no name takes a union too. -/
def openCol : List Item := [colTrait, bothAt (vec (.var "_1")) [{ name := "_1", named := false }] (v "a"), fam "Col"]
#guard [Cf, Cg].all fun r => fate r (openCol ++ [usetwo]) "usetwo" [mixed] == .right

/-! ## When, and with what -/

def both (p : List Item) (fn : String) (args : List Val) (x : Fate) : Bool := [Cf, Cg].all fun r => fate r p fn args == x
def checkedBoth : Item := bothAt (vec T) one (f "same1" [v "a", v "b"])
def checkedFirst : Item := bothAt (vec T) one (v "a")
def plainFirst : Item := bothAt (vec T) one (v "a") (plain := true)
def uses : Item := .method { fn := "usevec", params := [("v", vec U)], body := f "usetwo" [.arg "v"] }

-- The signature decides, not the body: a checked `both(v::Vec{T}) = v.a` needs no two values of one type, and still is one type's.
#guard both [colTrait, checkedFirst, fam "Col", usetwo] "usetwo" [mixed] .noSuchMethod
-- **Before its methods** a membership is refused, as under every option: there is nothing that serves it.
#guard [C', Cf, Cg].all fun r => refused [colTrait, fam "Col", plainFirst] r
-- **A later and narrower method takes no union away.** Checked: it is not taken at the union, and the plain one still is, written the same too.
#guard [one, one (.con "Adds")].all fun vs => both (plainCol ++ [same1, usetwo, uses, bothAt (vec T) vs (f "same1" [v "a", v "b"])]) "usevec" [mixed] .right
-- At the union itself: it is a method of its own, and its own check has read it there.
#guard both (plainCol ++ [usetwo, uses, bothAt (vec U) [] (v "b")]) "usevec" [mixed] .right
-- **A later and wider method:** decided where it is stated, the family stays one type's; decided again, it takes the union from then on.
def wider : List Item := [same1, colTrait, checkedBoth, fam "Col", usetwo, bothAt (vec T) one (v "a") (plain := true)]
#guard fate Cf wider "usetwo" [mixed] == .noSuchMethod && fate Cg wider "usetwo" [mixed] == .right
-- The author need not wait for that: a second membership, for the union, beside the method that takes it.
#guard both [same1, colTrait, checkedBoth, fam "Col", usetwo, bothAt (vec U) [] (v "a"), .implement { trait := "Col", member := vec U }] "usetwo" [mixed] .right

/-! **One type has to be part of the signature.** If a checked `both(v::Vec{T})` took the place of the plain one that is written the
same, as an equal signature does, the union's method would be gone. Then neither moment is right: decided once, `Vec{U}` is a
member without a method; decided again, it leaves the trait, and `usevec`, which was checked, finds no `usetwo`. -/
def replacedByWriting (r : Rule) : Option End :=
  match load r (base ++ [same1] ++ plainCol ++ [usetwo, uses]) with
  | .error _ => none
  | .ok w =>
    let w := ({ w with methods := w.methods.filter fun m => !(m.fn == "both" && m.plain) } : World).add checkedBoth
    some ((if r.families == .again then w.decideAll else w).call 100 "usevec" [mixed])
#guard replacedByWriting Cf == some (.noMethod "both" [vec U])
#guard replacedByWriting Cg == some (.noMethod "usetwo" [vec U])

/-! **Two operations:** every one of them has to take the union. -/
def col2 (p q : Bool) : List Item := [.trait "Col" [("both", [Self], .any), ("other", [Self], .any)], bothAt (vec T) one (v "a") p,
  .method { fn := "other", vars := one, params := [("v", vec T)], body := v "b", plain := q }, fam "Col", usetwo]
#guard both (col2 true true) "usetwo" [mixed] .right
#guard both (col2 true false) "usetwo" [mixed] .noSuchMethod && both (col2 true false) "usetwo" [pair M m m] .right

/-! **Two variables:** each for itself, in the order written. `size(d::Pr{K,V})` with `K` named and `V` open, as a `Dict` whose keys
are of one type and whose values may be missing. -/
def pr (k w : Ty) : Ty := .app "Pr" [k, w]
def KV : List Var := [{ name := "K" }, { name := "V" }]
def prs (ms : List Item) : List Item := [.struct "Pr" ["K", "V"] [("k", .var "K"), ("w", .var "V")], .trait "Sized" [("size", [Self], int)]] ++ ms ++
  [.implement { trait := "Sized", member := pr (.var "K") (.var "V"), vars := KV }, .method { fn := "usesize", params := [("d", .con "Sized")], result := int, body := f "size" [.arg "d"] }]
def sizeAt (k w : Ty) (vars : List Var) (plain := false) : Item := .method { fn := "size", vars, params := [("d", pr k w)], result := int, body := .new int [], plain }
def anyV : Var := { name := "_1", named := false }
def pv (k w : Ty) : Val := .obj (pr k w) [m, m]
#guard both (prs [sizeAt (.var "K") (.var "V") KV (plain := true)]) "usesize" [pv U U] .right
#guard both (prs [sizeAt (.var "K") (.var "_1") [{ name := "K" }, anyV]]) "usesize" [pv M U] .right
#guard both (prs [sizeAt (.var "K") (.var "_1") [{ name := "K" }, anyV]]) "usesize" [pv U M] .noSuchMethod
-- One method opens `K` and the other `V`, and none both: the first that is written is opened, and `V` stays one type.
def crossed : List Item := prs [sizeAt (.var "_1") (.var "V") [anyV, { name := "V" }], sizeAt (.var "K") (.var "_1") [{ name := "K" }, anyV], sizeAt (.var "K") (.var "V") KV]
#guard both crossed "usesize" [pv U M] .right && both crossed "usesize" [pv M U] .noSuchMethod && both crossed "usesize" [pv U U] .noSuchMethod

/-! **A supertrait:** joining `Sub <: Col` joins `Col`, and its operations have to take the union too. -/
def sup (r : Rule) (p q : Bool) (fn : String) : Option End :=
  match load r (base ++ [colTrait, .trait "Sub" [("other", [Self], .any)]]) with
  | .error _ => none
  | .ok w =>
    let w : World := { w with types := w.types.map fun d => if d.name == "Sub" then { d with super := .con "Col" } else d }
    match load.go w [] [bothAt (vec T) one (v "a") p, .method { fn := "other", vars := one, params := [("v", vec T)], body := v "b", plain := q }, fam "Sub", usetwo,
        .method { fn := "usesub", params := [("c", .con "Sub")], body := f "both" [.arg "c"] }] with
    | .error _ => none
    | .ok w => some (w.call 100 fn [mixed])
#guard [Cf, Cg].all fun r => ["usetwo", "usesub"].all fun fn => sup r true true fn == some (.value m)
-- the supertrait's operation is one type's, or the trait's own is: the vector leaves both traits at the union
#guard [Cf, Cg].all fun r => ["usetwo", "usesub"].all fun fn => [(true, false), (false, true)].all fun (p, q) => sup r p q fn == some (.noMethod fn [vec U])

/-! ## The methods' order under C

The mark for one type must not count in the order of two methods, but where they are written the same. By sets, `g(v::Vec{T})`, all
types and one at a time, and `g(v::Vec{<:Adds})` would each hold a call that the other does not take, and both fit a `Vec{M}`.
-/
def ordered : List Item := [.method { fn := "g", vars := one, params := [("v", vec T)], body := v "a" }, .method { fn := "callg2", vars := one, params := [("v", vec T)], body := f "g" [.arg "v"] },
  .method { fn := "g", vars := [{ name := "_1", bound := .con "Adds", named := false }], params := [("v", vec (.var "_1"))], body := v "b" }]
#guard both ordered "callg2" [pair M m m] .right

/-! **A joint method that is one type's settles no ambiguity at a union.** Two methods of `k` overlap at two vectors, and a third one
covers what both take. Under each form of C it is not taken at the union, and there the two are left: ambiguous, a `MethodError` in
Julia, in a caller that passes its check and is right today. Not "no method", so S4 does not see it. -/
def joint : List Item := [same1, .method { fn := "k", vars := [anyV], params := [("v", vec (.var "_1")), ("y", .any)], body := .arg "y" },
  .method { fn := "k", vars := [anyV], params := [("v", .any), ("y", vec (.var "_1"))], body := .arg "v" },
  .method { fn := "k", vars := [{ name := "T" }, { name := "R" }], params := [("v", vec T), ("y", vec (.var "R"))], body := f "same1" [v "a", v "b"] },
  .method { fn := "callk", params := [("v", vec U), ("y", .any)], body := f "k" [.arg "v", .arg "y"] }]
def atUnion : List Val := [pair U m m, pair U m m]
#guard [A, B'].all fun r => run joint "callk" atUnion r == some (.value m)
#guard [C', Cf, Cg, Ck, Ci].all fun r => run joint "callk" atUnion r == some (.tied "k" [vec U, vec U])

/-! ## A checked method that the library's own ports write: `Column{T} Vector{T}`

TraitTables states `@implement Column{T} Vector{T} where {T} begin nrows(c) = length(c); cell(c, i) = c[i] end` in a checked module.
Nobody wrote a variable there, and no cell is compared with another. By the signature alone the family is one type's, and a column
with a missing cell is no `Column`. Read with the variable open, both methods pass. -/
def getfirst : Item := .method { fn := "getfirst", vars := one, params := [("v", vec T)], result := T, body := v "a", plain := true }   -- Base's `getindex`
def column (block : Bool) (e : Ex) : List Item := [same1, getfirst, .trait "Column" [("cell", [Self], .any)],
  .method { fn := "cell", vars := one, params := [("v", vec T)], result := T, body := e, inBlock := block }, fam "Column",
  .method { fn := "usecol", params := [("c", .con "Column")], body := f "cell" [.arg "c"] }]
def firstCell : Ex := f "getfirst" [.arg "v"]
#guard [Cf, Cg].all fun r => fate r (column true firstCell) "usecol" [mixed] == .noSuchMethod
#guard [Ck, Ci].all fun r => fate r (column true firstCell) "usecol" [mixed] == .right
#guard fate Ck (column false firstCell) "usecol" [mixed] == .noSuchMethod && fate Ci (column false firstCell) "usecol" [mixed] == .right
-- a method that puts two cells in one place stays one type's, in a block too
#guard [Cf, Cg, Ck, Ci].all fun r => fate r (column true (f "same1" [v "a", v "b"])) "usecol" [mixed] == .noSuchMethod && fate r (column true (f "same1" [v "a", v "b"])) "usecol" [pair M m m] == .right
-- a second membership for the union does not help below a supertrait whose own methods are one type's (TraitCSV's `CSVColumn{Option{T}} <: Column`)
#guard refused [colTrait, checkedFirst, fam "Col", .implement { trait := "Col", member := vec U }] Cf
#guard [Ck, Ci].all fun r => (wrong ++ [(handon, "handon", [mixed])]).all fun (p, fn, args) => !against r (base ++ p) fn args 100

/-! **What `Ci` takes that C does not,** and what it costs. -/
#guard [([say], "say"), ([first1], "first1"), (handon, "handon"), ([same1, .method { fn := "same3", vars := one, params := [("v", vec T)], result := vec T, body := .arg "v" }], "same3")].all fun (p, fn) => fate Ci p fn [mixed] == .right
#guard fate Ci [add] "add" [mixed] == .noSuchMethod && fate Ci [same1, two] "two" [mixed] == .noSuchMethod
-- the author's annotation still holds a method to one type
#guard fate Ci [.method { fn := "first2", vars := [{ name := "T", one := true }], params := [("v", vec T)], result := T, body := v "a" }] "first2" [mixed] == .noSuchMethod
-- The price: what a method takes follows from its body. A later method of the same signature that needs one type does not replace the
-- first one at a union: `callg` is still right, and it still runs the old body there, as with a narrower method under every option of C.
def redefined : List Item := narrowerLater.take 2 ++ [same1, .method { fn := "g", vars := one, params := [("v", vec T)], result := T, body := f "same1" [v "b", v "a"] }]
#guard match load Ci (base ++ redefined) with | .ok w => w.call 100 "callg" [m, s] == .value m | _ => false
#guard fate C' (narrowerLater.take 2) "callg" [m, s] == .refused      -- C asks for the change at once: `g` takes no union

/-! ## A later method at a trait

Not about unions, and wrong under every option until now: the model judged `keep(x::Adds)::M` against `keep(x::T)::T` at the trait
itself, found `M` within `Adds`, and took it. `pairit(S())` then made `Vec(M(), S())`. The two meet at a type below the trait
(`World.meetings`). The build refuses it where `keep` is exported, and takes it where it is not (`build/families.jl`). -/
def keep : List Item := [.method { fn := "keep", vars := one, params := [("x", T)], result := T, body := .arg "x" },
  .method { fn := "pairit", vars := one, params := [("x", T)], result := vec T, body := f "Vec" [f "keep" [.arg "x"], .arg "x"] }]
#guard [A, B', Cu, C', D', Cf, Cg].all fun r => fate r keep "pairit" [s] == .right && refused (keep ++ [.method { fn := "keep", params := [("x", .con "Adds")], result := M, body := .new M [] }]) r

/-! ## A later method at `Any` itself

`g(x::T, y::T)::T`, `f(x::T)::T = g(x, x)`, then `g(v::Vec{T}, x::T)::T = v.b`. At `x = Vec{Any}(Vec(M(), S()), M())` Julia takes the later one,
with `T` = `Any`, and it gives an `M`. Under C its `T` is one type, so the first one is taken. Under C by need its `T` is open, and the two
results have to be compared at `Any` too (E-1031, the search with both stages' rules). -/
def atAny : List Item := [same1, .method { fn := "f", vars := one, params := [("x", T)], result := T, body := f "same1" [.arg "x", .arg "x"] },
  .method { fn := "same1", vars := one, params := [("v", vec T), ("x", T)], result := T, body := v "b" }]
def holdsAny : Val := .obj (vec .any) [mixed, m]
#guard [C', Cf, Cg].all fun r => fate r atAny "f" [holdsAny] == .right
#guard [Ck, Ci].all fun r => fate r (atAny.take 2) "f" [holdsAny] == .right
#guard refused atAny Ci && fate Ck atAny "f" [holdsAny] == .right      -- `Ck` opens the methods in a block alone

end TraitBound.Known

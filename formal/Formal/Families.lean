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

/-! ## A later method at a trait

Not about unions, and wrong under every option until now: the model judged `keep(x::Adds)::M` against `keep(x::T)::T` at the trait
itself, found `M` within `Adds`, and took it. `pairit(S())` then made `Vec(M(), S())`. The two meet at a type below the trait
(`World.meetings`). The build refuses it where `keep` is exported, and takes it where it is not (`build/families.jl`). -/
def keep : List Item := [.method { fn := "keep", vars := one, params := [("x", T)], result := T, body := .arg "x" },
  .method { fn := "pairit", vars := one, params := [("x", T)], result := vec T, body := f "Vec" [f "keep" [.arg "x"], .arg "x"] }]
#guard [A, B', Cu, C', D', Cf, Cg].all fun r => fate r keep "pairit" [s] == .right && refused (keep ++ [.method { fn := "keep", params := [("x", .con "Adds")], result := M, body := .new M [] }]) r

end TraitBound.Known

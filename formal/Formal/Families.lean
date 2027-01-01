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

end TraitBound.Known

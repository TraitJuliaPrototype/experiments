import Formal.Known
namespace TraitBound.Known
open TraitBound

/-- How a program and its call fare under a rule. -/
inductive Fate where
  /-- a definition is refused, or the method does not apply at the call: the caller sees it at the call -/
  | refused | noSuchMethod | lineRefused | right | lacksMethod | other
deriving Repr, BEq

def fate (rule : Rule) (items : List Item) (fn : String) (args : List Val) : Fate :=
  match load rule (base ++ items) with
  | .error _ => .refused
  | .ok w => match w.pick fn (args.map Val.type) with
    | .one m σ => if !w.standsFor m args then .lineRefused else match w.runMethod 100 m σ.types args with
      | .value _ => .right | .noMethod .. => .lacksMethod | _ => .other
    | _ => .noSuchMethod

def cases : List (String × List Item × String × List Val) := [
  ("1118 add", [add], "add", [mixed]), ("1118 two", [same1, two], "two", [mixed]), ("1181 usetwo", col ++ [usetwo], "usetwo", [mixed]),
  ("1206 anon", [anon], "anon", [mixed]), ("1182 nar", [toint, nar], "nar", [box "Adds" m]),
  ("1184 ps", [pk, ps], "ps", [pair (.box "Splits") (box "Splits" m) (box "Splits" m)]), ("cplus", [cplus], "cplus", [box "Adds" m]),
  ("add caller", [add, caller "add" (vec U)], "caller", [mixed]), ("use caller", col ++ [usetwo, caller "usetwo" (vec U)], "caller", [mixed]),
  ("R add M", [add], "add", [pair M m m]), ("R two M", [same1, two], "two", [pair M m m]), ("R two U equal", [same1, two], "two", [pair U m m]), ("R usetwo M", col ++ [usetwo], "usetwo", [pair M m m]),
  ("R anon M", [anon], "anon", [pair M m m]), ("R nar M", [toint, nar], "nar", [m]), ("R nar mixed", [toint, nar], "nar", [mixed]), ("R ps M", [pk, ps], "ps", [pair M m m]),
  ("R say mixed", [say], "say", [mixed]), ("R say boxes", [say], "say", [pair (.box "Speaks") (box "Speaks" m) (box "Speaks" s)]), ("R sayanon mixed", [sayanon], "sayanon", [mixed]),
  ("R nsp box", [nsp], "nsp", [box "Speaks" s]), ("R first1 mixed", [first1], "first1", [mixed]), ("R dup", [dup], "dup", [m]), ("R ag box", [ag], "ag", [box "Again" m]),
  ("R held add", held ++ [add], "add", [heldPair]), ("R later add", [add] ++ later, "add", [pair (.con "Ft") ft ft])]

end TraitBound.Known

namespace TraitBound
open Known

/-- Does this program and call show that S4 is false under the rule? -/
def against (rule : Rule) (program : List Item) (fn : String) (args : List Val) (n : Nat) : Bool :=
  match load rule program with
  | .error _ => false
  | .ok w => match w.pick fn (args.map Val.type) with
    | .one m σ => args.all (w.canMake n) && w.standsFor m args && (w.runMethod n m σ.types args).lacksMethod
    | _ => false

theorem refutes {rule program fn args n} (h : against rule program fn args n = true) : ¬ S4 rule := by
  intro s4
  unfold against at h
  split at h
  · contradiction
  · rename_i w hw
    split at h
    · rename_i m σ hp
      simp only [Bool.and_eq_true] at h
      have := s4 program w fn args m σ n hw h.1.1 hp h.1.2
      rw [this] at h
      exact absurd h.2 (by decide)
    · contradiction

/-! Each program below was run on the build too, in `build/known.jl` or `build/found.jl`. -/

/-- **S4 is false under A,** today's rule: 1118. -/
theorem A_fails : ¬ S4 A := refutes (program := base ++ [add]) (fn := "add") (args := [mixed]) (n := 100) (by decide +kernel)
/-- **S4 is false under B:** a box at an operation with the plain result `Self`. -/
theorem B_fails_box : ¬ S4 B := refutes (program := base ++ selfres) (fn := "selfres") (args := [box "Again" m]) (n := 100) (by decide +kernel)
/-- **S4 is false under B:** a narrower method that comes later. -/
theorem B_fails_later : ¬ S4 B := refutes (program := base ++ narrowerLater) (fn := "callg") (args := [m, s]) (n := 100) (by decide +kernel)
/-- **S4 is false under B:** a value's type forgotten at a field typed `Any`. -/
theorem B_fails_any : ¬ S4 B := refutes (program := base ++ forgotten) (fn := "through") (args := [mixed]) (n := 100) (by decide +kernel)
/-- **S4 is false under C:** 1206, a variable without a name. -/
theorem C_fails : ¬ S4 C := refutes (program := base ++ [anon]) (fn := "anon") (args := [mixed]) (n := 100) (by decide +kernel)
/-- **S4 is false under C,** by a program that is right today: `same2` no longer applies at the union, and `handon` still passes. -/
theorem C_fails_right_today : ¬ S4 C := refutes (program := base ++ handon) (fn := "handon") (args := [mixed]) (n := 100) (by decide +kernel)
/-- **S4 is false under C:** 1182, a box. -/
theorem C_fails_box : ¬ S4 C := refutes (program := base ++ [cplus]) (fn := "cplus") (args := [box "Adds" m]) (n := 100) (by decide +kernel)
/-- **S4 is false under D:** 1181, a trait with `Self` alone. -/
theorem D_fails_alone : ¬ S4 D := refutes (program := base ++ col ++ [usetwo]) (fn := "usetwo") (args := [mixed]) (n := 100) (by decide +kernel)
/-- **S4 is false under D:** the annotation, and a union one level down. -/
theorem D_fails_annotated : ¬ S4 D := refutes (program := base ++ ann) (fn := "ann") (args := [mixed]) (n := 100) (by decide +kernel)

/-! The repaired options take none of these, and take the same methods at one type. -/
def wrong : List (List Item × String × List Val) := [([add], "add", [mixed]), ([same1, two], "two", [mixed]), (col ++ [usetwo], "usetwo", [mixed]), ([anon], "anon", [mixed]),
  ([pk, ps], "ps", [pair (.box "Splits") (box "Splits" m) (box "Splits" m)]), ([cplus], "cplus", [box "Adds" m]),
  (narrowerLater, "callg", [m, s]), (forgotten, "through", [mixed]), (ann, "ann", [mixed])]
#guard wrong.all fun (p, fn, args) => [B', C', D'].all fun r => !against r (base ++ p) fn args 100
#guard [A, B, C, D, B', C', D'].all fun r => [([add], "add"), ([same1, two], "two"), (col ++ [usetwo], "usetwo"), ([pk, ps], "ps"), (ann, "ann")].all fun (p, fn) => fate r p fn [pair M m m] == .right
#guard [B', C', D'].all fun r => fate r selfres "selfres" [box "Again" m] == .right     -- the operation gives a box again

/-! No part of a repair can be left out: each of these has a counterexample above. -/
def fails (r : Rule) (p : List Item) (fn : String) (args : List Val) : Bool := against r (base ++ p) fn args 100
#guard fails { B' with rejudge := false } narrowerLater "callg" [m, s]
#guard fails { B' with entering := .oneType } forgotten "through" [mixed]
#guard fails { B' with boxesAgain := false } selfres "selfres" [box "Again" m]
#guard fails { C' with openUnnamed := false } [anon] "anon" [mixed]
#guard fails { C' with openUnnamed := false } handon "handon" [mixed]
#guard fails { C' with memberOneType := .nobody } (col ++ [usetwo]) "usetwo" [mixed]
#guard fails { C' with boxIsMember := true } [cplus] "cplus" [box "Adds" m]
#guard fails { C' with boxesAgain := false } selfres "selfres" [box "Again" m]
#guard fails { D' with deep := false } ann "ann" [mixed]
#guard fails { D' with entering := .oneType } forgotten "through" [mixed]
#guard fails { D' with boxesAgain := false } selfres "selfres" [box "Again" m]
#guard fails { D' with rejudge := false } narrowerLater "callg" [m, s]
/-- C repaired the other way: an unnamed variable is one type too. It takes none of the wrong ones either. -/
def Cu : Rule := { C' with oneType := .all, memberOneType := .all, openUnnamed := false }
#guard (wrong ++ [(handon, "handon", [mixed])]).all fun (p, fn, args) => !fails Cu p fn args && !fails C' p fn args
#guard fate Cu [sayanon] "sayanon" [mixed] != .right && fate Cu [anon] "anon" [pair M m m] == .right      -- and refuses the column, not the definition
/-! And what the repairs cost: right today, and not taken. -/
#guard [B', C', D'].all fun r => fate r [same1, two] "two" [pair U m m] != .right          -- a union whose two values happen to agree: all three
#guard fate B' [say] "say" [mixed] == .right && fate C' [say] "say" [mixed] != .right        -- `Self` alone, at a union: C refuses it
#guard fate B' [first1] "first1" [mixed] == .right && fate C' [first1] "first1" [mixed] != .right
#guard [B', C', D'].all fun r => fate r [sayanon] "sayanon" [mixed] == .right                -- with no name for the variable C takes it
#guard fate B' [anon] "anon" [pair M m m] == .right && fate C' [anon] "anon" [pair M m m] == .refused   -- C refuses this method at its definition

end TraitBound

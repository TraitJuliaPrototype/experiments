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

/-- a checked caller that writes its argument's type: `caller(x::t) = fn(x)` -/
def caller (fn : String) (t : Ty) : Item := .method { fn := "caller", params := [("x", t)], body := f fn [.arg "x"] }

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

/-- **S4 is false under A,** today's rule: 1118. -/
theorem A_fails : ¬ S4 A := refutes (program := base ++ [add]) (fn := "add") (args := [mixed]) (n := 100) (by native_decide)
/-- **S4 is false under C:** 1206, a variable without a name. -/
theorem C_fails : ¬ S4 C := refutes (program := base ++ [anon]) (fn := "anon") (args := [mixed]) (n := 100) (by native_decide)
/-- **S4 is false under D:** 1181, a trait with `Self` alone. -/
theorem D_fails : ¬ S4 D := refutes (program := base ++ col ++ [usetwo]) (fn := "usetwo") (args := [mixed]) (n := 100) (by native_decide)

end TraitBound

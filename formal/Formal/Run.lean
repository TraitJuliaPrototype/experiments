import Formal.Dispatch
/-!
# Running a program
-/
namespace TraitBound

/-- How a call ends. The first four are kept apart in every statement. Running out of fuel says nothing. -/
inductive End where
  | value (v : Val)
  | noMethod (fn : String) (types : List Ty)
  | tied (fn : String) (types : List Ty)
  | wrongResult (fn : String) (type : Ty)
  | noField (type : Ty) (name : String)
  /-- the body of a plain method goes wrong: a call in it finds no method, a field is not there, its value is not in the declared
  result. Julia's own error, and no checked code is at fault -/
  | inPlain (fn : String) (types : List Ty)
  | outOfFuel
deriving Repr, BEq, Inhabited

def End.lacksMethod : End → Bool | .noMethod .. => true | _ => false
def End.isValue : End → Bool | .value _ => true | _ => false

/-- What a body sees: its arguments, and what its variables stand for. -/
structure Env (α : Type) where
  args : List (String × α) := []
  vars : List (String × Ty) := []
  plain : Bool := false

/-- The fields of a struct's type, with its parameters put in: `Vec{M}` has `a::M` and `b::M`. -/
def World.fieldsOf (w : World) : Ty → List (String × Ty)
  | .app c ts => match w.typeDef? c with
    | some d => d.fields.map fun (x, t) => (x, t.subst (d.params.zip ts))
    | none => []
  | _ => []

/-- The value as it arrives at a place typed `t`: as it is, or in the box that the place asks for. -/
def World.place (w : World) (v : Val) (t : Ty) : Ans Val :=
  ((w.under true depth v.type t []).andThen fun _ => .yes v).orElse <| match t with
    | .app "Dynamic" [x] => (w.under true depth v.type x []).andThen fun _ => .yes (.obj t [v])
    | _ => .no

/-- Each value at its place. -/
def World.placeAll (w : World) : List Val → List Ty → Ans (List Val)
  | [], [] => .yes []
  | v :: vs, t :: ts => (w.place v t).andThen fun v => (w.placeAll vs ts).andThen fun vs => .yes (v :: vs)
  | _, _ => .no

mutual
def World.eval (w : World) : Nat → Env Val → Ex → End
  | 0, _, _ => .outOfFuel
  | n+1, env, e => match e with
    | .arg x => match env.args.lookup x with | some v => .value v | none => .noField .any x
    | .field e x => match w.eval n env e with
      | .value v => match (w.fieldsOf v.type |>.map (·.1) |>.zip v.fields).lookup x with
        | some u => .value u
        | none => if env.plain then .inPlain x [v.type] else .noField v.type x
      | r => r
    | .new t es => w.evalArgs n env es fun vs =>
      let t := t.subst env.vars
      if !w.inBounds t then .noMethod "TypeError" [t] else
      -- a value that is not in its field's type: Julia looks for a `convert`, and there is none
      match w.placeAll vs ((w.fieldsOf t).map (·.2)) with
        | .yes vs => .value (.obj t vs)
        | .no => if env.plain then .inPlain "convert" (vs.map Val.type) else .noMethod "convert" (vs.map Val.type)
        | .fuel => .outOfFuel
    | .call f es => w.evalArgs n env es fun vs => if env.plain && (w.pick f (vs.map Val.type)) matches .none then .inPlain f (vs.map Val.type) else w.call n f vs
    | .test x t yes no => match env.args.lookup x with
      | some v => match w.under true depth v.type (t.subst env.vars) [] with
        | .yes _ => w.eval n env yes
        | .no => w.eval n env no
        | .fuel => .outOfFuel
      | none => .noField .any x

/-- The arguments from left to right; the first that has no value ends the call. -/
def World.evalArgs (w : World) (n : Nat) (env : Env Val) (es : List Ex) (k : List Val → End) : End :=
  match n, es with
  | 0, _ => .outOfFuel
  | _+1, [] => k []
  | n+1, e :: es => match w.eval n env e with
    | .value v => w.evalArgs n env es fun vs => k (v :: vs)
    | r => r

/-- A call: the lookup at the types of the values, then the method. -/
def World.call (w : World) : Nat → String → List Val → End
  | 0, _, _ => .outOfFuel
  | n+1, f, vs => match w.pick f (vs.map Val.type) with
    | .none => .noMethod f (vs.map Val.type)
    | .tied => .tied f (vs.map Val.type)
    | .fuel => .outOfFuel
    | .one m σ => w.runMethod n m σ.types vs

/-- The body, and then the test of its value against the declared result. -/
def World.runMethod (w : World) : Nat → Method → List (String × Ty) → List Val → End
  | 0, _, _, _ => .outOfFuel
  | n+1, m, σ, vs => match w.eval n { args := (m.params.map (·.1)).zip vs, vars := σ, plain := m.plain } m.body with
    | .value v => match w.place v (m.result.subst σ) with | .yes v => .value v | .no => if m.plain then .inPlain m.fn [v.type] else .wrongResult m.fn v.type | .fuel => .outOfFuel
    | r => r
end

end TraitBound

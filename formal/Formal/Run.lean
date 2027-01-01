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
  | outOfFuel
deriving Repr, BEq, Inhabited

def End.lacksMethod : End → Bool | .noMethod .. => true | _ => false
def End.isValue : End → Bool | .value _ => true | _ => false

/-- What a body sees: its arguments, and what its variables stand for. -/
structure Env (α : Type) where
  args : List (String × α) := []
  vars : List (String × Ty) := []

/-- The fields of a struct's type, with its parameters put in: `Vec{M}` has `a::M` and `b::M`. -/
def World.fieldsOf (w : World) : Ty → List (String × Ty)
  | .app c ts => match w.typeDef? c with
    | some d => d.fields.map fun (x, t) => (x, t.subst (d.params.zip ts))
    | none => []
  | _ => []

/-- The value as it arrives at a place typed `t`: as it is, or in the box that the place asks for. -/
def World.place (w : World) (v : Val) (t : Ty) : Option Val :=
  if w.sub v.type t then some v else if w.goesTo v.type t then some (.obj t [v]) else none

mutual
def World.eval (w : World) : Nat → Env Val → Ex → End
  | 0, _, _ => .outOfFuel
  | n+1, env, e => match e with
    | .arg x => match env.args.lookup x with | some v => .value v | none => .noField .any x
    | .field e x => match w.eval n env e with
      | .value v => match (w.fieldsOf v.type |>.map (·.1) |>.zip v.fields).lookup x with
        | some u => .value u
        | none => .noField v.type x
      | r => r
    | .new t es => w.evalArgs n env es fun vs =>
      let t := t.subst env.vars
      -- a value that is not in its field's type: Julia looks for a `convert`, and there is none
      let placed := (vs.zip (w.fieldsOf t)).filterMap fun (v, _, ft) => w.place v ft
      if (w.fieldsOf t).length == vs.length && placed.length == vs.length then .value (.obj t placed) else .noMethod "convert" (vs.map Val.type)
    | .call f es => w.evalArgs n env es fun vs => w.call n f vs
    | .test x t yes no => match env.args.lookup x with
      | some v => w.eval n env (if w.sub v.type (t.subst env.vars) then yes else no)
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
  | n+1, m, σ, vs => match w.eval n { args := (m.params.map (·.1)).zip vs, vars := σ } m.body with
    | .value v => match w.place v (m.result.subst σ) with | some v => .value v | none => .wrongResult m.fn v.type
    | r => r
end

end TraitBound

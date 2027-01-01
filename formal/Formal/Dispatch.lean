import Formal.Syntax
/-!
# Subtyping and matching a signature

One function does both: it asks whether a type without variables lies under a type of a signature, and notes what each
variable has to be. Two relations, as in the note on types as sets (§1): with `members := false` it is the declared one,
`≤₀`, which does not know the world's memberships; with `members := true` it is `≤w`.

Recursion is bounded by fuel. Running out of it is an answer of its own.
-/
namespace TraitBound

/-- An answer: yes with what was found, no, or out of fuel. -/
inductive Ans (α : Type) where
  | yes (a : α) | no | fuel
deriving Repr, BEq, Inhabited

namespace Ans
def andThen : Ans α → (α → Ans β) → Ans β
  | .yes a, f => f a
  | .no, _ => .no
  | .fuel, _ => .fuel
def orElse : Ans α → Ans α → Ans α
  | .no, b => b
  | a, _ => a
def isYes : Ans α → Bool | .yes _ => true | _ => false
end Ans

/-- What is known of one variable: the types seen at plain places (`x::T`), and the type fixed by a place inside a
parameter (`v::Vec{T}`), which has to be met exactly. -/
structure Found where
  plain : List Ty := []
  fixed : Option Ty := none
deriving Repr, Inhabited

abbrev Notes := List (String × Found)

def Notes.at (β : Notes) (x : String) : Found := (β.lookup x).getD {}
def Notes.set (β : Notes) (x : String) (f : Found) : Notes := (x, f) :: β.filter (·.1 != x)

/-- A variable's type. `exact := false`: only a trait or `Any` is known of the value, and its own type is something below. -/
structure Solved where
  type : Ty
  exact : Bool
deriving Repr, BEq, Inhabited

abbrev Solution := List (String × Solved)
def Solution.types (σ : Solution) : List (String × Ty) := σ.map fun (x, s) => (x, s.type)

/-- Does the variable stand for one type only? -/
def OneType.restricts (o : OneType) (v : Var) : Bool :=
  match o with
  | .nobody => false
  | .annotated => v.one
  | .named => v.named || v.one
  | .all => true

/-- Is there a union, a trait or `Any` as a parameter somewhere in the type, or is the type a box whose trait does not have
`Self` alone? At such a type a method's own pass says nothing (finding 1161, part 1). -/
def World.mixed (w : World) : Nat → Ty → Bool
  | 0, _ => true
  | n+1, .app "Dynamic" [.app x _] => !w.selfAlone x || n == 0
  | n+1, .app _ ts => ts.any fun t => !w.isConcrete t || w.mixed n t
  | _, _ => false

mutual
/-- `s ≤ t`, where `t` may hold variables. -/
def World.under (w : World) (members : Bool) : Nat → Ty → Ty → Notes → Ans Notes
  | 0, _, _, _ => .fuel
  | n+1, s, t, β =>
    match t, s with
    | .any, _ => .yes β
    | .var x, _ => .yes (β.set x { β.at x with plain := s :: (β.at x).plain })
    | _, .union a b => (w.under members n a t β).andThen (w.under members n b t ·)
    | .union a b, _ => ((w.under members n s a β).orElse (w.under members n s b β)).orElse <|
        -- a stand-in under a union: `#T` with the bound `Union{M,S}`
        match s with
        | .app c as => match w.typeDef? c with
          | some ⟨_, ps, _, .union p q, _⟩ => w.under members n ((Ty.union p q).subst (ps.zip as)) t β
          | _ => .no
        | _ => .no
    | .app d bs, .app c as =>
      if c == d then w.sameParams n as bs β else
        -- one step up: the supertype that the type's definition declares, then the memberships
        let up : Ans Notes := match w.typeDef? c with
          | some ⟨_, ps, _, super, _⟩ => if super == Ty.any then .no else w.under members n (super.subst (ps.zip as)) t β
          | none => .no
        up.orElse <| if members && bs.isEmpty then w.isMember n s d w.members |>.andThen fun _ => .yes β else .no
    | .app .., _ => .no

/-- Is `s` in the trait by one of these memberships? -/
def World.isMember (w : World) : Nat → Ty → String → List Membership → Ans Solution
  | 0, _, _, _ => .fuel
  | _+1, _, _, [] => .no
  | n+1, s, trait, m :: ms =>
    (if m.trait == trait then w.fits n w.rule.memberOneType m.vars [(s, m.member)] else .no).orElse (w.isMember n s trait ms)

/-- Parameters are compared by equality, and equality does not know the world (finding 1227, law L6). -/
def World.sameParams (w : World) : Nat → List Ty → List Ty → Notes → Ans Notes
  | 0, _, _, _ => .fuel
  | _+1, [], [], β => .yes β
  | n+1, a :: as, b :: bs, β =>
    (show Ans Notes from match b, a with
      | .var x, _ => match (β.at x).fixed with
        | none => .yes (β.set x { β.at x with fixed := some a })
        | some u => w.equal n a u |>.andThen fun _ => .yes β
      | .app d bs', .app c as' => if b.hasVar then (if c == d then w.sameParams n as' bs' β else .no) else w.equal n a b |>.andThen fun _ => .yes β
      | _, _ => if b.hasVar then .no else w.equal n a b |>.andThen fun _ => .yes β).andThen (w.sameParams n as bs ·)
  | _+1, _, _, _ => .no

/-- `a ≡₀ b`: each is declared to be under the other. -/
def World.equal (w : World) : Nat → Ty → Ty → Ans Unit
  | 0, _, _ => .fuel
  | n+1, a, b => if a == b then .yes () else (w.under false n a b []).andThen fun _ => (w.under false n b a []).andThen fun _ => .yes ()

/-- Do types fit a signature with variables, and what does each variable stand for? -/
def World.fits (w : World) : Nat → OneType → List Var → List (Ty × Ty) → Ans Solution
  | 0, _, _, _ => .fuel
  | n+1, one, vars, pairs =>
    (pairs.foldl (fun (β : Ans Notes) (s, t) => β.andThen (w.under true n s t ·)) (.yes [])).andThen fun β => w.solve n one vars β []

/-- Each variable in turn, against its bound. A variable at two plain places and no other has to be one type, the same at
both (Julia's diagonal rule). A variable that the rule restricts is no union, trait or open stand-in. -/
def World.solve (w : World) : Nat → OneType → List Var → Notes → Solution → Ans Solution
  | 0, _, _, _, _ => .fuel
  | _+1, _, [], _, σ => .yes σ
  | n+1, one, v :: vs, β, σ =>
    let f := β.at v.name
    (show Ans Solved from match f.fixed, f.plain with
      | some u, ps => (ps.foldl (fun (r : Ans Notes) s => r.andThen fun _ => w.under true n s u []) (.yes [])).andThen fun _ => .yes ⟨u, true⟩
      | none, [] => .no
      | none, [s] => .yes ⟨s, w.isConcrete s⟩
      | none, s :: ps => if w.isConcrete s then (ps.foldl (fun (r : Ans Unit) p => r.andThen fun _ => w.equal n p s) (.yes ())).andThen fun _ => .yes ⟨s, true⟩ else .no
    ).andThen fun s =>
      if one.restricts v && s.exact && (!w.isConcrete s.type || (w.rule.deep && w.mixed n s.type)) then .no else
        (w.under true n s.type (v.bound.subst σ.types) []).andThen fun _ => w.solve n one vs β ((v.name, s) :: σ)
end

/-- Enough for every type in this project: a step goes to a part of a type, or one step up. -/
def depth : Nat := 40

/-- `s ≤w t` for types without variables. -/
def World.sub (w : World) (s t : Ty) : Bool := (w.under true depth s t []).isYes
/-- `s ≤₀ t`. -/
def World.sub₀ (w : World) (s t : Ty) : Bool := (w.under false depth s t []).isYes

/-- May a value known as `s` go to a place typed `t`? A box takes any member of its trait: Julia converts it. -/
def World.goesTo (w : World) (s t : Ty) : Bool :=
  w.sub s t || match t with | .app "Dynamic" [x] => w.sub s x | _ => false

/-! ## Which method a call takes -/

/-- The world with a fresh stand-in `#T` under its bound for each variable, and what each variable is then. -/
def World.withStandins (w : World) (vars : List Var) (asOne : Bool := false) : World × List (String × Ty) :=
  vars.foldl (fun (w, σ) v =>
    let name := "#" ++ v.name
    let kind := if w.rule.openUnnamed && !v.named && !asOne then .openStandin else .standin
    ({ w with types := { name, kind, super := v.bound.subst σ } :: w.types }, (v.name, .con name) :: σ)) (w, [])

def Method.argTypes (m : Method) : List Ty := m.params.map (·.2)

/-- The method's variables at these argument types, if it applies. -/
def World.applies (w : World) (m : Method) (ts : List Ty) : Ans Solution :=
  if m.params.length == ts.length then w.fits depth w.rule.oneType m.vars (ts.zip m.argTypes) else .no

/-- Is the type a trait? -/
def World.isTrait (w : World) : Ty → Bool
  | .app c [] => (w.typeDef? c).any (·.kind == .trait)
  | _ => false
/-- Is the type closed: not a trait, not `Any`, and no stand-in of a variable that only such a one bounds? -/
def World.isClosed (w : World) (t : Ty) : Bool :=
  t != .any && !w.isTrait t && !(w.isStandin t && match t with
    | .app c _ => (w.typeDef? c).any fun d => d.super == .any || w.isTrait d.super
    | _ => false)

/-- Is `a` at least as specific as `b`: does `b` apply at `a`'s signature, read at stand-ins? **A closed type other than `Any` is
more specific than a trait** (traits §6.2), whether it is in the trait or not. The reference says it of each argument; the build
holds to it inside a parameter too (`Vec{Vec{T}}` before `Vec{T} where T<:X`, E-1031). -/
def World.within (w : World) (a b : Method) : Bool :=
  let (w', σ) := w.withStandins a.vars (asOne := true)
  a.params.length == b.params.length &&
  let pairs := ((a.argTypes.map (·.subst σ)).zip b.argTypes).filter fun (s, t) => !(w.isTrait t && w'.isClosed s)
  let met := b.vars.filter fun v => pairs.any fun (_, t) => t.subst [(v.name, .any)] != t
  match w'.fits depth w.rule.oneType (met.map fun v => if w.isTrait v.bound then { v with bound := .any } else v) pairs with
  | .yes τ => met.all fun v => !w.isTrait v.bound || match τ.lookup v.name with
      | some s => w'.isClosed s.type || (w'.under true depth s.type v.bound []).isYes
      | none => false
  | _ => false

/-- The method with one of its arguments alone. -/
def Method.only (m : Method) (i : Nat) : Method :=
  let ps := (m.params.drop i).take 1
  { m with params := ps, vars := m.vars.filter fun v => ps.any fun (_, t) => t.subst [(v.name, .any)] != t }

/-- A union as an argument comes before a type that takes one of its parts, if that type comes before none of them: `Union{M,S}` before
an abstract type above `S` (`build/plain.jl`, the same in v1.13.2). Both methods have one argument. -/
def World.partWithin (w : World) (a b : Method) : Bool :=
  let split := fun (m : Method) => m.params.flatMap fun (x, t) => t.parts.map fun p => ({ m with params := [(x, p)] } : Method).only 0
  let parts := split a
  parts.length > 1 && parts.any (w.within · b) && !(split b).any fun q => parts.any (w.within q ·)

/-- **Which of two methods is narrower,** as Julia decides it: the signature as a whole, or else argument by argument, each narrower or
the same. So `f(x::T, y::X)` comes before `f(x::T, y::T)`, though neither signature holds the other. `T <: X` and `X` are the same
there; `Any` comes after a variable (`build/plain.jl`, the same in v1.13.2). -/
def World.narrower (w : World) (a b : Method) : Bool :=
  w.within a b || (a.params.length == b.params.length && !w.within b a &&
    (List.range a.params.length).all fun i =>
      let (a, b) := (a.only i, b.only i)
      (w.within a b && !(a.argTypes == [.any] && b.argTypes != [.any] && w.within b a)) || w.partWithin a b)

/-- The outcome of looking up a method. -/
inductive Pick where
  | one (m : Method) (σ : Solution) | none | tied | fuel
deriving Repr, Inhabited

/-- The method that applies and is narrower than every other one that does. -/
def World.pick (w : World) (fn : String) (ts : List Ty) : Pick :=
  let found := (w.methods.filter (·.fn == fn)).map fun m => (m, w.applies m ts)
  if found.any fun (_, a) => a matches .fuel then .fuel else
    let fit := found.filterMap fun | (m, .yes σ) => some (m, σ) | _ => Option.none
    match fit with
    | [] => .none
    | [(m, σ)] => .one m σ
    | _ => match fit.filter fun (m, _) => fit.all fun (m', _) => m == m' || w.narrower m m' with
      | [(m, σ)] => .one m σ
      | _ => .tied

end TraitBound

import Formal.Run
/-!
# The check

The package check in small: a method is read once, with a stand-in for each variable. The same reading, at a call's own
types, is what option B adds. Every fault is a reason to refuse the definition.
-/
namespace TraitBound

inductive Fault where
  /-- no method is known to take the call -/
  | unanswered (fn : String) (types : List Ty)
  /-- the body's result is not within the declared one -/
  | result (fn : String) (type : Ty)
  | field (type : Ty) (name : String)
  /-- a value's type is forgotten at this place, and it may not be -/
  | forgotten (type place : Ty)
  /-- a later definition with which an earlier verdict would fail -/
  | earlier (fn : String)
  | outOfFuel
deriving Repr, BEq, Inhabited

abbrev Checked := Except Fault

/-- The union of two types, without repeating a part that the other covers. -/
def World.join (w : World) (a b : Ty) : Ty := if w.sub₀ a b then b else if w.sub₀ b a then a else .union a b

/-- A result type, as the caller may rely on it. Where only a trait is known of an argument, `T` is that trait, and a type
that holds `T` as a parameter is not known at all: `dup(x)::Vec{T}` of a value known as `Adds` is no `Vec{Adds}`. -/
def Solution.result (σ : Solution) (t : Ty) : Ty :=
  match t with
  | .app _ _ => if σ.any (fun (x, s) => !s.exact && (t.subst [(x, .any)] != t)) then .any else t.subst σ.types
  | .union a b => .union (σ.result a) (σ.result b)
  | _ => t.subst σ.types

/-- An operation at a box gives the object that the member's method gives, and of that only the trait is known (the build refuses
`Vec(again(box), box)`, E-1031). Under `boxesAgain` it gives a box. -/
def World.atBox (w : World) (σ : Solution) : Solution :=
  if w.rule.boxesAgain then σ else σ.map fun (x, s) => match s.type with | .app "Dynamic" [t] => (x, ⟨t, false⟩) | _ => (x, s)

/-- Is what stands for `Self` of one certain type, and no box? Then an operation of the trait with a second `Self` has a method there
(E-1035). A stand-in is no box where the trait's own box is not in it, or where its variable shuts boxes out. -/
def World.isOneAt (w : World) (trait : String) (s : Solved) : Bool :=
  s.exact && w.isConcrete s.type && !isBox s.type && (!w.isStandin s.type || !w.boxIn trait ||
    match s.type with | .app c _ => (w.typeDef? c).any fun d => d.kind == .standin && w.rule.noBox && (w.rule.noBoxEver || w.isTrait d.super) | _ => false)

/-- What a call of the operation gives by the trait's own declaration, with `Self` as found. Under `atOneType` an operation with a second
`Self` is none at an open type, a union or a box; and a result that holds `Self` is not known there. -/
def World.stated (w : World) (o : Operation) (σ : Solution) : Option Ty :=
  if !w.rule.atOneType || σ.all (fun (_, s) => w.isOneAt o.trait s) then some ((w.atBox σ).result o.result)
  else if !argsAlone o.args then none
  else some ((w.atBox (σ.map fun (x, s) => (x, { s with exact := false }))).result o.result)

/-- All ways to take one part of each union. -/
def choices : List Ty → List (List Ty)
  | [] => [[]]
  | t :: ts => t.parts.flatMap fun p => (choices ts).map (p :: ·)

mutual
/-- The stand-ins in a type as variables again. -/
def Ty.opened : Ty → Ty
  | .app c ts => if c.startsWith "#" then .var c else .app c (Ty.openedAll ts)
  | .union a b => .union a.opened b.opened
  | t => t
def Ty.openedAll : List Ty → List Ty
  | [] => []
  | t :: ts => t.opened :: Ty.openedAll ts
end
/-- Has `p`, with a stand-in in it, a declared supertype of `t`'s name: may a value of it be in `t`? -/
def World.mayLieUnder (w : World) : Nat → Ty → Ty → Bool
  | n+1, p@(.app c as), .app d bs => if p.opened.hasVar && c == d then true else match w.typeDef? c with
      | some { params := ps, super, .. } => super != .any && w.mayLieUnder n (super.subst (ps.zip as)) (.app d bs)
      | none => false
  | _, _, _ => false

/-- What is known of `x` where `x isa t` holds and `x` was known as `p` (no union): the world and the type to read the
branch with. None: the branch is never taken. -/
def World.narrow (w : World) (p t : Ty) : Option (World × Ty) :=
  if w.sub p t then some (w, p) else
  match t with
  | .app c [] => if (w.typeDef? c).any (·.kind == .trait) then
      -- a type that is not in the trait now may join it later, and then it has the trait's operations; a box never does
      if w.isConcrete p then (if p matches .app "Dynamic" _ then none else some ({ w with members := { trait := c, member := p, assumed := true } :: w.members }, p))
      else some (w, t)
    else narrowTo
  | _ => narrowTo
where narrowTo :=
  match p with
  | .app c [] => if w.sub t p || w.isStandin p then some (w, t) else none
  -- a stand-in inside may be what the test asks for: `x isa Vec{M}` at `x::Vec{T}` (E-1031)
  | _ => if w.sub t p || (w.under true depth t p.opened []).isYes then some (w, t) else if w.mayLieUnder depth p t then some (w, p) else none

mutual
/-- The type of an expression, or a fault. -/
def World.infer (w : World) : Nat → Env Ty → Ex → Checked Ty
  | 0, _, _ => .error .outOfFuel
  | n+1, env, e => match e with
    | .arg x => match env.args.lookup x with | some t => .ok t | none => .error (.field .any x)
    | .field e x => do
      let t ← w.infer n env e
      let ts ← t.parts.mapM fun p => match (w.fieldsOf p).lookup x with
        | some (.app c []) => .ok <| match w.typeDef? c with
            | some d => if d.kind == .openStandin && !w.rule.keepOpen then d.super else .con c   -- the value of an unnamed variable's type: its bound is all we know
            | none => .con c
        | some ft => .ok ft
        | none => .error (Fault.field p x)
      return ts.tail.foldl w.join (ts.headD .any)
    | .new t es => do
      let t := t.subst env.vars
      let ts ← es.mapM (w.infer n env)
      let fts := (w.fieldsOf t).map (·.2)
      if !w.inBounds t then throw (.unanswered "TypeError" [t])
      if fts.length != ts.length || !(ts.zip fts).all (fun (s, ft) => s.parts.all (w.goesTo · ft)) then throw (.unanswered "convert" ts)
      for (s, ft) in ts.zip fts do w.enter n s ft
      return t
    | .call f es => do
      let ts ← es.mapM (w.infer n env)
      let rs ← (choices ts).mapM (w.answer n f ·)
      return rs.tail.foldl w.join (rs.headD .any)
    | .test x t yes no => match env.args.lookup x with
      | none => .error (.field .any x)
      | some s => do
        let t := t.subst env.vars
        let rs ← s.parts.mapM fun p => do
          let here := fun (q : Ty) => { env with args := (x, q) :: env.args }
          let a ← match w.narrow p t with | some (w', q) => (w'.infer n (here q) yes).map (some ·) | none => pure none
          let b ← if w.sub p t then pure none else (w.infer n (here p) no).map (some ·)
          return [a, b].filterMap id
        let rs := rs.flatten
        return rs.tail.foldl w.join (rs.headD .any)

/-- A call at types that are no unions, and its result. As in the build, the operation that a trait declares settles the call:
for a stand-in, for a value known by the trait, and for every type in the trait, a box too. Else a method that covers the types
answers, and a method narrower than it has a result within (`agree`). Under a rule that looks at calls, one at a mixed type is
not settled so: the method is looked up, and read at the call's own types. -/
def World.answer (w : World) : Nat → String → List Ty → Checked Ty
  | 0, _, _ => .error .outOfFuel
  | n+1, f, ts => do
    let declared := w.operations.filterMap fun o =>
      if o.fn == f && o.args.length == ts.length then
        match w.fits depth .nobody [{ name := "Self", bound := .con o.trait }] (ts.zip o.args) with | .yes σ => w.stated o σ | _ => none
      else none
    let read := w.rule.atCall && ts.any (w.mixed depth)
    if let (false, r :: _) := (read, declared) then return r
    match w.pick f ts, declared with
      | .one m σ, _ =>
        for (s, t) in ts.zip m.argTypes do w.enter n s (t.subst σ.types)
        if read then w.readAt n m σ.types ts
        return σ.result m.result
      | .none, r :: _ => return r
      | .fuel, _ => throw .outOfFuel
      | _, _ => throw (.unanswered f ts)   -- no method, or two that fit: the check refuses both

/-- Read a method's body at these argument types. -/
def World.readAt (w : World) : Nat → Method → List (String × Ty) → List Ty → Checked Unit
  | 0, _, _, _ => .error .outOfFuel
  | n+1, m, σ, ts => if m.plain then .ok () else do
    let r ← w.infer n { args := (m.params.map (·.1)).zip ts, vars := σ } m.body
    let declared := m.result.subst σ
    unless r.parts.all (w.goesTo · declared) do throw (.result m.fn r)
    for p in r.parts do w.enter n p declared

/-- A value of the known type `s` enters a place typed `t`. Where `t` is a trait or `Any`, nobody can ask for `s` later. -/
def World.enter (w : World) : Nat → Ty → Ty → Checked Unit
  | 0, _, _ => .error .outOfFuel
  | n+1, s, t => match w.rule.entering with
    | .free => .ok ()
    | how => for p in s.parts do
      if w.isConcrete p && !w.isStandin p && !t.parts.any (fun q => w.isConcrete q && w.sub p q) then
        for d in w.types do
          if d.kind == .trait && (how == .contract || t.parts.contains (.con d.name)) then
            if (w.sub p (.con d.name)) then match how with
              | .oneType => unless ({ w with rule := { w.rule with memberOneType := .all } }).sub p (.con d.name) && !(p matches .app "Dynamic" _ && w.mixed depth p) do throw (.forgotten p t)
              | _ => unless w.members.any (fun m => m.assumed && m.trait == d.name && m.member == p) do w.contract n p d.name

/-- **The membership check** at one type: each operation of the trait, at `Self := s`, is answered by a method, with a
result within the declared one. -/
def World.contract (w : World) : Nat → Ty → String → Checked Unit
  | 0, _, _ => .error .outOfFuel
  | n+1, s, trait => for o in w.operations do
    if w.isAbove o.trait trait then
      let ts := o.args.map (·.subst [("Self", s)])
      match w.pick o.fn ts with
      | .one m σ =>
        if w.rule.atCall && ts.any (w.mixed depth) then w.readAt n m σ.types ts
        unless (s matches .app "Dynamic" _) || w.sub (σ.result m.result) (o.result.subst [("Self", s)]) do throw (.result o.fn (σ.result m.result))
      | _ => throw (.unanswered o.fn ts)
end

/-- Enough for the bodies in this project; a reading that goes around in a circle runs out of it, and is refused. -/
def reading : Nat := 60

/-- The variables with the bound that a struct of the signature states: `T <: Num` in `f(s::Steps{T}) where {T}`. -/
def World.knownVars (w : World) (m : Method) : List Var := m.vars.map fun v =>
  if v.bound != .any then v else
  let stated := m.argTypes.filterMap fun t => match t with
    | .app c ts => (w.typeDef? c).bind fun d => d.bounds.findSome? fun (x, b) => if (d.params.zip ts).lookup x == some (.var v.name) then some b else none
    | _ => none
  { v with bound := stated.headD .any }

/-- **Which variables of a checked method are one type** (E-1035): those that the author annotates, and those bounded by a trait that says so. -/
def World.mark (w : World) (m : Method) : Method :=
  if m.plain then m else { m with vars := (m.vars.zip (if w.rule.byStruct then w.knownVars m else m.vars)).map fun (v, known) =>
    { v with one := v.one || (v.named && match known.bound with | .app c [] => w.isTrait known.bound && w.saysOne c | _ => false) } }

/-- The stand-ins that a method with its variables marked is read at: one type, or open. -/
def World.openStandins (w : World) (m : Method) : World × List (String × Ty) :=
  w.withStandins (w.knownVars m) (kinds := some fun v => if v.one then .standin else if w.rule.readOpen == .inside && m.atArguments v.name then .own else .openStandin)

/-- A method, read once: each variable at a fresh stand-in. -/
def World.checkMethod (w : World) (m : Method) : Checked Unit :=
  let (w', σ) := if w.rule.readOpen == .no then w.withStandins (w.knownVars m) else w.openStandins m
  w'.readAt reading m σ (m.argTypes.map (·.subst σ))

/-- **A membership covers a union where the member's methods do** (unions note, §9). A variable of the membership takes unions
where each operation of the trait has a method at the member with the variable not one type, and the result is right there. The
variables are taken in the order written, each beside those that take unions already; the rest stand for one type. The question
is asked in the world that has the membership so: a method at the trait itself serves every member. A supertrait's operations
count as the trait's own. -/
def World.decide (w : World) (m : Membership) : Membership :=
  m.vars.foldl (init := { m with vars := m.vars.map fun v => { v with one := v.named } }) fun m v =>
    if !v.named || (v.one && w.rule.readOpen != .no) then m else     -- the author's annotation stays
    let try' := { m with vars := m.vars.map fun u => if u.name == v.name then { u with one := false } else u }
    let w := { w with rule := { w.rule with openUnnamed := true }, members := try' :: w.members }
    let (w', σ) := w.withStandins (try'.vars.map fun u => { u with named := u.one })
    if (w'.contract reading (m.member.subst σ) m.trait) matches .ok _ then try' else m

/-- Every membership decided again, one after another; twice, since one may rest on another. -/
def World.decideAll (w : World) : World :=
  let once := fun (w : World) => { w with members := w.members.map fun m => if m.vars.isEmpty then m else w.decide m }
  once (once w)

/-- **A checked method's variable is one type only where the method's own check needs it.** The body is read with the variable open;
if it passes, the variable takes unions. The variables in the order written, as in `decide`; one that the author annotates stays
one type. A method is read in the world that has it. -/
def World.decideMethod (w : World) (m : Method) : Method :=
  let m := if w.rule.readOpen == .no then m else w.mark m
  if w.rule.inferred == .never || m.plain then m else
  let start := { m with vars := m.vars.map fun v => { v with one := v.named } }
  if w.rule.inferred == .inBlocks && !m.inBlock then start else
  m.vars.foldl (init := start) fun m v =>
    if !v.named || v.one then m else
    let try' := { m with vars := m.vars.map fun u => if u.name == v.name then { u with one := false } else u }
    let w := { w with rule := { w.rule with openUnnamed := true }, methods := try' :: w.methods }
    let (w', σ) := w.openStandins try'
    if (w'.readAt reading try' σ (try'.argTypes.map (·.subst σ))) matches .ok _ then try' else m

/-- A membership, read once in the same way. -/
def World.checkMember (w : World) (m : Membership) : Checked Unit :=
  let (w', σ) := w.withStandins m.vars
  w'.contract reading (m.member.subst σ) m.trait

/-- **Argument types at which the results of two methods are compared.** A call may know more of its types than the signatures do, so the
signature's own stand-ins are not enough (E-1031). Each argument typed by a trait or by `Any` gets a type of its own; each variable stands
for anything in its bound, for a member of each trait, for each plain struct, and for each type that a membership names, and under the
forms of C that open a variable for its bound itself; and two arguments may be of one type. This is a finite list, not all types. -/
def World.tries (w : World) (a : Method) : List (World × List Ty) :=
  let own := a.params.zipIdx.filterMap fun ((_, t), i) => if w.isTrait t || t == .any then some (i, { name := s!"own{i}", bound := t : Var }) else none
  let args := a.argTypes.zipIdx.map fun (t, i) => match own.lookup i with | some v => Ty.var v.name | none => t
  let traits := w.types.filterMap fun d => if d.kind == .trait then some (Ty.con d.name) else none
  let inside : Ty → List Ty := fun | .app _ ts => ts.filter (!·.hasVar) | _ => []
  let known := ((w.types.filterMap fun d => if d.kind == .struct && d.params.isEmpty then some (Ty.con d.name) else none) ++ w.members.flatMap (inside ·.member)).eraseDups
  let wide := fun (v : Var) => w.rule.families != .asRule && !v.bound.hasVar && (a.plain || (!w.rule.oneType.restricts v && !(w.rule.readOpen == .inside && a.atArguments v.name)))   -- it may be its bound itself: `Vec{Any}`
  let choices : Var → List (Sum Var Ty) := fun v =>
    [.inl v] ++ (if v.bound == .any then traits.map fun t => .inl { v with bound := t } else []) ++ known.map .inr ++ (if wide v then [.inr v.bound] else [])
  let picks := (a.vars ++ own.map (·.2)).foldl (fun acc v => acc.flatMap fun l => (choices v).map fun c => l ++ [(v.name, c)]) [[]]
  picks.flatMap fun l =>
    let (w', σ) := w.withStandins (l.filterMap fun | (_, .inl v) => some v | _ => none) (asOne := true)
    let ts := args.map (·.subst (σ ++ l.filterMap fun | (n, .inr t) => some (n, t) | _ => none))
    let same := (List.range ts.length).flatMap fun i => (List.range ts.length).filterMap fun j => if i == j then none else ts[j]?.map fun t => ts.set i t
    (ts :: same).eraseDups.map fun ts => (w', ts)

/-- The argument types at which two signatures meet: one part of each union at a time, and where only a trait or `Any` is known,
some type below it, the same one in the arguments and in the result. Read at the trait itself, `g(x::X)::M` would be within
`g(x::T)::T`, and a caller that was told `T` gets an `M`. -/
def World.meetings (w : World) (ts : List Ty) : List (World × List Ty) :=
  (choices ts).map fun ts => ts.zipIdx.foldl (init := (w, [])) fun (w, done) (t, i) =>
    if w.isConcrete t || w.isStandin t then (w, done ++ [t]) else
      let name := s!"#arg{i}"
      ({ w with types := { name, kind := .standin, super := t } :: w.types }, done ++ [.con name])

/-- Where a method is narrower than another, its result is within the other's wherever both take a call. So a caller may rely on the
wider one. -/
def World.agreeTwo (w : World) (a b : Method) : Checked Unit :=
  if a.fn == b.fn && a != b && w.narrower a b then
    for (w', ts) in (w.tries a).flatMap fun (w', ts) => w'.meetings ts do
      match w'.applies a ts, w'.applies b ts with
      | .yes σ, .yes τ => unless w'.sub (σ.result a.result) (τ.result b.result) do throw (.result a.fn a.result)
      | _, _ => pure ()
  else pure ()
def World.agreeAt (w : World) (a : Method) : Checked Unit := for b in w.methods do w.agreeTwo a b
/-- Every two methods; after a new method only its pairs, where a method changes no type's traits. -/
def World.agree (w : World) (new : Option Method := none) : Checked Unit := match new with
  | none => for a in w.methods do w.agreeAt a
  | some m => do w.agreeAt m; for a in w.methods do w.agreeTwo a m

end TraitBound

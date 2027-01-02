import Formal.Check
/-!
# Programs, and the statement S4
-/
namespace TraitBound

/-- A definition at the top level. -/
inductive Item where
  | struct (name : String) (params : List String := []) (fields : List (String × Ty) := []) (super : Ty := .any) (bounds : List (String × Ty) := [])
  | abstract (name : String) (params : List String := []) (super : Ty := .any)
  /-- a trait and its operations; each has the receiver, typed `Self`, first, or the type itself. `oneType`: the trait states that a `T`
  under it is one type (E-1035) -/
  | trait (name : String) (operations : List (String × List Ty × Ty)) (oneType : Bool := false) (supers : List String := [])
  | method (m : Method)
  | implement (m : Membership)
deriving Repr, BEq, Inhabited

/-- Is it one signature, by declared types, and do both take the same unions? -/
def World.sameSignature (w : World) (a b : Method) : Bool :=
  let w₀ := { w with members := [], rule := {} }
  w₀.written a b && w₀.written b a && w.narrower a b && w.narrower b a

/-- What Julia and the library define beside a definition: the constructor `Vec(a::T, b::T) where T`, and for a trait its
box, which hands each operation to the value it holds. Only the receiver is unwrapped, as on the build. -/
def World.add (w : World) : Item → World
  | .struct name params fields super bounds =>
    let T := Ty.app name (params.map Ty.var)
    let maker : Method := { fn := name, vars := params.map fun p => { name := p, bound := (bounds.lookup p).getD .any }, params := fields, result := T, body := .new T (fields.map fun p => .arg p.1) }
    let found := params.all fun p => fields.any fun (_, t) => t.subst [(p, .any)] != t
    let d : TypeDef := { name, params, super, fields, bounds }
    { w with types := d :: w.types, methods := if found then maker :: w.methods else w.methods }
  | .abstract name params super => { w with types := { name, params, super, kind := .abstract } :: w.types }
  | .trait name ops oneType supers =>
    let box := Ty.box name
    let d : TypeDef := { name, kind := .trait, oneType, super := (supers.head?.map Ty.con).getD .any, also := supers.drop 1 }
    let stated : List Operation := ops.map fun (fn, args, result) => { fn, trait := name, args, result }
    let w := { w with types := d :: w.types, operations := stated ++ w.operations }
    let ops := ops ++ (w.operations.filter fun o => o.trait != name && w.isAbove o.trait name).map fun o => (o.fn, o.args, o.result)
    let forward : String × List Ty × Ty → Method := fun (fn, args, result) =>
      let names := (List.range args.length).map fun i => s!"x{i}"
      -- of the object behind the box only the trait is known: a plain `Self` in the result is some member, and a `Vec{Self}` is not known at all
      let seen : Ty := if result == Ty.var "Self" then (if w.rule.boxesAgain then box else .con name) else if result.hasVar then .any else result
      -- of another argument typed `Self` the trait is asked (E-1031); the lookup at the object's own type judges the rest
      { fn, params := names.zip (box :: args.tail.map fun (t : Ty) => if t == Ty.var "Self" then .con name else if t.hasVar then Ty.any else t), result := seen
        body := .call fn (.field (.arg "x0") "held" :: names.tail.map Ex.arg) }
    { w with
      methods := (ops.filter fun (_, args, result) => args.head? == some (.var "Self") && match w.rule.boxes with
        | .unlessOne => argsAlone args
        | .asRule => w.rule.boxIsMember || selfAloneIn args result).map forward ++ w.methods
      members := if w.boxIn name then { trait := name, member := box } :: w.members else w.members }
  -- a method with the same signature takes the earlier one's place, as in Julia
  | .method m =>
    let m := w.decideMethod m
    { w with methods := m :: w.methods.filter fun o => !(o.fn == m.fn && w.sameSignature o m) }
  | .implement m => { w with members := (if w.rule.families == .asRule then m else w.decide m) :: w.members }

/-- Is the definition accepted? It is read in the world that has it. Under `rejudge` every earlier verdict has to hold there too. -/
def World.accept (w : World) (i : Item) (written : List Item) : Checked World := do
  let w' := if w.rule.families == .again then (w.add i).decideAll else w.add i
  let judge := fun (i : Item) => match i with
    | .method m => w'.checkMethod (w'.mark m)
    | .implement m => w'.checkMember m
    | _ => pure ()
  match i, w'.methods with
    | .method _, m :: _ => if w.rule.readOpen == .no then judge i else w'.checkMethod m     -- as decided
    | _, _ => judge i
  match i with
  | .method _ =>   -- the method that is replaced counts too: callers were read with its result
    let all := { w' with methods := w'.methods.take 1 ++ w.methods }
    if w.rule.families == .again then all.agree else all.agree w'.methods.head?
  | .implement _ => w'.agree
  | _ => pure ()
  if w.rule.rejudge then for j in written do judge j
  return w'

/-- The world of `Dynamic{X}`, whose field `held` has the type `X`. -/
def World.start (rule : Rule) : World := { rule, types := [{ name := "Dynamic", params := ["X"], fields := [("held", .var "X")] }] }

/-- Accept the definitions in order, or say at the first fault what it is. -/
def load (rule : Rule) (program : List Item) : Checked World :=
  go (World.start rule) [] program
where
  go (w : World) (before : List Item) : List Item → Checked World
    | [] => .ok w
    | i :: rest => do go (← w.accept i before) (i :: before) rest

/-! ## The options -/

/-- **A, today:** a method is read once, each variable as one type. -/
def A : Rule := {}
/-- **B, checked where mixed** (finding 1161, parts 2 and 3, as worded). -/
def B : Rule := { atCall := true, entering := .oneType }
/-- **C, one type always:** a named variable, of a method or a membership, is no union. -/
def C : Rule := { oneType := .named, memberOneType := .named }
/-- **D, the author says:** B, and C where `@enforce_concrete_only T` is written. -/
def D : Rule := { B with oneType := .annotated }

/-! Each with what the search showed to be missing (the README, "What each option needs"). -/

/-- **B, repaired:** a later definition is judged against the earlier verdicts; where a type is forgotten, at `Any` too, the
trait's operations are checked at the value's own type; a box gives a box for the result `Self`. -/
def B' : Rule := { atCall := true, entering := .contract, rejudge := true, boxesAgain := true }
/-- **C, repaired:** a value of an unnamed variable's type is read at its bound; a box is in its trait only where `Self` is
alone, and gives a box for the result `Self`. -/
def C' : Rule := { C with openUnnamed := true, boxIsMember := false, boxesAgain := true }
/-- **D, repaired:** B repaired; an annotated variable stands for no type that holds a union either, and only the annotation
makes a pass final. -/
def D' : Rule := { B' with oneType := .annotated, deep := true }

/-! ## The statement -/

/-- Is the value one that a program can make: each field's value is in its field's type? Under a rule that looks at the places
where a type is forgotten, the line that makes the value is checked too. -/
def World.canMake (w : World) : Nat → Val → Bool
  | 0, _ => false
  | n+1, .obj t vs => w.isConcrete t && w.inBounds t && (w.fieldsOf t).length == vs.length && vs.all (w.canMake n) && (vs.zip (w.fieldsOf t)).all fun (v, _, ft) => w.sub v.type ft && (w.enter reading v.type ft) matches .ok _

/-- Is a pass final for this method, whatever it is called with? Under A and C for every method. Under B for none. Under D
(types as sets, §5) where each variable is annotated or bounded by a trait with `Self` alone, and each trait that types an
argument has `Self` alone; with `deep` only where each variable is annotated, and no trait types an argument. -/
def World.final (w : World) (m : Method) : Bool :=
  let alone := fun (t : Ty) => match t with | .app c [] => w.isConcrete t || (!w.rule.deep && (w.typeDef? c).any (·.kind == .trait) && w.selfAlone c) | _ => false
  match w.rule.atCall, w.rule.oneType with
  | false, _ => true
  | true, .annotated => m.vars.all (fun v => v.one || alone v.bound) && m.argTypes.all fun t => t.hasVar || alone t
  | true, _ => false

/-- For which calls the rule stands: where a pass is not final, for a call whose own line passes the check. -/
def World.standsFor (w : World) (m : Method) (args : List Val) : Bool :=
  w.final m || (w.answer reading m.fn (args.map Val.type)) matches .ok _

/-- **S4.** Take any program whose definitions are all accepted under the rule, and any call for which the rule stands. Once the
method is entered, the run never ends in "no method". A call that finds no method itself is the caller's fault, and `pick`
leaves it out. -/
def S4 (rule : Rule) : Prop :=
  ∀ (program : List Item) (w : World) (fn : String) (args : List Val) (m : Method) (σ : Solution) (n : Nat),
    load rule program = .ok w → args.all (w.canMake n) → w.pick fn (args.map Val.type) = .one m σ → w.standsFor m args →
    (w.runMethod n m σ.types args).lacksMethod = false

end TraitBound

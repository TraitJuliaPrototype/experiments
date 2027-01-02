/-!
# The language: types, expressions, methods, and the world they live in

The names are those of the glossary. Where Julia writes `Vec{T}`, the model writes `.app "Vec" [T]`.
-/
namespace TraitBound

/-- A type. Structs, abstract types, traits and boxes are all a name with parameters: `M` is `.app "M" []`, a box of the
trait `X` is `.app "Dynamic" [X]`. A variable (`T`) occurs only in signatures and bodies, never in the type of a value. -/
inductive Ty where
  | any
  | app (name : String) (params : List Ty)
  | union (a b : Ty)
  | var (name : String)
deriving Repr, Inhabited

mutual
/-- Written the same. (Lean can derive this, but not so that its kernel computes with it.) -/
def Ty.same : Ty → Ty → Bool
  | .any, .any => true
  | .app c as, .app d bs => c == d && Ty.sameAll as bs
  | .union a b, .union c d => a.same c && b.same d
  | .var x, .var y => x == y
  | _, _ => false
def Ty.sameAll : List Ty → List Ty → Bool
  | [], [] => true
  | a :: as, b :: bs => a.same b && Ty.sameAll as bs
  | _, _ => false
end
instance : BEq Ty := ⟨Ty.same⟩

/-- An expression: the body of a method, or an argument of a call at the top level. -/
inductive Ex where
  /-- an argument, by its name -/
  | arg (name : String)
  /-- `e.a` -/
  | field (e : Ex) (name : String)
  /-- `Vec{T}(x, y)`: a struct with its parameters written -/
  | new (type : Ty) (fields : List Ex)
  /-- `f(x, y)` -/
  | call (fn : String) (args : List Ex)
  /-- `x isa X ? yes : no`, where `x` is an argument -/
  | test (arg : String) (type : Ty) (yes no : Ex)
deriving Repr, Inhabited

mutual
def Ex.same : Ex → Ex → Bool
  | .arg x, .arg y => x == y
  | .field a x, .field b y => a.same b && x == y
  | .new t as, .new u bs => t == u && Ex.sameAll as bs
  | .call f as, .call g bs => f == g && Ex.sameAll as bs
  | .test x t a b, .test y u c d => x == y && t == u && a.same c && b.same d
  | _, _ => false
def Ex.sameAll : List Ex → List Ex → Bool
  | [], [] => true
  | a :: as, b :: bs => a.same b && Ex.sameAll as bs
  | _, _ => false
end
instance : BEq Ex := ⟨Ex.same⟩

/-- A variable of a `where`. `named := false` is the variable Julia makes for `Vec{<:Adds}`: no code can name it.
`one := true` is the author's `@enforce_concrete_only T`. -/
structure Var where
  name : String
  bound : Ty := .any
  named : Bool := true
  one : Bool := false
deriving Repr, BEq, Inhabited

/-- A method: `fn(params…)::result where {vars…} = body`. `plain` is Julia's own kind: no check reads it, no option restricts its
variables, and only its declared result is relied on. -/
structure Method where
  fn : String
  vars : List Var := []
  params : List (String × Ty)
  result : Ty := .any
  body : Ex
  plain : Bool := false
  /-- written in the block of an `@implement`, where nobody writes a `where` -/
  inBlock : Bool := false
deriving Repr, BEq, Inhabited

/-- What a type's name stands for. A stand-in is the fresh type that the check puts in a variable's place; it is `open`
where the check must not take it for one type; and `own` where it is one type, and that type may be a box. -/
inductive Kind where
  | struct | abstract | trait | standin | openStandin | own
deriving Repr, BEq, Inhabited

/-- `struct Vec{T} <: super; a::T; b::T; end`, or an abstract type, or a trait. `oneType`: the trait states that a `T` under it is one
type (E-1035). `also`: a trait's supertraits after the first. `bounds`: those of a struct's parameters, `struct Steps{T <: Num}`. -/
structure TypeDef where
  name : String
  params : List String := []
  kind : Kind := .struct
  super : Ty := .any
  fields : List (String × Ty) := []
  oneType : Bool := false
  also : List String := []
  bounds : List (String × Ty) := []
deriving Repr, BEq, Inhabited

/-- An operation that a trait states: `plus(x::Adds, y::Self)::Self`. The receiver is written `Self` too. -/
structure Operation where
  fn : String
  trait : String
  args : List Ty
  result : Ty
deriving Repr, BEq, Inhabited

/-- `@implement trait member where {vars…}`. `assumed` is the check's own, for a type that a test has just shown to be in the
trait: nobody has declared it yet. -/
structure Membership where
  trait : String
  member : Ty
  vars : List Var := []
  assumed : Bool := false
deriving Repr, BEq, Inhabited

/-- Whose variables stand for one type only, so that a method or a membership does not apply at a union. -/
inductive OneType where
  | nobody | annotated | named | all
deriving Repr, BEq, Inhabited

/-- What the check asks where a value enters a place typed by a trait or `Any`, and its type is forgotten. -/
inductive Entering where
  /-- nothing -/
  | free
  /-- at a trait: the membership's variables stand for one type each (finding 1161, part 3, as worded) -/
  | oneType
  /-- at a trait, and at `Any` for every trait it is in: the trait's operations are checked at the value's own type -/
  | contract
deriving Repr, BEq, Inhabited

/-- Which unions a membership's variable takes: as `memberOneType` says; or where the member's methods do, decided where the
membership is stated, or again at each later definition (`World.decide`). -/
inductive Families where
  | asRule | stated | again
deriving Repr, BEq, Inhabited

/-- For which checked methods the check itself finds whether a named variable takes unions (`World.decideMethod`). -/
inductive Inferred where
  | never | inBlocks | always
deriving Repr, BEq, Inhabited

/-- Which traits say that a `T` under them is one type (E-1035): none; those that state it, `S`; or those with an operation that has
`Self` at two places or at the type, `O`. With `arguments` a plain result `Self` beside the receiver is no second place. -/
inductive Says where
  | nobody | stated | operations | arguments
deriving Repr, BEq, Inhabited

/-- Whether the check reads a checked method's variable open, unless it is one type by its trait or by the annotation: no; all such
variables; or only those that stand inside another type, which are the ones that a call can bind to a union. -/
inductive ReadOpen where
  | no | all | inside
deriving Repr, BEq, Inhabited

/-- Which boxes are in their own trait: as `boxIsMember` says, or those of each trait that does not say "one type". A box hands on the
operations with `Self` alone among the arguments, and no other is an operation of a box. -/
inductive Boxes where
  | asRule | unlessOne
deriving Repr, BEq, Inhabited

/-- The choices that the options A to D make. The default is today's rule, A. -/
structure Rule where
  oneType : OneType := .nobody
  /-- the same for the variables of a membership -/
  memberOneType : OneType := .nobody
  /-- such a variable stands for no type that holds a union, a trait or `Any` as a parameter either: no `Vec{Union{M,S}}` -/
  deep : Bool := false
  /-- a call at known types where one is mixed is checked at the call's own types, through the methods it goes through -/
  atCall : Bool := false
  entering : Entering := .free
  /-- a definition is refused if an earlier verdict would fail with it -/
  rejudge : Bool := false
  /-- a box of any trait is a member of the trait (today), or only where the trait has `Self` alone -/
  boxIsMember : Bool := true
  /-- an operation with the plain result `Self`, at a box, gives a box again (today: the object that the member's method gives) -/
  boxesAgain : Bool := false
  /-- the check reads a value of an unnamed variable's type at the variable's bound, not as one type -/
  openUnnamed : Bool := false
  families : Families := .asRule
  inferred : Inferred := .never
  /-- a value read at an open variable's type is known as one of the variable's, and not only by the bound -/
  keepOpen : Bool := false
  says : Says := .nobody
  readOpen : ReadOpen := .no
  boxes : Boxes := .asRule
  /-- a one-type variable stands for no type that holds a union, `Any` or a trait as a parameter -/
  holdsNone : Bool := false
  /-- a one-type variable bounded by a trait stands for no box -/
  noBox : Bool := false
  /-- and with any other bound too, or none -/
  noBoxEver : Bool := false
  /-- a value of which only a trait, `Any` or an open variable is known goes to a one-type variable only if it cannot be one of the types
  that the two lines above shut out -/
  askKnown : Bool := false
  /-- an operation with `Self` at more places than the receiver is an operation of one type only: not of an open variable, a union or a box -/
  atOneType : Bool := false
  /-- the bound that only a struct states counts for a method's variable: in `f(s::Steps{T}) where {T}`, with `struct Steps{T <: Num}` -/
  byStruct : Bool := false
  /-- a struct's parameter under a trait that says "one type" is one type: there is no `Steps{Union{M,S}}` -/
  structsOne : Bool := false
  /-- traits §10.6 as a rule of dispatch: where the bound of a variable has an operation with `Self` at two places or at the type, it is no box.
  (The build does this in the check of a closed program alone.) -/
  boxedNever : Bool := false
deriving Repr, BEq, Inhabited

/-- A world: all that has been defined so far, and the rule it was accepted under. -/
structure World where
  rule : Rule := {}
  types : List TypeDef := []
  operations : List Operation := []
  members : List Membership := []
  methods : List Method := []
deriving Repr, Inhabited

/-- A value carries its full type, parameters included: `Vec{Union{M,S}}(M(), S())`. -/
inductive Val where
  | obj (type : Ty) (fields : List Val)
deriving Repr, BEq, Inhabited

def Val.type : Val → Ty | .obj t _ => t
def Val.fields : Val → List Val | .obj _ vs => vs

/-- The type `name` with no parameter. -/
def Ty.con (name : String) : Ty := .app name []
/-- The box of a trait: `Dynamic{X}`. -/
def Ty.box (trait : String) : Ty := .app "Dynamic" [.con trait]

mutual
/-- Put types in the place of variables. -/
def Ty.subst (σ : List (String × Ty)) : Ty → Ty
  | .any => .any
  | .app c ts => .app c (Ty.substAll σ ts)
  | .union a b => .union (a.subst σ) (b.subst σ)
  | .var x => (σ.lookup x).getD (.var x)
def Ty.substAll (σ : List (String × Ty)) : List Ty → List Ty
  | [] => []
  | t :: ts => t.subst σ :: Ty.substAll σ ts
end

mutual
def Ty.hasVar : Ty → Bool
  | .any => false
  | .app _ ts => Ty.anyVar ts
  | .union a b => a.hasVar || b.hasVar
  | .var _ => true
def Ty.anyVar : List Ty → Bool
  | [] => false
  | t :: ts => t.hasVar || Ty.anyVar ts
end

/-- The parts of a union; any other type is its own only part. -/
def Ty.parts : Ty → List Ty
  | .union a b => a.parts ++ b.parts
  | t => [t]

def World.typeDef? (w : World) (name : String) : Option TypeDef := w.types.find? (·.name == name)

/-- Do values have this very type? Structs, and the stand-in, which is read as one. -/
def World.isConcrete (w : World) : Ty → Bool
  | .app c _ => match w.typeDef? c with
    | some d => d.kind == .struct || d.kind == .standin || d.kind == .own
    | none => false
  | _ => false

def World.isStandin (w : World) : Ty → Bool
  | .app c _ => (w.typeDef? c).any fun d => d.kind == .standin || d.kind == .openStandin || d.kind == .own
  | _ => false

/-- **`Self` alone** (types as sets, §5) in one operation: it is the type of one plain argument, or of that and the plain
result, and appears nowhere else. -/
def selfAloneIn (args : List Ty) (result : Ty) : Bool :=
  args.filter Ty.hasVar == [.var "Self"] && (result == .var "Self" || !result.hasVar)
def World.aboveIn (w : World) : Nat → String → String → Bool
  | 0, trait, sub => trait == sub
  | n+1, trait, sub => trait == sub || (w.typeDef? sub).any fun d =>
    (match d.super with | .app c [] => w.aboveIn n trait c | _ => false) || d.also.any (w.aboveIn n trait ·)
/-- Is it the trait itself or a supertrait? Joining a trait joins its supertraits too, with their operations. -/
def World.isAbove (w : World) (trait sub : String) : Bool := w.aboveIn 8 trait sub
/-- `Self` is alone in every operation of the trait. -/
def World.selfAlone (w : World) (trait : String) : Bool :=
  (w.operations.filter (w.isAbove ·.trait trait)).all fun o => selfAloneIn o.args o.result

/-! ## One type, by the trait (E-1035) -/

/-- `Self` is the receiver's type and no other argument's. What the result says of it does not count. -/
def argsAlone (args : List Ty) : Bool := args.filter Ty.hasVar == [.var "Self"]
/-- **`Self` at two places or at the type,** as the build reads it (`_same_type_trait`, traits §14.1): two arguments name it, or the
receiver and the plain result (`one(a)::Self`), or an argument is the type itself (`zero(Self)`). -/
def sameType (args : List Ty) (result : Ty) : Bool := !argsAlone args || result == .var "Self"
/-- **Does the trait say that a `T` under it is one type?** Itself, or a trait above it. -/
def World.saysOne (w : World) (trait : String) : Bool := match w.rule.says with
  | .nobody => false
  | .stated => w.types.any fun d => d.oneType && w.isAbove d.name trait
  | .operations => w.operations.any fun o => sameType o.args o.result && w.isAbove o.trait trait
  | .arguments => w.operations.any fun o => !argsAlone o.args && w.isAbove o.trait trait
def isBox : Ty → Bool | .app "Dynamic" _ => true | _ => false
/-- Is the box of the trait in the trait? -/
def World.boxIn (w : World) (trait : String) : Bool := match w.rule.boxes with
  | .unlessOne => !w.saysOne trait
  | .asRule => w.rule.boxIsMember || w.selfAlone trait

end TraitBound

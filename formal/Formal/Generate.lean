import Formal.Stated
import Formal.Show
/-!
# The programs that the searches make

Shared by `Search.lean` and `StatedSearch.lean`: types, traits, signatures, bodies and values.
-/
namespace TraitBound.Generate
open TraitBound

def T : Ty := .var "T"
def M : Ty := .con "M"
def S : Ty := .con "S"
def X : Ty := .con "X"
def vec (t : Ty) : Ty := .app "Vec" [t]
def U : Ty := .union M S

/-- The traits tried: one operation `op`, by where `Self` stands. -/
def traits : List (String × List Ty × Ty) := [
  ("op", [.var "Self"], M), ("op", [.var "Self"], .var "Self"), ("op", [.var "Self", .var "Self"], .var "Self"), ("op", [.var "Self"], vec (.var "Self"))]

/-- `Type{T}`, a struct with no field here; its one value is the type `T` itself. -/
def typeOf (t : Ty) : Ty := .app "Type" [t]
/-- Traits that the first searches had not: an operation at the type, as `zero(T)` and `tryparse(T, …)` are, and one with `Self` inside
another argument (E-1035). -/
def moreTraits : List (String × List Ty × Ty) := [
  ("op", [typeOf (.var "Self")], M), ("op", [typeOf (.var "Self")], .var "Self"), ("op", [.var "Self", vec (.var "Self")], M)]
def atType (op : String × List Ty × Ty) : Bool := op.2.1.head? == some (typeOf (.var "Self"))

/-- `M`, `S` and `Vec`; the trait `X`; `M` and `S` are in it. -/
def start (op : String × List Ty × Ty) : List Item := (if atType op then [.struct "Type" ["T"] []] else []) ++ [.struct "M", .struct "S", .struct "Vec" ["T"] [("a", T), ("b", T)], .trait "X" [op]]
  ++ [M, S].flatMap fun t => [
    .method { fn := "op", params := (op.2.1.zip ["x", "y"]).map fun (a, x) => (x, a.subst [("Self", t)]), result := op.2.2.subst [("Self", t)],
              body := if op.2.2 == vec (.var "Self") then .new (vec t) [.arg "x", .arg "x"] else if op.2.2 == M then .new M [] else if atType op then .new t [] else .arg "x" },
    .implement { trait := "X", member := t }]

/-- The signatures tried: variables and arguments. -/
def signatures : List (List Var × List (String × Ty)) :=
  let free : Var := { name := "T" }
  let bound : Var := { name := "T", bound := X }
  let hidden := fun b : Ty => ({ name := "_1", bound := b, named := false } : Var)
  [free, bound].flatMap (fun v => [([v], [("v", vec T)]), ([v], [("x", T)]), ([v], [("x", T), ("y", T)]), ([v], [("v", vec T), ("x", T)])])
  ++ [([hidden X], [("v", vec (.var "_1"))]), ([hidden .any], [("v", vec (.var "_1"))]),
      ([], [("x", X)]), ([], [("x", .any)]), ([], [("v", vec U)]), ([], [("x", .box "X")]), ([], [("x", U)]), ([], [("v", vec X)]), ([], [("x", M), ("y", S)])]

/-- With an operation at the type: methods that are given the type. -/
def typeSignatures : List (List Var × List (String × Ty)) := [([{ name := "T" }], [("t", typeOf T)]), ([{ name := "T", bound := X }], [("t", typeOf T)])]

/-- All bodies of each size up to `k` that today's check reads without a fault. -/
partial def bodies (w : World) (env : Env Ty) (fns : List (String × Nat)) (k : Nat) : Array (List Ex) := Id.run do
  let fns := ("Vec", 2) :: fns
  let ok := fun e => (w.infer reading env e) matches .ok _
  -- `op(T)`, where `T` itself is an argument
  let atTypes : List Ex := if k > 0 && (w.typeDef? "Type").isSome && env.vars.any (·.1 == "T") then (fns.filter (·.2 == 1)).map fun (f, _) => .call f [.new (typeOf T) []] else []
  let mut out : Array (List Ex) := #[env.args.map fun (x, _) => .arg x]
  let narrowed := if k == 0 then [] else (env.args.flatMap fun (x, p) => [X, M].map fun t => (x, t, p.parts.map fun q => w.narrow q t)).filterMap fun (x, t, rs) =>
    match rs with
    | [some (w', q)] => if w.sub q t && w.sub (env.args.lookup x |>.getD .any) t then none else some (x, t, bodies w' { env with args := env.args.map fun (y, p) => (y, if x == y then q else p) } fns (k - 1))
    | [none] => none
    | _ => some (x, t, bodies w env fns (k - 1))
  for s in List.range k do
    let pairs := (List.range (s + 1)).flatMap fun i => (out[i]!).flatMap fun a => (out[s - i]!).map fun b => (a, b)
    let mut es : List Ex := (out[s]!).flatMap fun e => ["a", "b", "held"].map (.field e) ++ [.new (.box "X") [e]] ++ (fns.filter (·.2 == 1)).map fun (f, _) => .call f [e]
    if s == 0 then es := es ++ atTypes
    es := es ++ pairs.flatMap fun (a, b) => (if env.vars.any (·.1 == "T") then [.new (vec T) [a, b]] else []) ++ [.new (vec U) [a, b], .new (vec .any) [a, b]] ++ (fns.filter (·.2 == 2)).map fun (f, _) => .call f [a, b]
    for (x, t, yes) in narrowed do
      es := es ++ (List.range (s + 1)).flatMap fun i => (yes[i]!).flatMap fun a => (out[s - i]!).map fun b => .test x t a b
    out := out.push (es.filter ok)
  return out

/-- The declared result for what the check finds: the stand-in of `T` is `T`, and that of an unnamed variable is not known. -/
partial def written (t : Ty) : Ty :=
  match t with
  | .app "#T" _ => T
  | .app "#_1" _ => .any
  | .app c ts => if (ts.map written).any (· == .any) then .any else .app c (ts.map written)
  | .union a b => let a := written a; let b := written b; if a == .any || b == .any then .any else .union a b
  | t => t

/-- All methods named `fn` with bodies up to size `k` that today's check accepts, each with its size. -/
def methods (w : World) (fn : String) (fns : List (String × Nat)) (k : Nat) (sigs : Option (List (List Var × List (String × Ty))) := none) : List (Nat × Method) :=
  (sigs.getD (signatures ++ if (w.typeDef? "Type").isSome then typeSignatures else [])).flatMap fun (vars, params) =>
    let (w', σ) := w.withStandins vars
    let env : Env Ty := { args := params.map fun (x, t) => (x, t.subst σ), vars := σ }
    let bs := bodies w' env fns k
    (List.range (k + 1)).flatMap fun s => (bs[s]!).filterMap fun body => match w'.infer reading env body with
      | .ok r => some (s, { fn, vars, params, result := written r, body })
      | _ => none

/-- The values each method is called with. -/
def values (w : World) : List Val :=
  let m := Val.obj M []; let s := Val.obj S []
  let box := fun v => Val.obj (.box "X") [v]
  let mixed := Val.obj (vec U) [m, s]
  let vs := [m, s, .obj (vec M) [m, m], mixed, .obj (vec X) [m, s], box m, .obj (vec (.box "X")) [box m, box s], .obj (vec (.box "X")) [box m, box m], .obj (vec (vec U)) [mixed, mixed], box mixed, .obj (vec .any) [mixed, m], .obj (vec X) [mixed, m], .obj (vec (vec M)) [.obj (vec M) [m, m], .obj (vec M) [m, m]]]
  vs.filter (w.canMake depth)

/-- The membership of `Vec{T}` in the trait `X`, with the method that it needs. -/
def families (w : World) (op : String × List Ty × Ty) (k : Nat) (plain := false) : List (Nat × List Item) :=
  let at' := fun (v : Var) => ([v], (op.2.1.zip ["x", "y"]).map fun (a, x) => (x, a.subst [("Self", vec (.var v.name))]))
  let sigs := [{ name := "T" }, { name := "T", bound := X }].map at' ++ if plain then [{ name := "_1", named := false }, { name := "_1", bound := X, named := false }].map at' else []
  let ms := methods w "op" [("op", op.2.1.length)] k (some sigs)
  let ms := if plain then ms ++ ms.filterMap fun (s, m) => if m.vars.all (·.named) then some (s, { m with plain := true }) else none else ms
  ms.map fun (s, m) => (s, [.method { m with inBlock := !m.plain }, .implement { trait := "X", member := vec T, vars := m.vars.map fun v => { v with name := "T", named := true } }])

/-- Keep the smallest, and of one size the first. -/
def note (l : List (Nat × String)) (size : Nat) (s : Unit → String) : List (Nat × String) :=
  if l.length < 12 || l.any (·.1 > size) then
    let x := s ()
    -- one call for each set of definitions
    let definitions := fun (x : String) => "\n".intercalate (x.splitOn "\n").dropLast
    if l.any fun (_, y) => definitions x == definitions y then l else ((size, x) :: l).mergeSort (fun a b => a.1 ≤ b.1) |>.take 12
  else l

partial def Val.hasBox : Val → Bool | .obj t vs => (t.julia.splitOn "Dynamic").length > 1 || vs.any Val.hasBox
/-- The types `M`, `Union{M,S}`, … as values. -/
def typeValues : List Val := [M, S, U, vec M, vec U, X, .box "X", .any].map fun t => .obj (typeOf t) []
def hasBox (items : List Item) (args : List Val) : Bool := args.any Val.hasBox || items.any fun i => (i.julia.splitOn "Dynamic").length > 1

def text (items : List Item) (fn : String) (args : List Val) : String :=
  "\n".intercalate (items.map fun i => "      " ++ i.julia) ++ s!"\n      {fn}({commas (args.map Val.julia)})"


end TraitBound.Generate

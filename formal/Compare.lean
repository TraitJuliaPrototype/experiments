import Formal.Options
import Formal.Show
import Formal.Families
/-!
# The comparison with the build: random programs, and what the model says of them (E-1031)

    compare gen <seed> <from> <to>            programs of the seed, with the model's answers
    compare open <seed> <from> <to>           the same, and after each what option `Ci` says of its methods
    compare step <seed> <n> <path…>           all programs one step smaller than program n after the steps of the path

Every line is `<tag> <fields, separated by tabs>`. `build/compare.jl` reads them, asks the build the same, and makes a
disagreement small by `step`. One seed and number give one program, on any machine.
-/
namespace TraitBound

/-! ## Chance -/

abbrev Gen := StateM UInt64
def next : Gen Nat := do
  let s := (← get) + 0x9E3779B97F4A7C15
  set s
  let z := (s ^^^ (s >>> 30)) * 0xBF58476D1CE4E5B9
  let z := (z ^^^ (z >>> 27)) * 0x94D049BB133111EB
  return (z ^^^ (z >>> 31)).toNat
def below (n : Nat) : Gen Nat := do return (← next) % (max n 1)
def chance (percent : Nat) : Gen Bool := do return (← below 100) < percent
def one {α} [Inhabited α] (l : List α) : Gen α := do return l[← below l.length]?.getD default
/-- each with the probability given -/
def some' {α} (percent : Nat) (l : List α) : Gen (List α) := l.filterM fun _ => chance percent
/-- one of a list with weights -/
def weighted {α} [Inhabited α] (l : List (Nat × α)) : Gen α := do
  let mut k ← below (l.map (·.1)).sum
  for (w, a) in l do
    if k < w then return a
    k := k - w
  return default

/-! ## A program -/

structure Prog where
  /-- is the module fully typed: then no signature holds an abstract type and no result is `Any` (the build's rule 6) -/
  full : Bool := true
  items : List Item := []
  calls : List (String × List Val) := []
  subs : List (Ty × Ty) := []
deriving Inhabited

def T : Ty := .var "T"
def Q : Ty := .var "Q"
def Self : Ty := .var "Self"
def c (x : String) : Ty := .con x
def M : Ty := c "M"
def S : Ty := c "S"
def vec (t : Ty) : Ty := .app "Vec" [t]
def oneT (t : Ty) : Ty := .app "One" [t]
def U : Ty := .union M S

def Item.name : Item → String
  | .struct n .. | .abstract n .. | .trait n .. => n
  | .method m => m.fn
  | .implement m => m.trait
def Item.judged : Item → Bool | .method _ | .implement _ => true | _ => false

/-- The world's types: `M`, `S`, `Vec{T}` always; an abstract type with a struct below it, `One{T}`, a struct with a typed field
by chance. -/
def drawTypes : Gen (List Item) := do
  let ab ← chance 45
  let am ← chance 25
  let mut l := [Item.struct "M", .struct "S" [] [] (if ab && (← chance 30) then c "Ab" else .any)]
  if ab then l := [.abstract "Ab"] ++ l ++ [.struct "K" [] [] (c "Ab")]
  if am then l := .abstract "Am" ["T"] :: l
  let under := fun (b : Bool) => if am && b then Ty.app "Am" [T] else .any
  l := l ++ [.struct "Vec" ["T"] [("a", T), ("b", T)] (under (← chance 50))]
  if ← chance 40 then l := l ++ [.struct "One" ["T"] [("a", T)] (under (← chance 50))]
  return l

/-- Where `Self` stands in an operation. -/
def shapes : List (List Ty × Ty) := [([Self], M), ([Self], Self), ([Self, Self], Self), ([Self, Self], M), ([Self], vec Self), ([Self, M], Self), ([Self, M], M)]

def drawTraits : Gen (List Item) := do
  let mut l := []
  for x in ["X", "Y"].take (1 + (← below 2)) do
    let k ← weighted [(4, 1), (1, 2)]
    let mut ops := []
    for o in (List.range k) do ops := ops ++ [(x.toLower ++ "op" ++ toString o, ← one shapes)]
    l := l ++ [Item.trait x ops]
  return l

def names (w : World) (k : Kind) : List String := (w.types.filter fun d => d.kind == k && d.params.isEmpty).map (·.name) |>.reverse
def has (w : World) (x : String) : Bool := (w.typeDef? x).isSome

/-- Types without a variable, for parameters, tests and questions. -/
def drawType (w : World) (full : Bool) (deep : Nat := 2) : Gen Ty := do
  let inner : Unit → Gen Ty := fun _ => match deep with | 0 => return M | _ => one ([M, S, U, .any] ++ (names w .trait).flatMap fun x => [c x, .box x])
  match ← weighted [(6, 0), (3, 1), (4, 2), (3, 3), (3, 4), (1, 5), (if full then 0 else 3, 6), (2, 7)] with
  | 0 => return c (← one (names w .struct |>.filter (· != "Dynamic")))
  | 1 => return U
  | 2 => return vec (← inner ())
  | 3 => return c (← one (names w .trait))
  | 4 => return .box (← one (names w .trait))
  | 5 => return .any
  | 6 => if has w "Ab" then return c "Ab" else if has w "Am" then return .app "Am" [← inner ()] else return M
  | _ => if has w "One" then return oneT (← inner ()) else return vec (vec (← inner ()))

/-- A signature: variables and arguments. The types are those of the search, and more. -/
def drawSignature (w : World) (full : Bool) (arity : Nat) : Gen (List Var × List (String × Ty)) := do
  let bounds : List (Nat × Ty) := [(5, .any), (5, c (← one (names w .trait)))] ++ (if has w "Ab" && !full then [(2, c "Ab")] else []) ++ [(1, U)]
  let bt ← weighted bounds
  let bq ← weighted bounds
  let mut ps : List (String × Ty) := []
  let mut hidden : List Var := []
  for i in List.range arity do
    let x := ["x", "y", "z"][i]!
    let wrap := fun (t : Ty) => do if has w "One" && (← chance 35) then return oneT t else return vec t
    let t ← match ← weighted [(6, 0), (5, 1), (if arity > 1 then 2 else 0, 2), (3, 3), (9, 4), (1, 5)] with
      | 0 => pure T
      | 1 => wrap T
      | 2 => if ← chance 50 then pure Q else wrap Q
      | 3 =>
        let b ← weighted ((2, Ty.any) :: bounds)
        let v := s!"_{i}"
        hidden := hidden ++ [{ name := v, bound := b, named := false }]
        wrap (.var v)
      | 4 => drawType w full
      | _ => pure (vec (vec T))
    ps := ps ++ [(x, t)]
  let used := fun (x : String) => ps.any fun (_, t) => t.subst [(x, .any)] != t
  let vars := [({ name := "T", bound := bt } : Var), { name := "Q", bound := bq }].filter fun v => used v.name
  return (vars ++ hidden, ps)

/-- A body of about the size given: what may stand in it are the arguments, fields, structs, calls and tests. -/
partial def drawBody (w : World) (full : Bool) (env : Env Ty) (named : List String) (fns : List (String × Nat)) (k : Nat) : Gen Ex := do
  let arg : Gen Ex := return .arg (← one (env.args.map (·.1)))
  if k == 0 then arg else
  let sub := fun (k : Nat) => drawBody w full env named fns k
  match ← weighted [(4, 0), (3, 1), (7, 2), (2, 3), (1, 4)] with
  | 0 => return .field (← sub (k - 1)) (← one ["a", "b"])
  | 1 =>
    let t ← if !named.isEmpty && (← chance 60) then pure (Ty.var (← one named)) else drawType w full 0
    let i ← below k
    if has w "One" && (← chance 40) then return .new (oneT t) [← sub (k - 1)] else return .new (vec t) [← sub i, ← sub (k - 1 - i)]
  | 2 =>
    let (f, n) ← one (("Vec", 2) :: fns ++ fns)
    let mut es := []
    for _ in List.range n do es := es ++ [← sub ((k - 1) / n)]
    return .call f es
  | 3 => 
    let x ← one (env.args.map (·.1))
    let t ← drawType w full 0
    let i ← below k
    return .test x t (← sub i) (← sub (k - 1 - i))
  | _ => return .new (.box (← one (names w .trait))) [← sub (k - 1)]

/-- The declared result for what the check finds: the stand-in of `T` is `T`, that of an unnamed variable its bound. -/
partial def written (w : World) (vars : List Var) (t : Ty) : Ty :=
  match t with
  | .app c [] => if c.startsWith "#" then (match vars.find? (fun v => "#" ++ v.name == c) with | some v => if v.named then .var v.name else v.bound | none => .any) else t
  | .app c ts => if ts.any (fun t => match t with | .app c [] => c.startsWith "#_" | _ => false) then .any else .app c (ts.map (written w vars))
  | .union a b => let a := written w vars a; let b := written w vars b; if a == .any || b == .any then .any else .union a b
  | t => t

/-- May the type be a result in a fully typed module? -/
partial def World.declarable (w : World) : Ty → Bool
  | .any => false
  | .app c ts => ((w.typeDef? c).all fun d => d.kind != .abstract) && ts.all w.declarable
  | .union a b => w.declarable a && w.declarable b
  | .var _ => true

/-- A method with this signature: of a few bodies the first that the check reads without a fault, now and then any. -/
def drawMethod (w : World) (full : Bool) (fn : String) (sig : List Var × List (String × Ty)) (fns : List (String × Nat)) (result : Option Ty := none) : Gen (Option Method) := do
  let (vars, params) := sig
  let (w', σ) := w.withStandins vars
  let env : Env Ty := { args := params.map fun (x, t) => (x, t.subst σ), vars := σ }
  let named := (vars.filter (·.named)).map (·.name)
  if full && params.any (fun (_, t) => t != .any && !w.declarable t) then return none
  let anyway ← chance 6
  for _ in List.range 12 do
    let e ← drawBody w full env named fns (← weighted [(2, 0), (4, 1), (4, 2), (2, 3)])
    let r := w'.infer reading env e
    let t ← match result, r with
      | some t, _ => pure t
      | none, .ok r => if ← chance 88 then pure (written w' vars r) else drawType w full
      | none, .error _ => drawType w full
    if full && !w.declarable t then continue
    let good := match result, r with | _, .error _ => false | some t, .ok r => r.parts.all (w'.goesTo · (t.subst σ)) | none, _ => true
    if good || anyway then return some { fn, vars, params, result := t, body := e }
  return none

/-- May the method be added: no other has its signature, and mostly none whose result it breaks? -/
def fitsIn (w : World) (m : Method) : Gen Bool := do
  let others := w.methods.filter (·.fn == m.fn)
  if others.any (w.sameSignature · m) then return false
  let pair := others.any fun o => ({ w with methods := [o, m] }).agree matches .error _
  if pair then chance 5 else return true

/-- A membership and the methods that it needs; now and then one is missing. -/
def drawMember (w : World) (full : Bool) (fns : List (String × Nat)) : Gen (List Item) := do
  let x ← one (names w .trait)
  let b : Var := { name := "T", bound := ← weighted [(3, Ty.any), (3, c (← one (names w .trait))), (1, U)] }
  let (member, vars) ← weighted [(5, (c (← one (names w .struct |>.filter (· != "Dynamic"))), [])), (3, (vec T, [b])), (if has w "One" then 2 else 0, (oneT T, [b])), (1, (vec M, [])), (1, (vec U, []))]
  let mut l := []
  if w.members.any (fun m => m.trait == x && m.member == member) then return []
  for o in w.operations.reverse do
    if o.trait == x && !(← chance (if vars.isEmpty then 5 else 1)) then
      let at' := fun (t : Ty) => t.subst [("Self", member)]
      let params := (["x", "y"].zip o.args).map fun (x, t) => (x, at' t)
      -- mostly a body made for it, else whatever the check takes
      let m ← if ← chance 50 then drawMethod w full o.fn (vars, params) fns (some (at' o.result)) else pure none
      let plain : Ex := if o.result == vec Self then .new (vec member) [.arg "x", .arg "x"] else if o.result == M then .new M [] else .arg "x"
      let m := m.getD { fn := o.fn, vars, params, result := at' o.result, body := plain }
      if ← fitsIn w m then l := l ++ [Item.method m]
  -- the build takes a family without its method (E-1031), and the model does not: few of these
  if !vars.isEmpty && l.length < (w.operations.filter (·.trait == x)).length && !(← chance 5) then return l
  return l ++ [.implement { trait := x, member, vars }]

partial def Val.depth : Val → Nat | .obj _ vs => 1 + (vs.map Val.depth).foldl max 0

/-- Values: every struct without fields, and some made of them. -/
def drawValues (w : World) : Gen (List Val) := do
  let small := (names w .struct |>.filter (· != "Dynamic")).map fun x => Val.obj (c x) []
  let mut vs := small
  for _ in List.range 16 do
    let t ← match ← weighted [(5, 0), (3, 1), (2, 2)] with
      | 0 => do pure (vec (← weighted [(3, M), (1, S), (4, U), (2, c (← one (names w .trait))), (2, .box (← one (names w .trait))), (1, .any), (1, vec M), (1, vec U)]))
      | 1 => pure (Ty.box (← one (names w .trait)))
      | _ => do
        let t ← weighted [(3, M), (2, U), (2, c (← one (names w .trait))), (1, .box (← one (names w .trait)))]
        pure (if has w "One" then oneT t else vec M)
    -- fill its fields from what there is
    let mut args := []
    for (_, ft) in w.fieldsOf t do
      let fit := vs.filterMap fun v => match w.place v ft with | .yes v => if v.depth < 4 then some v else none | _ => none
      if !fit.isEmpty then args := args ++ [← one fit]
    let v := Val.obj t args
    if args.length == (w.fieldsOf t).length && !vs.contains v then vs := vs ++ [v]
  return vs

def draw : Gen Prog := do
  let full ← chance 75
  let mut items := (← drawTypes) ++ (← drawTraits)
  let mut w := items.foldl World.add (World.start A)
  let mut fns : List (String × Nat) := []
  let ops := fun (w : World) => w.operations.map fun o => (o.fn, o.args.length)
  -- a helper first, then memberships, then the methods that overlap
  let plan ← weighted [(2, ["m", "m", "f", "f", "g"]), (2, ["h", "m", "m", "f", "f", "g", "g"]), (2, ["m", "m", "m", "f", "f", "f"]), (2, ["h", "h", "m", "m", "m", "f", "f", "g"]), (1, ["m", "f", "m", "f", "g"])]
  for p in plan do
    if p == "m" then
      for i in ← drawMember w full fns do
        -- what the check refuses at a membership is not in the world
        if i matches .implement _ then
          items := items ++ [i]
          if (w.add i).checkMember (match i with | .implement m => m | _ => default) matches .ok _ then w := w.add i
        else items := items ++ [i]; w := w.add i
    else
      let n ← match fns.lookup p with | some n => pure n | none => weighted [(5, 1), (5, 2), (1, 3)]
      if let some m ← drawMethod w full p (← drawSignature w full n) (ops w ++ fns) then
        if !(← fitsIn w m) then continue
        items := items ++ [.method m]; w := w.add (.method m)
        if (fns.lookup p).isNone then fns := fns ++ [(p, n)]
  let vs ← drawValues w
  let mut calls := []
  for (f, n) in fns ++ fns ++ ops w do
    for _ in List.range 4 do
      let mut args := []
      -- mostly a call that some method takes
      for _ in List.range (if ← chance 80 then 12 else 1) do
        if args.isEmpty || (w.pick f (args.map Val.type)) matches .none then
          args := []
          for _ in List.range n do args := args ++ [← one vs]
      if !calls.contains (f, args) then calls := calls ++ [(f, args)]
  let mut subs := []
  for _ in List.range 12 do subs := subs ++ [(← if ← chance 30 then pure (← one vs).type else drawType w false, ← drawType w false)]
  return { full, items, calls, subs := subs.eraseDups }

def program (seed n : Nat) : Prog := (draw.run (UInt64.ofNat (seed * 1000003 + n) * 0xD1342543DE82EF95)).1

/-! ## What the model says -/

def faultText : Fault → String
  | .unanswered f ts => s!"no method: {f}({commas (ts.map Ty.julia)})"
  | .result f t => s!"result of {f}: {t.julia}"
  | .field t x => s!"no field {x} in {t.julia}"
  | .forgotten a b => s!"forgotten {a.julia} at {b.julia}"
  | .earlier f => s!"earlier {f}"
  | .outOfFuel => "fuel"

/-- The whole program, as a module of the build: a membership is judged where it stands, and one that is refused is not there;
the methods are judged at the module's end. -/
def Prog.judge (p : Prog) : World × List (Option String) := Id.run do
  let mut w := World.start A
  let mut at' : List (Option String) := []
  for i in p.items do
    match i with
    | .implement m => match (w.add i).checkMember m with
      | .ok _ => w := w.add i; at' := at' ++ [none]
      | .error e => at' := at' ++ [some (faultText e)]
    | _ => w := w.add i; at' := at' ++ [none]
  let world := w
  let out := (p.items.zip at').map fun (i, r) => match i with
    | .method m => if !world.methods.contains m then some "replaced" else match world.checkMethod m with
      | .error e => some (faultText e)
      | .ok _ => none
    | _ => r
  return (world, out)

def tab (l : List String) : String := "\t".intercalate l

def Prog.text (p : Prog) (id : String) : String := Id.run do
  let (w, verdicts) := p.judge
  let mut l := [tab ["PROGRAM", id, if p.full then "full" else "plain"]]
  for (i, r) in p.items.zip verdicts do
    l := l ++ [tab [if i.judged then (if i matches .method _ then "METHOD" else "MEMBER") else "TYPE", match r with | none => "taken" | some e => if e == "replaced" then e else if e.endsWith "fuel" then "fuel" else "refused", r.getD "", i.julia]]
  -- two methods whose results do not fit where one is narrower: the fault is of the two, not of one
  for (i, k) in p.items.zipIdx do
    for (j, l') in p.items.zipIdx do
      if let .method a := i then if let .method b := j then
        if a.fn == b.fn && a != b && w.methods.contains a && w.methods.contains b then
          if k < l' && (w.narrower a b || w.narrower b a) then l := l ++ [tab ["NARROWER", toString (k + 1), toString (l' + 1)]]
          if let .error e := ({ w with methods := [b] }).agreeAt a then l := l ++ [tab ["PAIR", toString (k + 1), toString (l' + 1), faultText e]]
  for (f, args) in p.calls do
    let ts := args.map Val.type
    let which := match w.pick f ts with
      | .none => "none" | .tied => "tied" | .fuel => "fuel"
      | .one m _ => match p.items.zipIdx.find? fun (i, _) => i == .method m with | some (_, k) => toString (k + 1) | none => "box"
    let out := match w.call 80 f args with
      | .value v => "value " ++ v.julia
      | .noMethod g _ => if g == "convert" then "convert" else "nomethod " ++ g
      | .inPlain g _ => "plain " ++ g   -- no method is plain here
      | .tied g _ => "tied " ++ g
      | .wrongResult .. => "convert"
      | .noField .. => "nofield"
      | .outOfFuel => "fuel"
    l := l ++ [tab ["CALL", which, out, f, commas (args.map Val.julia)]]
  for (a, b) in p.subs do
    l := l ++ [tab ["SUB", if w.sub a b then "1" else "0", if w.sub₀ a b then "1" else "0", a.julia, b.julia]]
  return "\n".intercalate (l ++ ["END"])

/-- What option `Ci` ("C by need") says of each method: its line, and the variables that take a union there, each beside those before it (E-1034,
`implementation/open/agree.jl`). A membership that today's rule refuses is left out. -/
def Prog.openings (p : Prog) : String := Id.run do
  let (_, verdicts) := p.judge
  let w := (p.items.zip verdicts).foldl (init := World.start Ci) fun w (i, r) => if i matches .implement _ && r.isSome then w else w.add i
  let mut l := []
  for (i, k) in p.items.zipIdx do
    if let .method m := i then l := l ++ [tab ["OPEN", toString (k + 1), ",".intercalate (((w.decideMethod m).vars.filter fun v => v.named && !v.one).map (·.name))]]
  return "\n".intercalate (l ++ ["ENDOPEN"])

/-! ## One step smaller -/

partial def Ty.smaller : Ty → List Ty
  | .any => []
  | .app c ts => (if c == "Dynamic" then [] else ts.filter (fun t => !(t matches .any))) ++ (if c == "Dynamic" then [] else (List.range ts.length).flatMap fun i => (ts[i]!).smaller.map fun t => .app c (ts.set i t))
  | .union a b => [a, b]
  | .var _ => []
partial def Ex.smaller : Ex → List Ex
  | .arg _ => []
  | .field e x => [e] ++ e.smaller.map (.field · x)
  | .new t es => es ++ t.smaller.map (.new · es) ++ (List.range es.length).flatMap fun i => (es[i]!).smaller.map fun e => .new t (es.set i e)
  | .call f es => es ++ (List.range es.length).flatMap fun i => (es[i]!).smaller.map fun e => .call f (es.set i e)
  | .test x t a b => [a, b] ++ t.smaller.map (.test x · a b) ++ a.smaller.map (.test x t · b) ++ b.smaller.map (.test x t a ·)
partial def Val.smaller (w : World) : Val → List Val
  | .obj t vs => vs ++ (if t matches .app "Dynamic" _ then [] else t.smaller.filterMap fun t => if (w.fieldsOf t).length == vs.length then some (.obj t vs) else none) ++ (List.range vs.length).flatMap fun i => ((vs[i]!).smaller w).map fun v => .obj t (vs.set i v)

partial def Ty.names : Ty → List String | .var x => [x] | .app _ ts => ts.flatMap Ty.names | .union a b => a.names ++ b.names | .any => []
partial def Ex.names : Ex → List String
  | .arg _ => [] | .field e _ => e.names | .new t es => t.names ++ es.flatMap Ex.names | .call _ es => es.flatMap Ex.names | .test _ t a b => t.names ++ a.names ++ b.names
def Method.smaller (m : Method) : List Method :=
  List.filter (fun m => (m.result.names ++ m.body.names).all fun x => m.vars.any (·.name == x)) <| m.body.smaller.map (fun e => { m with body := e })
  ++ (m.vars.filter (·.bound != .any)).map (fun v => { m with vars := m.vars.map fun u => if u.name == v.name then { u with bound := .any } else u })
  ++ m.result.smaller.map (fun t => { m with result := t })
  ++ (List.range m.params.length).flatMap fun i => let (x, t) := m.params[i]!
      (t.smaller ++ (if t == M then [] else [M])).map fun t =>
        let ps := m.params.set i (x, t)
        { m with params := ps, vars := m.vars.filter fun v => ps.any fun (_, t) => t.subst [(v.name, .any)] != t }

partial def Ty.uses (x : String) : Ty → Bool
  | .app c ts => c == x || ts.any (Ty.uses x)
  | .union a b => a.uses x || b.uses x
  | _ => false
partial def Ex.uses (x : String) : Ex → Bool
  | .arg _ => false
  | .field e _ => e.uses x
  | .new t es => t.uses x || es.any (Ex.uses x)
  | .call f es => f == x || es.any (Ex.uses x)
  | .test _ t a b => t.uses x || a.uses x || b.uses x
def Item.uses (x : String) : Item → Bool
  | .struct _ _ fs s => s.uses x || fs.any fun (_, t) => t.uses x
  | .abstract _ _ s => s.uses x
  | .trait _ ops => ops.any fun (_, as, r) => r.uses x || as.any (Ty.uses x)
  | .method m => m.body.uses x || m.result.uses x || m.params.any (fun (_, t) => t.uses x) || m.vars.any fun v => v.bound.uses x
  | .implement m => m.trait == x || m.member.uses x || m.vars.any fun v => v.bound.uses x
partial def Val.uses (x : String) : Val → Bool | .obj t vs => t.uses x || vs.any (Val.uses x)

def Item.smaller : Item → List Item
  | .method m => m.smaller.map .method
  | .implement m => (m.vars.filter (·.bound != .any)).map fun v => .implement { m with vars := m.vars.map fun u => if u.name == v.name then { u with bound := .any } else u }
  | .struct c ps fs s => if s == .any then [] else [.struct c ps fs .any]
  | .trait x ops => if ops.length > 1 then (List.range ops.length).map fun i => .trait x (ops.eraseIdx i) else
      ops.flatMap fun (f, as, r) => if r.hasVar then [.trait x [(f, as, M)]] else []
  | .abstract .. => []

/-- All programs one step smaller. Large steps first. A type goes only when nothing names it. -/
def Prog.smaller (p : Prog) : List Prog := Id.run do
  let n := p.items.length
  let mut l := []
  -- one question alone, or none
  if p.calls.length + p.subs.length > 1 then
    l := l ++ [{ p with calls := [], subs := [] }] ++ (p.calls.map fun c => { p with calls := [c], subs := [] }) ++ p.subs.map fun s => { p with calls := [], subs := [s] }
  else if p.calls.length + p.subs.length == 1 then l := l ++ [{ p with calls := [], subs := [] }]
  for i in List.range n do
    let item := p.items[i]!
    let gone := { p with items := p.items.eraseIdx i }
    if item.judged || !(gone.items.any (Item.uses item.name ·) || p.calls.any (fun (_, vs) => vs.any (Val.uses item.name)) || p.subs.any fun (a, b) => a.uses item.name || b.uses item.name) then l := l ++ [gone]
  for i in List.range n do
    for j in (p.items[i]!).smaller do l := l ++ [{ p with items := p.items.set i j }]
  if let [(f, vs)] := p.calls then
    let w := p.items.foldl World.add (World.start A)
    for i in List.range vs.length do
      for v in (vs[i]!).smaller w do if w.canMake depth v then l := l ++ [{ p with calls := [(f, vs.set i v)] }]
  if let [(a, b)] := p.subs then l := l ++ a.smaller.map (fun a => { p with subs := [(a, b)] }) ++ b.smaller.map (fun b => { p with subs := [(a, b)] })
  return l

end TraitBound
open TraitBound

def main (argv : List String) : IO Unit := do
  match argv with
  | "gen" :: rest =>
    let [seed, a, b] := rest.map String.toNat! | throw <| IO.userError "gen <seed> <from> <to>"
    for n in List.range' a (b - a) do IO.println ((program seed n).text s!"{seed}.{n}")
  | "open" :: rest =>
    let [seed, a, b] := rest.map String.toNat! | throw <| IO.userError "open <seed> <from> <to>"
    for n in List.range' a (b - a) do IO.println ((program seed n).text s!"{seed}.{n}" ++ "\n" ++ (program seed n).openings)
  | "step" :: seed :: n :: path =>
    let mut p := program seed.toNat! n.toNat!
    for k in path do p := p.smaller[k.toNat!]?.getD default
    IO.println (p.text s!"{seed}.{n}")
    for (q, k) in p.smaller.zipIdx do IO.println (q.text (toString k))
  | _ => throw <| IO.userError "gen or step"

import Formal.Generate
/-!
# The search for the rule "the trait says that its `T` is one type" (E-1035)

The programs are those of `Search.lean`: made once by today's rule, then given to every option. An option is a rule and a change of the
program: the trait with or without its statement, a method with or without the annotation, a trait with one more operation.

    stated <part> <parts> <size of f> <size of what is before it> <size of what is after it> <options> <shapes>

A name's `-` and `+` say that the trait does not state it, or does; `t`, that a tool writes the annotations where the check asks for one. The options are a set by name (`sets`, below). The shapes are those of `Search.lean`; `types` takes the traits with an operation at the type
and with `Self` inside another argument. It prints for the part's programs
- `COUNT`: for each option what `Search.lean` counts, and `unstable`: verdicts of earlier definitions that a later one changes;
- `PAIR`: for two options what became of the programs and the calls of the first one under the second;
- `KIND`: with `f` alone, for each option and kind of signature how many methods it accepts;
- `AGAINST`: the smallest programs of each sort.
-/
open TraitBound Generate
open TraitBound.Known (tool Anow)

/-! ## Changes of a program -/

abbrev Change := Item → List Item
def same : Change := fun i => [i]
def Change.then (a b : Change) : Change := fun i => (a i).flatMap b
/-- The trait states that a `T` under it is one type. -/
def saying : Change
  | .trait x ops _ supers => [.trait x ops true supers]
  | i => [i]
/-- The author annotates every variable of the checked methods named. -/
def annotating (fns : List String) : Change
  | .method m => [.method (if fns.contains m.fn && !m.plain then { m with vars := m.vars.map fun v => { v with one := v.named } } else m)]
  | i => [i]

/-- One more operation `op2` of the trait: with a default, or with a method for each member written beside it. -/
structure Growth where
  name : String
  args : List Ty
  result : Ty
  default : Option Method := none
  /-- the member's method, at a type -/
  member : Ty → List Var → Option Method := fun _ _ => none
def Self : Ty := .var "Self"
def Tx : List Var := [{ name := "T", bound := X }]
def growths : List Growth :=
  let one := fun (vs : List Var) => vs.map fun v => { v with one := true }
  let at2 := fun (t : Ty) (vs : List Var) (body : Ex) (result : Ty) => ({ fn := "op2", vars := vs, params := [("x", t), ("y", t)], result, body } : Method)
  let mk := Ex.new M []
  [ { name := "alone", args := [Self], result := M, default := some { fn := "op2", params := [("x", X)], result := M, body := mk } },
    { name := "again", args := [Self], result := Self, default := some { fn := "op2", vars := Tx, params := [("x", T)], result := T, body := .arg "x" } },
    { name := "two", args := [Self, Self], result := M, default := some (at2 T Tx mk M) },
    { name := "twoX", args := [Self, Self], result := M, default := some (at2 X [] mk M) },
    { name := "twoone", args := [Self, Self], result := vec Self, default := some (at2 T (one Tx) (.call "Vec" [.arg "x", .arg "y"]) (vec T)) },
    { name := "type", args := [typeOf Self], result := M, default := some { fn := "op2", vars := Tx, params := [("t", typeOf T)], result := M, body := mk } },
    { name := "nodefault1", args := [Self], result := M, member := fun t vs => some { fn := "op2", vars := vs, params := [("x", t)], result := M, body := mk } },
    { name := "nodefault2", args := [Self, Self], result := M, member := fun t vs => some (at2 t vs mk M) },
    { name := "nodefault2one", args := [Self, Self], result := M, member := fun t vs => some (at2 t (one vs) mk M) } ]
def growing (g : Growth) : Change
  | .trait x ops one supers => [.trait x (ops ++ [("op2", g.args, g.result)]) one supers] ++ g.default.toList.map .method
  | .implement m => (g.member m.member m.vars).toList.map .method ++ [.implement m]
  | i => [i]
/-- The struct `Type` is needed where an operation is at the type. -/
def withType : Change
  | .struct "M" [] [] .any [] => [.struct "Type" ["T"] [], .struct "M"]
  | i => [i]

/-! ## The options -/

structure Opt where
  name : String
  rule : Rule
  change : Change := same
deriving Inhabited

def inside (r : Rule) : Rule := { r with readOpen := .inside }
/-- The boxes by the unions note's §8: a box is in its trait only where `Self` is alone. -/
def byUse (r : Rule) : Rule := { r with boxes := .asRule, boxIsMember := false }

/-- S with the trait's statement and without, O; each as written and with the annotations written by a tool. -/
def forms (s o : Rule) (mark : String) : List Opt := [
  ⟨s!"S{mark}-", s, same⟩, ⟨s!"S{mark}-t", tool s, same⟩, ⟨s!"S{mark}+", s, saying⟩, ⟨s!"S{mark}+t", tool s, saying⟩, ⟨s!"O{mark}", o, same⟩, ⟨s!"O{mark}t", tool o, same⟩]
def subsets : List (String × List String) := [("f", ["f"]), ("g", ["g"]), ("op", ["op"]), ("fg", ["f", "g"]), ("fop", ["f", "op"]), ("gop", ["g", "op"]), ("all", ["f", "g", "op"])]

/-- The sets of options, and the pairs compared. The first option is today's rule: a call is right if it is right there. -/
def sets (set : String) : List Opt × List (String × String) :=
  let today : Opt := ⟨"A", A, same⟩
  let old : List Opt := [today, ⟨"C'", C', same⟩, ⟨"Cf", Cf, same⟩, ⟨"Ck", Ck, same⟩, ⟨"Ci", Ci, same⟩]
  match set with
  -- does the column `unstable` see anything? Under B without its repair a later method breaks an earlier verdict (1266)
  | "control" => ([today, ⟨"B", B, same⟩, ⟨"B'", B', same⟩, ⟨"S'-t", tool S', same⟩], [])
  | "worded" => ([today] ++ forms S₀ O₀ "0", [])
  -- beside the options of `Search.lean`; `i`: only a variable inside another type is read open
  | "table" => (old ++ forms S' O' "'" ++ forms (inside S') (inside O') "i", [("Ci", "S'-t"), ("Ci", "Si-t"), ("Ci", "S'+t"), ("Ci", "O't"), ("S'-", "S'-t"), ("S'-t", "Si-t")])
  -- `x`: a one-type variable is no box, whatever its bound; `1`: the options of C with the rule for a second `Self`
  -- `h`: a one-type variable holds no union; `u`: the boxes by the unions note's §8; `n`: an operation with the result `Self` gives no box; `a`: O by the arguments alone
  | "others" => ([today, ⟨"Ci", Ci, same⟩] ++ forms Sh Oh "h" ++ forms (byUse S') (byUse O') "u" ++ forms { S' with boxesAgain := false } { O' with boxesAgain := false } "n"
      ++ [⟨"Oa", { O' with says := .arguments }, same⟩, ⟨"Oat", tool { O' with says := .arguments }, same⟩, ⟨"Oan", { O' with says := .arguments, boxesAgain := false }, same⟩]
      ++ forms { S' with noBoxEver := true } { O' with noBoxEver := true } "x" ++ [⟨"C'1", { C' with atOneType := true }, same⟩, ⟨"Cf1", { Cf with atOneType := true }, same⟩, ⟨"Ck1", { Ck with atOneType := true }, same⟩, ⟨"Ci1", { Ci with atOneType := true }, same⟩], [("Ci", "Su-t"), ("Ci", "Sh-t")])
  -- the other repaired options of §3, for the traits that their searches did not have; D with each variable of `f` annotated, as there
  | "repaired" => ([today] ++ [("B'", B', same), ("Cu", Cu, same), ("D'", D', annotating ["f"])].flatMap fun (n, r, c) => [⟨n, r, c⟩, ⟨n ++ "1", { r with atOneType := true }, c⟩], [("B'", "B'1")])
  -- C by need beside S with the annotations written by a tool: with the same boxes, and with a one-type variable that may be a box (`b`)
  | "tool" => ([today, ⟨"Ci", Ci, same⟩, ⟨"Ci1", { Ci with atOneType := true }, same⟩, ⟨"Su-t", tool (byUse S'), same⟩, ⟨"Sb-t", tool { byUse S' with noBox := false, askKnown := false }, same⟩, ⟨"S'-t", tool S', same⟩],
      [("Ci", "Ci1"), ("Ci1", "Sb-t"), ("Ci1", "Su-t"), ("Su-t", "S'-t")])
  | "mix" => ([today] ++ [("S'-", S', same), ("S'+", S', saying), ("O'", O', same), ("Si-", inside S', same), ("Si+", inside S', saying), ("Oi", inside O', same)].flatMap fun (n, r, c) =>
      subsets.map fun (a, fns) => ⟨s!"{n}{a}", r, Change.then c (annotating fns)⟩, [])
  | "annotate" => ([today] ++ [("S'-", S', same), ("S'+", S', saying), ("O'", O', same), ("Si-", inside S', same)].flatMap fun (n, r, c) =>
      [⟨n, r, c⟩, ⟨n ++ "g", r, Change.then c (annotating ["g"])⟩, ⟨n ++ "op", r, Change.then c (annotating ["op"])⟩],
      ["S'-", "S'+", "O'", "Si-"].flatMap fun n => [(n, n ++ "g"), (n, n ++ "op")])
  | "statement" => ([today] ++ forms S' O' "'" ++ forms (inside S') (inside O') "i", [("S'-", "S'+"), ("S'-t", "S'+t"), ("Si-", "Si+"), ("Si-t", "Si+t")])
  | "grow" =>
    let rules : List (String × Rule × Change) := [("Ab", A, same), ("An", Anow, same), ("B'", B', same), ("C'", C', same), ("Ci", Ci, same), ("S'-t", tool S', same), ("S'+t", tool S', saying), ("Si-t", tool (inside S'), same), ("Sh-t", tool Sh, same), ("Su-t", tool (byUse S'), same), ("O't", tool O', same)]
    (today :: rules.flatMap fun (n, r, c) => ⟨n, r, c⟩ :: growths.map fun g => ⟨n ++ ":" ++ g.name, r, (Change.then c withType).then (growing g)⟩,
     rules.flatMap fun (n, _, _) => growths.map fun g => (n, n ++ ":" ++ g.name))
  | _ => ([], [])

/-! ## Counting -/

inductive Out where
  | refused | notTaken | ended (e : End)
deriving BEq, Inhabited
def Out.right : Out → Bool | .ended (.value _) => true | _ => false
def Out.wrong : Out → Bool | .ended (.noMethod ..) | .ended (.tied ..) | .ended (.wrongResult ..) | .ended (.noField ..) => true | _ => false

structure Tally where
  programs : Nat := 0
  wrong : Nat := 0
  wrongBox : Nat := 0
  kept : Nat := 0
  notDefined : Nat := 0
  notCalled : Nat := 0
  tied : Nat := 0
  result : Nat := 0
  inPlain : Nat := 0
  other : Nat := 0
  unstable : Nat := 0
  examples : List (String × List (Nat × String)) := []
deriving Inhabited

structure PairTally where
  both : Nat := 0             -- programs that both accept
  lost : Nat := 0             -- accepted by the first alone
  gained : Nat := 0           -- accepted by the second alone
  same : Nat := 0             -- calls right under the first, and the same under the second
  toRefused : Nat := 0        -- whose program the second refuses
  toNotTaken : Nat := 0       -- whose method no longer takes the call
  toOther : Nat := 0          -- that give another value
  toWrong : Nat := 0          -- that raise
  now : Nat := 0              -- calls right under the second alone, in programs that both accept
  nowMore : Nat := 0          -- the same, in programs that the first refuses
  plain : Nat := 0            -- calls that are right under one alone or give another value, with no box in the program or the values
  examples : List (String × List (Nat × String)) := []
deriving Inhabited

def addExample (l : List (String × List (Nat × String))) (sort : String) (size : Nat) (s : Unit → String) : List (String × List (Nat × String)) :=
  if l.any (·.1 == sort) then l.map fun (n, es) => if n == sort then (n, note es size s) else (n, es) else l ++ [(sort, note [] size s)]

abbrev State := Array (Checked (World × List Item))
def give (options : Array Opt) (st : State) (items : List Item) : State :=
  (options.zip st).map fun (o, w) =>
    (items.flatMap o.change).foldl (fun w i => w.bind fun (w, before) => (w.accept i before).map fun w => (w, i :: before)) w

/-- Is an earlier definition's verdict still the same in this world? A method is read again as it was decided, and a membership with its
variables as they were. -/
def rereadsMethod (w : World) (m : Method) : Bool :=
  match w.methods.find? (fun o => o.fn == m.fn && o.params == m.params && o.body == m.body && o.plain == m.plain && o.vars.map (·.bound) == m.vars.map (·.bound)) with
  | none => true
  | some m => if m.plain then true else
    if w.rule.readOpen == .no && w.rule.inferred == .never then (w.checkMethod m) matches .ok _ else
      let w := { w with rule := { w.rule with openUnnamed := true } }
      let (w', σ) := w.openStandins m
      (w'.readAt reading m σ (m.argTypes.map (·.subst σ))) matches .ok _
def rereadsMember (w : World) (m : Membership) : Bool :=
  match w.members.find? (fun o => o.trait == m.trait && o.member == m.member && !o.assumed) with
  | none => true
  | some m =>
    let w := { w with rule := { w.rule with openUnnamed := true } }
    let (w', σ) := w.withStandins (if w.rule.families == .asRule then m.vars else m.vars.map fun v => { v with named := v.one })
    (w'.contract reading (m.member.subst σ) m.trait) matches .ok _
def rereads (w : World) : Item → Bool
  | .method m => rereadsMethod w m
  | .implement m => rereadsMember w m
  | _ => true

structure Setting where
  options : Array Opt
  pairs : Array (Nat × Nat)

/-- The values that a method is called with: types for an argument `Type{T}`, else the others. -/
def argsFor (vs : List Val) (m : Method) : List (List Val) :=
  m.params.foldl (fun acc (_, t) => acc.flatMap fun l => (if t matches .app "Type" _ then typeValues else vs).map fun v => l ++ [v]) [[]]

/-- Call `f` at every value, in every option's world. `items` are the definitions, to be shown; `later` is how many of them, from the front of
the world's list, came after `f`. -/
def judge (s : Setting) (ts : Array Tally × Array PairTally) (st : State) (size : Nat) (op : String × List Ty × Ty) (items : List Item) (f : Method) (later : Bool) : Array Tally × Array PairTally := Id.run do
  let .ok (wa, _) := st[0]! | return ts
  let (ts, ps) := ts
  let mut ts := ts
  let mut ps := ps
  let calls := (argsFor (values wa) f).filterMap fun args => match wa.pick f.fn (args.map Val.type) with
    | .one m σ => some (args, wa.runMethod 60 m σ.types args)
    | _ => none
  let mut outs : Array (Array Out) := #[]
  let shown := fun (o : Opt) => o.change (.trait "X" [op]) ++ items.flatMap o.change
  for (o, i) in s.options.zipIdx do
    let mut t := ts[i]!
    let mut row : Array Out := #[]
    let w := st[i]!
    if let .ok (w, before) := w then
      t := { t with programs := t.programs + 1 }
      if later && i > 0 && !before.all (rereads w) then
        t := { t with unstable := t.unstable + 1, examples := addExample t.examples "unstable" size fun _ => "\n".intercalate ((shown o).map fun i => "      " ++ i.julia) ++ "\n      # " ++ commas ((before.filter (!rereads w ·)).map Item.julia) }
    for (args, today) in calls do
      let out : Out := match w with
        | .error _ => .refused
        | .ok (w, _) => match w.pick f.fn (args.map Val.type) with
          -- under B' and D' a call stands where its own line passes the check; else the caller is refused there
          | .one m σ => if !args.all (w.canMake depth) then .notTaken else if !w.standsFor m args then .refused else .ended (if i == 0 then today else w.runMethod 60 m σ.types args)
          | _ => .notTaken
      row := row.push out
      let boxed := hasBox items args
      let show' := fun (why : String) (_ : Unit) => text (shown o) f.fn args ++ "   # " ++ why
      match out with
      | .refused => if today.isValue then t := { t with notDefined := t.notDefined + 1 }
      | .notTaken => if today.isValue then t := { t with notCalled := t.notCalled + 1 }
      | .ended (.value _) => if today.isValue then t := { t with kept := t.kept + 1 }
      | .ended (.noMethod g _) =>
        t := if boxed then { t with wrongBox := t.wrongBox + 1, examples := addExample t.examples "box" size (show' s!"no method of {g}") }
          else { t with wrong := t.wrong + 1, examples := addExample t.examples "union" size (show' s!"no method of {g}") }
      | .ended (.tied g _) => t := { t with tied := t.tied + 1, examples := addExample t.examples "tied" size (show' s!"two methods of {g} fit") }
      | .ended (.inPlain ..) => t := { t with inPlain := t.inPlain + 1 }
      | .ended .outOfFuel => t := { t with other := t.other + 1 }
      | .ended r => t := { t with result := t.result + 1, examples := addExample t.examples "result" size (show' (reprStr r)) }
    ts := ts.set! i t
    outs := outs.push row
  for ((a, b), i) in s.pairs.zipIdx do
    let mut p := ps[i]!
    let okA := st[a]! matches .ok _
    let okB := st[b]! matches .ok _
    let o := s.options[b]!
    let why := match st[b]! with | .error e => s!"refused: {reprStr e}" | _ => match st[a]! with | .error e => s!"refused by the first: {reprStr e}" | _ => ""
    if okA && okB then p := { p with both := p.both + 1 }
    if okA && !okB then p := { p with lost := p.lost + 1, examples := addExample p.examples "lost" size fun _ => "\n".intercalate ((shown o).map fun i => "      " ++ i.julia) ++ s!"\n      # {why}" }
    if !okA && okB then p := { p with gained := p.gained + 1, examples := addExample p.examples "gained" size fun _ => "\n".intercalate ((shown o).map fun i => "      " ++ i.julia) ++ s!"\n      # {why}" }
    for ((args, _), k) in calls.zipIdx do
      let (x, y) := (outs[a]![k]!, outs[b]![k]!)
      let boxed := if hasBox items args then ",box" else ""
      let ex := fun (p : PairTally) (sort why : String) => { p with examples := addExample p.examples (sort ++ boxed) size fun _ => text (shown o) f.fn args ++ "   # " ++ why }
      if boxed == "" && (x.right || y.right) && x != y then p := { p with plain := p.plain + 1 }
      if x.right then
        if x == y then p := { p with same := p.same + 1 }
        else match y with
          | .refused => p := { p with toRefused := p.toRefused + 1 }
          | .notTaken => p := ex { p with toNotTaken := p.toNotTaken + 1 } "nottaken" "no longer taken"
          | .ended (.value v) => p := ex { p with toOther := p.toOther + 1 } "other" s!"gives {v.julia}"
          | .ended e => p := ex { p with toWrong := p.toWrong + 1 } "wrong" (reprStr e)
      else if y.right then
        if okA then p := ex { p with now := p.now + 1 } "now" "taken only now" else p := { p with nowMore := p.nowMore + 1 }
    ps := ps.set! i p
  return (ts, ps)

/-- Which kind of signature: where the variable stands, and its bound. -/
def kindOf (m : Method) : String := match m.vars with
  | [v] => if !v.named then "no name" else (if m.atArguments v.name then "arguments" else "inside") ++ (if v.bound == .any then "" else " <:X")
  | _ => "no variable"

def main (argv : List String) : IO Unit := do
  let [part, parts, k, j, l] := (argv.take 5).map String.toNat! | throw <| IO.userError "stated <part> <parts> <size of f> <size before> <size after> <options> <shapes>"
  let set := argv.getD 5 ""
  let shapes := argv.drop 6
  let plain := shapes.contains "plain"
  let (options, names) := sets set
  if options.isEmpty then throw <| IO.userError s!"no such set: {set}"
  let index := fun (n : String) => (options.findIdx? (·.name == n)).getD 0
  let s : Setting := { options := options.toArray, pairs := (names.map fun (a, b) => (index a, index b)).toArray }
  let give := give s.options
  let families := fun w op k => families w op k plain
  let mut ts : Array Tally × Array PairTally := (Array.replicate options.length {}, Array.replicate names.length {})
  let mut kinds : List (String × Nat) := []
  let mut made := 0
  for op in (if shapes.contains "types" then moreTraits else traits) do
    let st0 : State := give (s.options.map fun o => Except.ok (World.start o.rule, [])) (start op)
    for (o, w) in options.toArray.zip st0 do if let .error e := w then IO.println s!"START {o.name} refuses the trait {reprStr op.2.1}: {reprStr e}"
    let .ok (w, _) := st0[0]! | throw <| IO.userError "the start is refused"
    let n := op.2.1.length
    let take := fun (i : Nat) => i % parts == part
    let fams := families w op j
    let before : List (Nat × List Item) := [(0, [])] ++ (if shapes.contains "family" then fams else [])
    let mut i := 0
    for (sb, b) in before do
      let st1 := give st0 b
      let .ok (w1, _) := st1[0]! | continue
      let gs := [(0, none)] ++ if shapes.contains "helper" then (methods w1 "g" [("op", n)] j).flatMap fun (s, m) => (s, some m) :: if plain then [(s, some { m with plain := true })] else [] else []
      for (sg, g) in gs do
        i := i + 1
        let alone := before.length == 1 && gs.length == 1
        if !alone && !take i then continue
        let gi := g.toList.map Item.method
        let st2 := give st1 gi
        let .ok (w2, _) := st2[0]! | continue
        let later : List (Nat × List Item) := if !shapes.contains "later" then [] else
          (if b.isEmpty then families w2 op l else if plain then (families w2 op l).map (fun (s, l') => (s, l'.take 1)) |>.filter fun (_, l') => l' != b.take 1 else []) ++ match g with
            | none => []
            | some g => (methods w2 "g" [("op", n)] l).filterMap fun (sl, l') =>
              if l'.params.length == g.params.length && w2.narrower l' g && !w2.narrower g l' then some (sl, [.method l']) else none
        for ((sf, m), im) in (methods w2 "f" ([("op", n)] ++ g.toList.map fun m => ("g", m.params.length)) k).zipIdx do
          if alone && !take im then continue
          if g.isSome && !((m.body.julia.splitOn "g(").length > 1) then continue
          made := made + 1
          let st3 := give st2 [.method m]
          if alone then
            for (o, w) in options.toArray.zip st3 do if w matches .ok _ then
              let key := s!"{o.name} | {kindOf m} | {(Item.trait "X" [op]).julia}"
              kinds := if kinds.any (·.1 == key) then kinds.map fun (a, n) => if a == key then (a, n + 1) else (a, n) else (key, 1) :: kinds
          ts := judge s ts st3 (sb + sg + sf) op (b ++ gi ++ [.method m]) m false
          for (sl, l') in later do ts := judge s ts (give st3 l') (sb + sg + sf + sl) op (b ++ gi ++ [.method m] ++ l') m true
  IO.println s!"made {made}"
  for (o, t) in options.toArray.zip ts.1 do
    IO.println s!"COUNT {o.name} accepted {t.programs} wrong {t.wrong} wrongbox {t.wrongBox} kept {t.kept} notdefined {t.notDefined} notcalled {t.notCalled} tied {t.tied} result {t.result} inplain {t.inPlain} other {t.other} unstable {t.unstable}"
  for ((a, b), p) in names.toArray.zip ts.2 do
    IO.println s!"PAIR {a}>{b} both {p.both} lost {p.lost} gained {p.gained} same {p.same} refused {p.toRefused} nottaken {p.toNotTaken} other {p.toOther} wrong {p.toWrong} now {p.now} nowmore {p.nowMore} nobox {p.plain}"
  for (k, n) in kinds do IO.println s!"KIND {n} {k}"
  for (o, t) in options.toArray.zip ts.1 do
    for (sort, es) in t.examples do for (n, x) in es do IO.println s!"AGAINST {o.name}|{sort} size {n}\n{x}\nEND"
  for ((a, b), p) in names.toArray.zip ts.2 do
    for (sort, es) in p.examples do for (n, x) in es do IO.println s!"AGAINST {a}>{b}|{sort} size {n}\n{x}\nEND"

import Formal.Generate
/-!
# The search

All programs of a few shapes up to a size. Each is made once, by today's rule (A), and then given to every option:
a method's declared result is the one that the check finds, so no program is refused only for a result written too narrowly.
A definition's size is the number of calls, fields, structs made and tests in its body.

    search <part> <parts> <size of f> <size of what is before it> <size of what is after it> <shapes>

with the shapes `family` (the membership of `Vec{T}` in the trait, before `f`), `helper` (a method `g` before `f`, used by it)
and `later` (after `f`: such a membership, or a narrower method of `g`). With `plain` the options are A, C' and the two with the rule
for families (`Formal/Families.lean`), the methods before `f` are tried checked and plain, a membership's method with an unnamed
variable too, and `later` after a membership is one more method of the operation. It prints for the part's programs one line per option (the counts), and per option the smallest programs found against S4.
-/
open TraitBound Generate

/-- Halfway: C with the box repaired and not the unnamed variable. -/
def Cb : Rule := { C with boxIsMember := false, boxesAgain := true }

def annotate (fn : String) : Item → Item
  | .method m => if m.fn == fn then .method { m with vars := m.vars.map fun v => { v with one := v.named } } else .method m
  | i => i

def options : List (String × Rule × (Item → Item)) := [("A", A, id), ("B", B, id), ("Cu", Cu, id), ("B'", B', id), ("C", C, id), ("Cb", Cb, id), ("C'", C', id), ("D", D, annotate "f"), ("D'", D', annotate "f"), ("Cf", Cf, id), ("Ck", Ck, id), ("Ci", Ci, id)]
def familyOptions : List (String × Rule × (Item → Item)) := [("A", A, id), ("C'", C', id), ("Cf", Cf, id), ("Cg", Cg, id), ("Ck", Ck, id), ("Ci", Ci, id)]
abbrev Options := List (String × Rule × (Item → Item))

structure Tally where
  programs : Nat := 0       -- accepted
  wrong : Nat := 0          -- calls for which the rule stands that end in "no method", with no box in the program or the values
  wrongBox : Nat := 0       -- the same, with a box
  kept : Nat := 0           -- calls right today that are still right
  notDefined : Nat := 0     -- calls right today whose program is refused
  notCalled : Nat := 0      -- calls right today whose line is refused, or whose method does not apply
  tied : Nat := 0           -- calls that end where two methods fit
  result : Nat := 0         -- calls that end with a result outside the declared one, or at a field that is not there
  inPlain : Nat := 0        -- calls that end in "no method" in the body of a plain method
  other : Nat := 0          -- calls that run out of fuel: nearly all are methods that call themselves for ever
  worst : List (Nat × String) := []
  worstBox : List (Nat × String) := []
  worstResult : List (Nat × String) := []
  lost : List (Nat × String) := []   -- the smallest right calls, with no box, that the option does not take
deriving Inhabited

/-- What each option has accepted so far: its world, and the definitions, the last first. -/
abbrev State := Array (Checked (World × List Item))

/-- Give definitions to every option. -/
def give (options : Options) (st : State) (items : List Item) : State :=
  (options.toArray.zip st).map fun ((_, _, change), w) =>
    items.foldl (fun w i => w.bind fun (w, before) => let i := change i; (w.accept i before).map fun w => (w, i :: before)) w

/-- Call the methods named at every value, in every option's world. `items` are the definitions, to be shown. -/
def judge (options : Options) (ts : Array Tally) (st : State) (size : Nat) (op : String × List Ty × Ty) (items : List Item) (fns : List (String × Nat)) : Array Tally := Id.run do
  let .ok (wa, _) := st[0]! | return ts
  let mut ts := ts
  let vs := values wa
  let calls := fns.flatMap fun (f, n) => (if n == 1 then vs.map ([·]) else vs.flatMap fun a => vs.map fun b => [a, b]).filterMap fun args =>
    match wa.pick f (args.map Val.type) with
    | .one m σ => some (f, args, wa.runMethod 60 m σ.types args)
    | _ => none
  for ((_, _, change), i) in options.zipIdx do
    let mut t := ts[i]!
    let w := st[i]!.map (·.1)
    if w matches .ok _ then t := { t with programs := t.programs + 1 }
    for (f, args, today) in calls do
      let gone := fun (t : Tally) (why : String) => if hasBox items args then t else { t with lost := note t.lost size fun _ => text (.trait "X" [op] :: items.map change) f args ++ "   # " ++ why }
      match w with
      | .error e => if today.isValue then t := gone { t with notDefined := t.notDefined + 1 } s!"refused at a definition: {reprStr e}"
      | .ok w =>
        let out := match w.pick f (args.map Val.type) with
          | .one m σ => if args.all (w.canMake depth) && w.standsFor m args then some (if i == 0 then today else w.runMethod 60 m σ.types args) else none
          | _ => none
        match out with
        | none => if today.isValue then t := gone { t with notCalled := t.notCalled + 1 } "refused at the call"
        | some (.value _) => if today.isValue then t := { t with kept := t.kept + 1 }
        | some (.noMethod g _) => 
          let s := fun (_ : Unit) => text (.trait "X" [op] :: items.map change) f args ++ s!"   # no method of {g}"
          t := if hasBox items args then { t with wrongBox := t.wrongBox + 1, worstBox := note t.worstBox size s } else { t with wrong := t.wrong + 1, worst := note t.worst size s }
        | some (.tied g _) => t := { t with tied := t.tied + 1, worstResult := note t.worstResult size fun _ => text (.trait "X" [op] :: items.map change) f args ++ s!"   # two methods of {g} fit" }
        | some (.inPlain ..) => t := { t with inPlain := t.inPlain + 1 }
        | some .outOfFuel => t := { t with other := t.other + 1 }
        | some r => t := { t with result := t.result + 1, worstResult := note t.worstResult size fun _ => text (.trait "X" [op] :: items.map change) f args ++ s!"   # {reprStr r}" }
    ts := ts.set! i t
  return ts

def main (argv : List String) : IO Unit := do
  let [part, parts, k, j, l] := (argv.take 5).map String.toNat! | throw <| IO.userError "search <part> <parts> <size of f> <size before> <size after> <shapes>"
  let shapes := argv.drop 5
  let plain := shapes.contains "plain"
  let options := if plain then familyOptions else options
  let give := give options
  let judge := judge options
  let families := fun w op k => families w op k plain
  let mut ts : Array Tally := Array.replicate options.length {}
  let mut made := 0
  for op in traits do
    let st0 : State := give (options.toArray.map fun (_, rule, _) => Except.ok (World.start rule, [])) (start op)
    let .ok (w, _) := st0[0]! | throw <| IO.userError "the start is refused"
    let n := op.2.1.length
    let take := fun (i : Nat) => i % parts == part
    -- what stands before `f`: nothing, a membership of `Vec{T}`, a method `g`, or both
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
        for ((s, m), im) in (methods w2 "f" ([("op", n)] ++ g.toList.map fun m => ("g", m.params.length)) k).zipIdx do
          if alone && !take im then continue
          -- a program without a use of `g` is another program's copy
          if g.isSome && !((m.body.julia.splitOn "g(").length > 1) then continue
          made := made + 1
          let fa := [("f", m.params.length)]
          let st3 := give st2 [.method m]
          ts := judge ts st3 (sb + sg + s) op (b ++ gi ++ [.method m]) fa
          -- what comes after the check: a membership, or a method of `g` that is narrower
          for (sl, l') in later do ts := judge ts (give st3 l') (sb + sg + s + sl) op (b ++ gi ++ [.method m] ++ l') fa
  IO.println s!"made {made}"
  for ((name, _, _), t) in options.toArray.zip ts do
    IO.println s!"COUNT {name} accepted {t.programs} wrong {t.wrong} wrongbox {t.wrongBox} kept {t.kept} notdefined {t.notDefined} notcalled {t.notCalled} tied {t.tied} result {t.result} inplain {t.inPlain} other {t.other}"
  for ((name, _, _), t) in options.toArray.zip ts do
    for (s, x) in t.worst do IO.println s!"AGAINST {name} size {s}\n{x}\nEND"
    for (s, x) in t.worstBox do IO.println s!"AGAINST {name},box size {s}\n{x}\nEND"
    for (s, x) in t.worstResult do IO.println s!"AGAINST {name},result size {s}\n{x}\nEND"
    for (s, x) in t.lost do IO.println s!"AGAINST {name},right size {s}\n{x}\nEND"

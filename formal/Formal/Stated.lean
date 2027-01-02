import Formal.Families
/-!
# The trait says that its `T` is one type (E-1035)

The unions note, §11. A variable of a checked method is one type where its trait says so, or its author; every other is open, and
the check reads it so, once, at the definition.
-/
namespace TraitBound

/-- **S as worded.** The trait states it. A one-type variable stands for no union, trait or `Any`, for no type that holds one, and for no
box of its trait. An open `T` has no operation with a second `Self`. Boxes are as today. -/
def S₀ : Rule := { Cf with oneType := .annotated, keepOpen := true, says := .stated, readOpen := .all, holdsNone := true, noBox := true, atOneType := true, boxIsMember := true, boxesAgain := false }
/-- **O as worded:** a trait with an operation that has `Self` at two places, or at the type, counts as stating it. -/
def O₀ : Rule := { S₀ with says := .operations }

/-- **S, repaired:** one type is a concrete type of Julia's, `Vec{Union{M,S}}` too, but no box under a trait. A box is in its trait unless the
trait says "one type"; it has the operations with `Self` alone, and gives a box for the result `Self`. A value of which only a trait is
known goes to a one-type variable only where it cannot be a box. -/
def S' : Rule := { S₀ with holdsNone := false, boxes := .unlessOne, boxesAgain := true, askKnown := true }
def O' : Rule := { S' with says := .operations }
/-- The other repair: a one-type variable goes on shutting out each type that holds a union, and the check asks for that too. -/
def Sh : Rule := { S' with holdsNone := true }
def Oh : Rule := { O' with holdsNone := true }

end TraitBound

namespace TraitBound.Known
open TraitBound

/-- S and O, repaired. -/
def both' (p : List Item) (fn : String) (args : List Val) (x : Fate) : Bool := [S', O'].all fun r => fate r p fn args == x
/-- `fn(params…)::result where {vars…} = body`, checked -/
def me (fn : String) (vars : List Var) (params : List (String × Ty)) (result : Ty) (body : Ex) : Item := .method { fn, vars, params, result, body }
/-- `T <: trait`, and with the annotation -/
def under (trait : String) : List Var := [{ name := "T", bound := .con trait }]
def annotated (vs : List Var) : List Var := vs.map fun v => { v with one := true }
def members (trait : String) (ms : Ty → List Item) : List Item := [M, S].flatMap fun t => ms t ++ [.implement { trait, member := t }]

/-! ## The program of the note: `Shape`, `total`, `overlap` -/

/-- A trait with one operation, or with a second one on two shapes, which has a default. -/
def shape (second : Bool) (one := false) : List Item :=
  [.trait "Shape" ([("area", [Self], int)] ++ if second then [("overlap", [Self, Self], int)] else []) one]
  ++ (if second then [me "overlap" (under "Shape") [("x", T), ("y", T)] int (.new int [])] else [])
  ++ members "Shape" fun t => [me "area" [] [("x", t)] int (.new int [])]
def sum : Item := me "sum" [] [("x", int), ("y", int)] int (.arg "x")
/-- `total(v::Vec{T}) where {T <: Shape} = area(v.a) + area(v.b)` -/
def total : List Item := [sum, me "total" (under "Shape") [("v", vec T)] int (f "sum" [f "area" [v "a"], f "area" [v "b"]])]
def boxes2 (trait : String) : Val := pair (.box trait) (box trait m) (box trait s)
-- `total` takes shapes of several kinds and boxes, and goes on doing so when `overlap` comes. Under O it does not; nor do boxes under C' and C by need.
#guard [false, true].all fun o => [mixed, boxes2 "Shape", pair M m m].all fun x => fate S' (shape o ++ total) "total" [x] == .right
#guard [mixed, boxes2 "Shape"].all fun x => fate O' (shape false ++ total) "total" [x] == .right && fate O' (shape true ++ total) "total" [x] == .noSuchMethod
#guard [C', Ci].all fun r => fate r (shape false ++ total) "total" [boxes2 "Shape"] == .right && fate r (shape true ++ total) "total" [boxes2 "Shape"] == .noSuchMethod
/-- `touch(v::Vec{T}) where {T <: Shape} = overlap(v.a, v.b)` needs one type: refused at its line, until the author says so or the trait does. -/
def touch (vs : List Var) : Item := me "touch" vs [("v", vec T)] int (f "overlap" [v "a", v "b"])
#guard fate S' (shape true ++ [touch (under "Shape")]) "touch" [pair M m m] == .refused
#guard fate S' (shape true ++ [touch (annotated (under "Shape"))]) "touch" [pair M m m] == .right && fate S' (shape true ++ [touch (annotated (under "Shape"))]) "touch" [mixed] == .noSuchMethod
#guard [fate S' (shape true true ++ [touch (under "Shape")]), fate O' (shape true ++ [touch (under "Shape")])].all fun r => r "touch" [pair M m m] == .right && r "touch" [mixed] == .noSuchMethod
-- and a caller that does not say one type is refused at the line where it calls `touch`
#guard refused (shape true ++ [touch (annotated (under "Shape")), me "twice" (under "Shape") [("v", vec T)] int (f "touch" [.arg "v"])]) S'

/-! ## The trait's own default that calls its operation on two `Self` -/

/-- `self(x::T) where {T <: Shape} = overlap(x, x)`, an operation with a default -/
def selfOverlap (one : Bool) (vs : List Var) : List Item := [.trait "Shape" [("overlap", [Self, Self], int), ("self", [Self], int)] one,
  me "self" vs [("x", T)] int (f "overlap" [.arg "x", .arg "x"])] ++ members "Shape" (fun t => [me "overlap" [] [("x", t), ("y", t)] int (.new int [])])
-- where the trait says nothing, its own author has to annotate; and then the default serves no box
#guard refused (selfOverlap false (under "Shape")) S' && !refused (selfOverlap true (under "Shape")) S' && !refused (selfOverlap false (under "Shape")) O'
#guard fate S' (selfOverlap false (annotated (under "Shape"))) "self" [m] == .right
-- the box hands `self` on to the value it holds, as it does each operation with `Self` alone
#guard fate S' (selfOverlap false (annotated (under "Shape"))) "self" [box "Shape" m] == .right
-- At a value known by its trait the model refuses it under every option, today's too. (The build reads one argument as one type.)
#guard [A, Ci, S', O'].all fun r => refused ((selfOverlap false []).map fun i => match i with | .method m => if m.fn == "self" then .method { m with params := [("x", .con "Shape")] } else i | _ => i) r

/-! ## Two variables, one of each kind -/

def num (one : Bool) : List Item := .trait "Num" [("add", [Self, Self], Self)] one :: members "Num" fun t => [me "add" [] [("x", t), ("y", t)] t (.arg "x")]
/-- `twok(v::Vec{T}, w::Vec{R}) where {T <: Num, R}`, with the body given -/
def twoKinds (b : Ex) : Item := me "twok" [{ name := "T", bound := .con "Num" }, { name := "R" }] [("v", vec T), ("w", vec (.var "R"))] .any b
#guard [fate S' (num true ++ [twoKinds (f "add" [v "a", v "b"])]), fate O' (num false ++ [twoKinds (f "add" [v "a", v "b"])])].all fun r =>
  r "twok" [pair M m m, mixed] == .right && r "twok" [mixed, pair M m m] == .noSuchMethod      -- the second vector may hold anything
#guard refused (num true ++ [same1, twoKinds (f "same1" [.field (.arg "w") "a", .field (.arg "w") "b"])]) S'   -- and the body may not take it for one type

/-! ## A trait under two, one of which says it -/

/-- `@trait Sub <: (Num, Shape)`, where `Num` says it and `Shape` does not. `Shape` has an operation on two shapes. -/
def under2 (one : Bool) : List Item := [.trait "Num" [("add", [Self, Self], Self)] one, .trait "Shape" [("area", [Self], int), ("overlap", [Self, Self], int)], .trait "Sub" [("name", [Self], int)] false ["Num", "Shape"]]
  ++ members "Sub" fun t => [me "add" [] [("x", t), ("y", t)] t (.arg "x"), me "area" [] [("x", t)] int (.new int []), me "overlap" [] [("x", t), ("y", t)] int (.new int []), me "name" [] [("x", t)] int (.new int [])]
def firstOf (trait : String) : Item := me "firstof" (under trait) [("v", vec T)] T (v "a")
-- under `Sub` a `T` is one type, as under `Num`; under `Shape` it is not, though each member of `Sub` is a `Shape`
#guard ["Sub", "Num"].all fun t => fate S' (under2 true ++ [firstOf t]) "firstof" [mixed] == .noSuchMethod && fate S' (under2 true ++ [firstOf t]) "firstof" [pair M m m] == .right
#guard fate S' (under2 true ++ [firstOf "Shape"]) "firstof" [mixed] == .right
#guard ["Sub", "Num", "Shape"].all fun t => fate S' (under2 false ++ [firstOf t]) "firstof" [mixed] == .right
-- **The statement covers the operations of the other trait too:** `overlap` on two `T <: Sub` needs no annotation; on two `T <: Shape` it does
#guard !refused (under2 true ++ [me "both2" (under "Sub") [("v", vec T)] int (f "overlap" [v "a", v "b"])]) S' && refused (under2 true ++ [me "both2" (under "Shape") [("v", vec T)] int (f "overlap" [v "a", v "b"])]) S'
-- a caller whose `T` is under `Shape` cannot call it, and one whose `T` is under `Sub` can call both
#guard !refused (under2 true ++ [firstOf "Shape", me "callit" (under "Sub") [("v", vec T)] T (f "firstof" [.arg "v"])]) S' && refused (under2 true ++ [firstOf "Sub", me "callit" (under "Shape") [("v", vec T)] .any (f "firstof" [.arg "v"])]) S'
-- the box of `Sub` is in none of them, the box of `Shape` is in `Shape`
#guard fate S' (under2 true ++ [firstOf "Shape"]) "firstof" [boxes2 "Shape"] == .right && fate S' (under2 true ++ [firstOf "Sub"]) "firstof" [boxes2 "Sub"] == .noSuchMethod
  && fate S' (under2 true ++ [firstOf "Shape"]) "firstof" [boxes2 "Sub"] == .noSuchMethod


/-! ## A struct whose bound names the trait, and a method that names only the struct's `T` -/

/-- `struct Steps{T <: Num}; a::T; b::T; end` and `step(s::Steps{T}) where {T} = add(s.a, s.b)` -/
def steps (one : Bool) (vs : List Var) : List Item := num one ++ [.struct "Steps" ["T"] [("a", T), ("b", T)] .any [("T", .con "Num")],
  me "step" vs [("s", .app "Steps" [T])] T (f "add" [.field (.arg "s") "a", .field (.arg "s") "b"])]
def stepsOf (t : Ty) (a b : Val) : Val := .obj (.app "Steps" [t]) [a, b]
-- Today: wrong at a union. The struct's own bound lets `Steps{Union{M,S}}` be, as in Julia.
#guard fate A (steps false one) "step" [stepsOf U m s] == .lacksMethod && fate A (steps false one) "step" [stepsOf M m m] == .right
-- **By the method's own text `T` has no bound, so it is open,** and the author is asked for the annotation. With it all is right.
#guard fate S' (steps true one) "step" [stepsOf M m m] == .refused
#guard fate S' (steps true (annotated one)) "step" [stepsOf M m m] == .right && fate S' (steps true (annotated one)) "step" [stepsOf U m s] == .noSuchMethod
/-- **The bound that the struct states counts as the method's.** Then `step` needs no annotation, and it takes no `Steps{Union{M,S}}`. -/
def Ss : Rule := { S' with byStruct := true }
#guard fate Ss (steps true one) "step" [stepsOf M m m] == .right && fate Ss (steps true one) "step" [stepsOf U m s] == .noSuchMethod
-- a checked caller at the union is refused at its line, under both
#guard [fun r => refused (steps true (annotated one) ++ [caller "step" (.app "Steps" [U])]) r, fun r => refused (steps true one ++ [caller "step" (.app "Steps" [U])]) r].all fun p => p Ss
-- what it costs: a method that only hands the struct on no longer takes the union, and nothing in its own text says so
def handSteps : Item := me "hands" one [("s", .app "Steps" [T])] T (.field (.arg "s") "a")
#guard fate S' (steps true (annotated one) ++ [handSteps]) "hands" [stepsOf U m s] == .right && fate Ss (steps true (annotated one) ++ [handSteps]) "hands" [stepsOf U m s] == .noSuchMethod
/-- **The struct's own parameter is one type too:** nobody can make a `Steps{Union{M,S}}`. Then the two readings agree at every value there is. -/
def St : Rule := { Ss with structsOne := true }
def makeSteps : Item := me "mk" [] [("x", M), ("y", S)] .any (.new (.app "Steps" [U]) [.arg "x", .arg "y"])
#guard !refused (steps true one ++ [makeSteps]) Ss && refused (steps true one ++ [makeSteps]) St
#guard fate St (steps true one) "step" [stepsOf M m m] == .right && !refused (steps true one) St

/-! ## What S needs, part by part

Each part of the repaired rule left out, and the program that then goes wrong. -/

/-- `hand(x::X)::X = keep1(x)` with `keep1(x::T)::T where {@enforce_concrete_only T <: X}`: a value known by its trait, at a one-type variable -/
def handTo (x : String) (vs : List Var) : List Item := [me "keep1" vs [("x", T)] T (.arg "x"), me "hand" [] [("x", .con x)] (.con x) (f "keep1" [.arg "x"])]
-- **As worded S and O fail, in three ways.** A type that holds a union, where only the trait is known of the value:
def vecIn (trait : String) (fn : String) (result : Ty) : List Item := [me fn one [("v", vec T)] (result.subst [("Self", vec T)]) (if result == int then .new int [] else .arg "v"), fam trait]
#guard fails S₀ (vecIn "Speaks" "speak" int ++ handTo "Speaks" (annotated (under "Speaks"))) "hand" [mixed]
-- a box at the same place, where the trait's statement shuts it out:
#guard fails S₀ (num true ++ handTo "Num" (under "Num")) "hand" [box "Num" m] && fails O₀ (num false ++ handTo "Num" (under "Num")) "hand" [box "Num" m]
-- and a box that the code names, at an operation on two `Self` (1263):
#guard fails S₀ [cplus] "cplus" [box "Adds" m] && fails O₀ [cplus] "cplus" [box "Adds" m]
#guard [S', O', Sh, Oh].all fun r => !fails r (vecIn "Speaks" "speak" int ++ handTo "Speaks" (annotated (under "Speaks"))) "hand" [mixed]
  && !fails r (num true ++ handTo "Num" (under "Num")) "hand" [box "Num" m] && !fails r [cplus] "cplus" [box "Adds" m] && wrong.all fun (p, fn, args) => !fails r p fn args
#guard fails { S' with holdsNone := true, askKnown := false } (vecIn "Speaks" "speak" int ++ handTo "Speaks" (annotated (under "Speaks"))) "hand" [mixed]
#guard fails { S' with askKnown := false } (handTo "Adds" (annotated (under "Adds"))) "hand" [box "Adds" m]
#guard fails { S' with atOneType := false } [cplus] "cplus" [box "Adds" m]
-- an annotated variable with no trait for its bound may be a box, and a test may show its trait. Found by the search with both annotated
def shownByTest : List Item := [me "keep1" (annotated (under "Adds")) [("x", T)] T (.arg "x"), me "tests" (annotated one) [("x", T)] T (.test "x" (.con "Adds") (f "keep1" [.arg "x"]) (.arg "x"))]
#guard refused shownByTest S' && fate { S' with noBoxEver := true } shownByTest "tests" [m] == .right

/-! ## The boxes: which of the two rules of the unions note, §8 -/

/-- `chosen(v::Vec{T}, x::T)::T where {T <: Again} = second(v, again(x))`, with `second(v::Vec{T}, x::T)::T where {T} = x` -/
def chosen : List Item := [me "second" one [("v", vec T), ("x", T)] T (.arg "x"), me "chosen" (under "Again") [("v", vec T), ("x", T)] T (f "second" [.arg "v", f "again" [.arg "x"]])]
-- **Rule 2, `Self` as a plain result gives a box again:** S needs it. O does not, since a trait with such an operation shuts its box out;
-- with O read by the arguments alone (`again(x)::Self` closes nothing) it is needed again.
#guard fails { S' with boxesAgain := false } chosen "chosen" [boxes2 "Again", box "Again" m] && fate S' chosen "chosen" [boxes2 "Again", box "Again" m] == .right
#guard !fails { O' with boxesAgain := false } chosen "chosen" [boxes2 "Again", box "Again" m] && fate O' chosen "chosen" [boxes2 "Again", box "Again" m] == .noSuchMethod
#guard fails { O' with says := .arguments, boxesAgain := false } chosen "chosen" [boxes2 "Again", box "Again" m]
-- **Rule 1, a box is in its trait only where `Self` is alone:** S does not need it, and with it a trait cannot grow: `total` at boxes, before and after.
def Su : Rule := { S' with boxes := .asRule, boxIsMember := false }
#guard fate Su (shape false ++ total) "total" [boxes2 "Shape"] == .right && fate Su (shape true ++ total) "total" [boxes2 "Shape"] == .noSuchMethod
-- In its place: a box is in its trait unless the trait says "one type", and no operation with a second `Self` is an operation of a box.
#guard fate S' (shape true ++ total) "total" [boxes2 "Shape"] == .right && refused [cplus] S'
#guard fate S' (shape true true ++ total) "total" [boxes2 "Shape"] == .noSuchMethod

/-! ## A trait grows: the smallest programs -/

/-- a trait `X` with one operation, and with a second one that has a default -/
def grown (second : Option Item) (args : List Ty := [Self, Self]) (result : Ty := M) (one := false) : List Item :=
  [.trait "X" ([("op", [Self], M)] ++ if second.isSome then [("op2", args, result)] else []) one] ++ second.toList ++ members "X" (fun t => [me "op" [] [("x", t)] M (.new M [])])
def onTwo : Item := me "op2" (under "X") [("x", T), ("y", T)] M (.new M [])
def first2 : Item := me "first2" (under "X") [("v", vec T)] T (v "a")
def boxKept : Item := me "asked" [] [("x", .con "X")] .any (.test "x" (.box "X") (.arg "x") (.arg "x"))
-- **O, and not S:** the trait gets its first operation on two `Self`, with a default, and `first2` no longer takes two shapes
#guard [none, some onTwo].all fun o => fate S' (grown o ++ [first2]) "first2" [mixed] == .right
#guard fate O' (grown none ++ [first2]) "first2" [mixed] == .right && fate O' (grown (some onTwo) ++ [first2]) "first2" [mixed] == .noSuchMethod
-- a checked caller in another package, right before, is refused under O
#guard !refused (grown none ++ [first2, caller "first2" (vec U)]) O' && refused (grown (some onTwo) ++ [first2, caller "first2" (vec U)]) O'
-- **for the boxes** under C' and C by need; and where traits §10.6 ("never bound at a kept form") is a rule of dispatch, `Anow`: there a checked
-- caller that only knows `x::X` passes, and raises afterwards. The build does that in the check of a closed program alone. A package's check and
-- a call at the prompt bind the box, as `A` does, and nothing changes (`build/logs/stated.log`).
def Anow : Rule := { A with oneType := .annotated, boxedNever := true }
#guard [none, some onTwo].all fun o => fate A (grown o ++ [first2]) "first2" [boxes2 "X"] == .right && fate A (grown o ++ handTo "X" (under "X")) "hand" [box "X" m] == .right
#guard [Anow, C', Ci].all fun r => fate r (grown none ++ [first2]) "first2" [boxes2 "X"] == .right && fate r (grown (some onTwo) ++ [first2]) "first2" [boxes2 "X"] == .noSuchMethod
#guard fate Anow (grown none ++ handTo "X" (under "X")) "hand" [box "X" m] == .right && fate Anow (grown (some onTwo) ++ handTo "X" (under "X")) "hand" [box "X" m] == .lacksMethod
-- **S with "no type that holds a union":** a default that needs one type takes `Vec{Union{M,S}}` out of the trait
def onTwoOne : Item := me "op2" (annotated (under "X")) [("x", T), ("y", T)] (vec T) (f "Vec" [.arg "x", .arg "y"])
def known : List Item := [me "op" one [("v", vec T)] M (.new M []), fam "X", me "known" [] [("x", .con "X")] (.con "X") (.arg "x")]
#guard [none, some onTwoOne].all fun o => fate S' (grown o [Self, Self] (vec Self) ++ known) "known" [mixed] == .right
#guard fate Sh (grown none ++ known) "known" [mixed] == .right && fate Sh (grown (some onTwoOne) [Self, Self] (vec Self) ++ known) "known" [mixed] == .noSuchMethod
-- **Without a default** a member that has no method is refused, under every rule: whoever adds the operation breaks the other packages' members
def noDefault (withMethods : Bool) : List Item := [.trait "X" [("op", [Self], M), ("op2", [Self, Self], M)]] ++ members "X" fun t => [me "op" [] [("x", t)] M (.new M [])] ++ if withMethods then [me "op2" [] [("x", t), ("y", t)] M (.new M [])] else []
#guard [A, Ci, S', O'].all fun r => refused (noDefault false) r && !refused (noDefault true) r
#guard fate S' (noDefault true ++ [first2]) "first2" [mixed] == .right && fate O' (noDefault true ++ [first2]) "first2" [mixed] == .noSuchMethod
-- A family whose new method needs one type leaves the trait at a union. That is the member's own change, and under C by need it comes with the body alone.
def famGrown (vs : List Var) : List Item := noDefault true ++ [same1, me "op" one [("v", vec T)] M (.new M []), me "op2" vs [("v", vec T), ("w", vec T)] M (.test "v" M (.new M []) (f "first3" [f "same1" [v "a", .field (.arg "w") "a"]])),
  fam "X", me "known" [] [("x", .con "X")] (.con "X") (.arg "x")]
def first3 : Item := me "first3" one [("x", T)] M (.new M [])
#guard fate S' ([first3] ++ famGrown (annotated one)) "known" [mixed] == .noSuchMethod && fate Ci ([first3] ++ famGrown one) "known" [mixed] == .noSuchMethod && refused ([first3] ++ famGrown one) S'
-- **The statement added:** callers at mixed types and boxes lose the method, at their line. **Dropped:** a body that needed it is refused at its own.
#guard fate S' (grown none (one := false) ++ [first2]) "first2" [mixed] == .right && fate S' (grown none (one := true) ++ [first2]) "first2" [mixed] == .noSuchMethod
#guard !refused (shape true true ++ [touch (under "Shape")]) S' && refused (shape true false ++ [touch (under "Shape")]) S'

/-! ## Adding an annotation -/

-- a caller at a union, right before, is refused at its own line
#guard !refused (grown none ++ [first2, caller "first2" (vec U)]) S' && refused (grown none ++ [me "first2" (annotated (under "X")) [("v", vec T)] T (v "a"), caller "first2" (vec U)]) S'
/-- **But it can change a value in silence:** where a wider method stands beside it, and where a test asks for the trait of a family whose method
is annotated. No call fails. -/
def beside2 (vs : List Var) : List Item := [me "g" vs [("v", vec T)] .any (v "a"), me "g" [] [("x", .any)] .any (.arg "x"), me "callg" [] [("v", vec U)] .any (f "g" [.arg "v"])]
#guard gives (beside2 one) "callg" [mixed] m S' && gives (beside2 (annotated one)) "callg" [mixed] mixed S'
def asks (vs : List Var) : List Item := grown none ++ [me "op" vs [("v", vec T)] M (.new M []), fam "X", me "asks" [] [("v", vec U)] .any (.test "v" (.con "X") (.field (.arg "v") "a") (.arg "v"))]
#guard gives (asks one) "asks" [mixed] m S' && gives (asks (annotated one)) "asks" [mixed] mixed S'

/-! ## An operation at the type, and one with `Self` inside another argument

The searches of §5 and §9 had neither. C, its forms and C by need fail there: the trait's declaration settles the call, whatever `Self` is.
The same rule closes it: such an operation is one of one type only (`atOneType`). -/

def typeOf (t : Ty) : Ty := .app "Type" [t]
/-- `zero(T)`: an argument `Type{Self}` -/
def zeros (one := false) : List Item := [.struct "Type" ["T"] [], .trait "Zero" [("zero", [typeOf Self], Self)] one] ++ members "Zero" fun t => [me "zero" [] [("t", typeOf t)] t (.new t [])]
/-- `zeroof(v::Vec{T})::T where {T <: Zero} = zero(T)` -/
def zeroOf (vs : List Var) : Item := me "zeroof" vs [("v", vec T)] T (f "zero" [.new (typeOf T) []])
#guard lacks (zeros ++ [zeroOf (under "Zero")]) "zeroof" [mixed] "zero" A && lacks (zeros ++ [zeroOf (under "Zero")]) "zeroof" [mixed] "zero" Ci
#guard fate { Ci with atOneType := true } (zeros ++ [zeroOf (under "Zero")]) "zeroof" [mixed] == .noSuchMethod && fate { Ci with atOneType := true } (zeros ++ [zeroOf (under "Zero")]) "zeroof" [pair M m m] == .right
#guard refused (zeros ++ [zeroOf (under "Zero")]) S' && fate S' (zeros ++ [zeroOf (annotated (under "Zero"))]) "zeroof" [pair M m m] == .right
#guard [fate S' (zeros true ++ [zeroOf (under "Zero")]), fate O' (zeros ++ [zeroOf (under "Zero")])].all fun r => r "zeroof" [pair M m m] == .right && r "zeroof" [mixed] == .noSuchMethod
/-- `isin(x, v::Vec{Self})`, and a method with no variable at all: `has(v::Vec{Union{M,S}}) = isin(v.a, v)` -/
def isin : List Item := [.trait "In" [("isin", [Self, vec Self], int)]] ++ members "In" fun t => [me "isin" [] [("x", t), ("v", vec t)] int (.new int [])]
def has : Item := me "has" [] [("v", vec U)] int (f "isin" [v "a", .arg "v"])
/-- the same with the trait for the element's type -/
def hasX : Item := me "hasx" [] [("v", vec (.con "In"))] int (f "isin" [v "a", .arg "v"])
#guard [A, B', C', Cu, Cf, Ck, Ci, D'].all fun r => fails r (isin ++ [has]) "has" [mixed] && fails r (isin ++ [hasX]) "hasx" [pair (.con "In") m s]
#guard [C', Cu, Cf, Ck, Ci, B', D'].all fun r => refused (isin ++ [has]) { r with atOneType := true } && refused (isin ++ [hasX]) { r with atOneType := true }
#guard [S', O'].all fun r => refused (isin ++ [has]) r && refused (isin ++ [hasX]) r
-- B', and D' where nothing is annotated, take `zeroof` at a union too. There the one rule also refuses it at one type: the repair would have to read the call.
#guard [B', D'].all fun r => fails r (zeros ++ [zeroOf (under "Zero")]) "zeroof" [mixed] && fate { r with atOneType := true } (zeros ++ [zeroOf (under "Zero")]) "zeroof" [pair M m m] == .refused

/-! ## A definition read before a later one, and after it

No later definition makes a verdict false: what is accepted beside an earlier method has a result within that one's wherever both take a call.
But read again, a body can be refused. The branch below is dead, since no `Vec` is in `Num`; and the later `handle` has a wider result. -/

def handle : Item := me "handle" (under "Num") [("x", T)] T (.arg "x")
def handleVec : Item := me "handle" [{ name := "#1", bound := .con "Num", named := false }] [("v", vec (.var "#1"))] .any (.arg "v")
def dead : Item := me "dead" [] [("v", vec (.con "Num"))] (vec (.con "Num")) (.test "v" (.con "Num") (f "handle" [.arg "v"]) (.arg "v"))
#guard [A, C', Cf, Ci, S', O'].all fun r => fate r (num false ++ [handle, dead, handleVec]) "dead" [pair (.con "Num") m s] == .right && refused (num false ++ [handle, handleVec, dead]) r
-- what would make the branch live is refused, whoever writes it: the two results disagree at a `Vec` in `Num`
def joins : List Item := [me "add" one [("v", vec T), ("w", vec T)] (vec T) (.arg "v"), fam "Num"]
#guard [A, C', Cf, Ci, S', O'].all fun r => !refused (num false ++ [handle, dead] ++ joins) r && refused (num false ++ [handle, dead, handleVec] ++ joins) r

/-! ## S with the annotations written by a tool, and C by need -/

/-- The annotations that the check asks for, written by a tool (`World.decideMethod`). -/
def tool (r : Rule) : Rule := { r with inferred := .always }
-- where no box is near they take the same calls, but for an operation on two `Self` behind a test: in S the value may be a box, annotated or not
def behind : Item := me "behind" one [("x", T)] .any (.test "x" (.con "Adds") (f "plus" [.arg "x", .arg "x"]) (.arg "x"))
#guard fate Ci [behind] "behind" [m] == .right && refused [behind] (tool S') && fate (tool O') [behind] "behind" [m] == .right && fate (tool { S' with noBoxEver := true }) [behind] "behind" [m] == .right
-- under S the author tests for a type instead of the trait, or the trait says "one type"
def doubles (vs : List Var) : Item := me "double" vs [("x", T)] T (f "plus" [.arg "x", .arg "x"])
#guard fate S' [doubles (annotated (under "Adds")), me "behind" one [("x", T)] .any (.test "x" M (f "double" [.arg "x"]) (.arg "x"))] "behind" [m] == .right
#guard fate (tool S') (num true ++ [me "behind" one [("x", T)] .any (.test "x" (.con "Num") (f "add" [.arg "x", .arg "x"]) (.arg "x"))]) "behind" [m] == .right

end TraitBound.Known

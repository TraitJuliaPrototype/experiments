import Formal.Stated
/-! The cases that hold `rules.jl` to the model (E-1036). Each line: the case, the rule, and how the call fares. `cases.jl` prints the same lines from the build's
side; `cases.sh` compares them. `taken`: the method is entered, whatever comes then. `refused`: a definition of the program is. `line`: B', the call's own line. -/
open TraitBound TraitBound.Known

def rules : List (String × Rule) := [("today", A), ("B", B'), ("C", Cf), ("Ci", { Ci with atOneType := true }), ("S", S'), ("O", O')]
def said : Fate → String
  | .refused => "refused" | .noSuchMethod => "no method" | .lineRefused => "line" | .right => "taken" | .lacksMethod => "taken" | .other => "?"

/-- `Num` states that its `T` is one type and has an operation on two `Self`; `Quiet` has one and says nothing; `Shape2` has `Self` alone. -/
def quiet : List Item := .trait "Quiet" [("join", [Self, Self], Self)] :: members "Quiet" fun t => [me "join" [] [("x", t), ("y", t)] t (.arg "x")]
def firstNum : Item := me "firstnum" (under "Num") [("v", vec T)] T (v "a")
def addNum : Item := me "addnum" (under "Num") [("v", vec T)] T (f "add" [v "a", v "b"])
def firstQuiet : Item := me "firstquiet" (under "Quiet") [("v", vec T)] T (v "a")
def joinQuiet (vs : List Var) : Item := me "joinquiet" vs [("v", vec T)] T (f "join" [v "a", v "b"])
def twoAnn : Item := me "twoann" (annotated one) [("v", vec T)] T (f "same1" [v "a", v "b"])
def same1ann : Item := me "same1" (annotated one) [("x", T), ("y", T)] T (.arg "x")
def same1' : Rule → Item := fun _ => same1
def keepNum : Item := me "keepnum" (under "Num") [("x", T)] T (.arg "x")
def colFirst : List Item := [colTrait, bothAt (vec T) one (v "a"), fam "Col", usetwo]
def colTwo (vs : List Var) : List Item := [same1, colTrait, bothAt (vec T) vs (f "same1" [v "a", v "b"]), fam "Col", usetwo]
def U2 : Val := pair (vec U) mixed mixed

def theCases : List (String × List Item × String × List Val) := [
  ("first1 at a union", [first1], "first1", [mixed]),
  ("first1 at one type", [first1], "first1", [pair M m m]),
  ("first1 at a type that holds a union", [first1], "first1", [U2]),
  ("two at a union", [same1, two], "two", [mixed]),
  ("two annotated, at a union", [same1, twoAnn], "twoann", [mixed]),
  ("two annotated, at one type", [same1, twoAnn], "twoann", [pair M m m]),
  ("two annotated, at a type that holds a union", [same1, twoAnn], "twoann", [U2]),
  ("say at a union", [say], "say", [mixed]),
  ("say at boxes", [say], "say", [pair (.box "Speaks") (box "Speaks" m) (box "Speaks" s)]),
  ("firstnum at a union", num true ++ [firstNum], "firstnum", [mixed]),
  ("firstnum at boxes", num true ++ [firstNum], "firstnum", [boxes2 "Num"]),
  ("addnum at one type", num true ++ [addNum], "addnum", [pair M m m]),
  ("addnum at a union", num true ++ [addNum], "addnum", [mixed]),
  ("firstquiet at a union", quiet ++ [firstQuiet], "firstquiet", [mixed]),
  ("firstquiet at boxes", quiet ++ [firstQuiet], "firstquiet", [boxes2 "Quiet"]),
  ("joinquiet at one type", quiet ++ [joinQuiet (under "Quiet")], "joinquiet", [pair M m m]),
  ("joinquiet annotated, at a union", quiet ++ [joinQuiet (annotated (under "Quiet"))], "joinquiet", [mixed]),
  ("keepnum at a box", num true ++ [keepNum], "keepnum", [box "Num" m]),
  ("a family whose method takes a union", colFirst, "usetwo", [mixed]),
  ("a family whose method needs one type", colTwo one, "usetwo", [mixed]),
  ("the same, annotated", colTwo (annotated one), "usetwo", [mixed]),
  ("the same, annotated, at one type", colTwo (annotated one), "usetwo", [pair M m m]),
  ("a checked caller at a union, of first1", [first1, caller "first1" (vec U)], "caller", [mixed]),
  ("a checked caller at a union, of twoann", [same1, twoAnn, caller "twoann" (vec U)], "caller", [mixed])]

#eval do for (n, p, fn, args) in theCases do for (r, rule) in rules do IO.println s!"CASE\t{n}\t{r}\t{said (fate rule p fn args)}"

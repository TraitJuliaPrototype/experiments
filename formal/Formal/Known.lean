import Formal.Program
/-!
# The known cases

Each is a program that was run on the build too: `build/known.jl`, `build/logs/known.log`. `#guard` makes the file fail to
compile if the model says otherwise. `Vec{T}`, a struct with two fields, stands for a vector.
-/
namespace TraitBound.Known
open TraitBound

/-! ## The package that all of them use -/

def T : Ty := .var "T"
def Self : Ty := .var "Self"
def M : Ty := .con "M"
def S : Ty := .con "S"
def int : Ty := .con "Int"
def vec (t : Ty) : Ty := .app "Vec" [t]
def oneOf (t : Ty) : Ty := .app "OneOf" [t]
def v (x : String) : Ex := .field (.arg "v") x
def f (fn : String) (args : List Ex) : Ex := .call fn args

def base : List Item := [
  .struct "Int", .struct "M", .struct "S",
  .struct "Vec" ["T"] [("a", T), ("b", T)],
  .struct "OneOf" ["U"] [("held", .var "U")],
  .trait "Adds" [("plus", [Self, Self], Self)],         -- `Self` in two places
  .trait "Speaks" [("speak", [Self], int)],              -- `Self` alone
  .trait "Splits" [("pieces", [Self], vec Self)],        -- `Self` inside the result
  .trait "Again" [("again", [Self], Self)]]              -- `Self` as the plain result
  ++ [M, S].flatMap (fun t => [
    .method { fn := "plus", params := [("x", t), ("y", t)], result := t, body := .arg "x" },
    .method { fn := "speak", params := [("x", t)], result := int, body := .new int [] },
    .method { fn := "pieces", params := [("x", t)], result := vec t, body := .new (vec t) [.arg "x", .arg "x"] },
    .method { fn := "again", params := [("x", t)], result := t, body := .arg "x" },
    .implement { trait := "Adds", member := t }, .implement { trait := "Speaks", member := t },
    .implement { trait := "Splits", member := t }, .implement { trait := "Again", member := t }])

/-! ## The generic methods -/

/-- `function add(v::Vec{T})::T where {T<:Adds}; plus(v.a, v.b); end` -/
def add : Item := .method { fn := "add", vars := [{ name := "T", bound := .con "Adds" }], params := [("v", vec T)], result := T, body := f "plus" [v "a", v "b"] }
def same1 : Item := .method { fn := "same1", vars := [{ name := "T" }], params := [("x", T), ("y", T)], result := T, body := .arg "x" }
/-- `function two(v::Vec{T})::T where {T}; same1(v.a, v.b); end` -/
def two : Item := .method { fn := "two", vars := [{ name := "T" }], params := [("v", vec T)], result := T, body := f "same1" [v "a", v "b"] }
/-- The trait `Col`, its member `Vec{T} where T`, and the member's method, which needs two values of one type. -/
def col : List Item := [same1,
  .trait "Col" [("both", [Self], .any)],
  .method { fn := "both", vars := [{ name := "T" }], params := [("v", vec T)], result := T, body := f "same1" [v "a", v "b"] },
  .implement { trait := "Col", member := vec T, vars := [{ name := "T" }] }]
/-- `usetwo(c::Col) = both(c)`: no variable, a value known by its trait -/
def usetwo : Item := .method { fn := "usetwo", params := [("c", .con "Col")], body := f "both" [.arg "c"] }
/-- `anon(v::Vec{<:Adds})::Adds = plus(v.a, v.b)`: the variable has no name -/
def anon : Item := .method { fn := "anon", vars := [{ name := "_1", bound := .con "Adds", named := false }], params := [("v", vec (.var "_1"))], result := .con "Adds", body := f "plus" [v "a", v "b"] }
/-- `toint(x::T) where T`, a one; then `function nar(a::T)::Int where {T}; a isa Adds ? toint(plus(a, a)) : 0; end` -/
def toint : Item := .method { fn := "toint", vars := [{ name := "T" }], params := [("x", T)], result := int, body := .new int [] }
def nar : Item := .method { fn := "nar", vars := [{ name := "T" }], params := [("a", T)], result := int, body := .test "a" (.con "Adds") (f "toint" [f "plus" [.arg "a", .arg "a"]]) (.new int []) }
def pk : Item := .method { fn := "pk", vars := [{ name := "T", bound := .con "Splits" }], params := [("x", T), ("y", T)], result := T, body := .arg "y" }
/-- `function ps(v::Vec{T})::T where {T<:Splits}; pk(v.a, pieces(v.a).a); end` -/
def ps : Item := .method { fn := "ps", vars := [{ name := "T", bound := .con "Splits" }], params := [("v", vec T)], result := T, body := f "pk" [v "a", .field (f "pieces" [v "a"]) "a"] }
/-- `cplus(b::Dynamic{Adds})::Adds = plus(b, b)`: no variable and no test -/
def cplus : Item := .method { fn := "cplus", params := [("b", .box "Adds")], result := .con "Adds", body := f "plus" [.arg "b", .arg "b"] }
def ag : Item := .method { fn := "ag", vars := [{ name := "T", bound := .con "Again" }], params := [("x", T)], result := T, body := f "again" [.arg "x"] }
def say : Item := .method { fn := "say", vars := [{ name := "T", bound := .con "Speaks" }], params := [("v", vec T)], result := int, body := f "speak" [v "b"] }
def sayanon : Item := .method { fn := "sayanon", vars := [{ name := "_1", bound := .con "Speaks", named := false }], params := [("v", vec (.var "_1"))], result := int, body := f "speak" [v "b"] }
def first1 : Item := .method { fn := "first1", vars := [{ name := "T" }], params := [("v", vec T)], result := T, body := v "a" }
def dup : Item := .method { fn := "dup", vars := [{ name := "T" }], params := [("x", T)], result := vec T, body := .new (vec T) [.arg "x", .arg "x"] }
def nsp : Item := .method { fn := "nsp", vars := [{ name := "T" }], params := [("a", T)], result := int, body := .test "a" (.con "Speaks") (f "speak" [.arg "a"]) (.new int []) }

/-! ## Values -/

def m : Val := .obj M []
def s : Val := .obj S []
def U : Ty := .union M S
def pair (t : Ty) (a b : Val) : Val := .obj (vec t) [a, b]
/-- `Vec{Union{M,S}}(M(), S())` -/
def mixed : Val := pair U m s
def box (trait : String) (x : Val) : Val := .obj (.box trait) [x]

/-- What the call gives, if the whole program passes the check. -/
def run (items : List Item) (fn : String) (args : List Val) (rule : Rule := A) : Option End :=
  match load rule (base ++ items) with | .ok w => some (w.call 100 fn args) | .error _ => none
/-- The program passes the check, and the call ends in "no method" of the function named. -/
def lacks (items : List Item) (fn : String) (args : List Val) (missing : String) (rule : Rule := A) : Bool :=
  match run items fn args rule with | some (.noMethod g _) => g == missing | _ => false
/-- The program passes the check, and the call gives this value. -/
def gives (items : List Item) (fn : String) (args : List Val) (x : Val) (rule : Rule := A) : Bool := run items fn args rule == some (.value x)

/-! ## Wrong: each passes today's check and ends in "no method", as on the build -/

#guard lacks [add] "add" [mixed] "plus"                                   -- 1118, with a bound
#guard lacks [same1, two] "two" [mixed] "same1"                           -- 1118, without one
#guard lacks (col ++ [usetwo]) "usetwo" [mixed] "same1"                   -- 1181
#guard lacks [anon] "anon" [mixed] "plus"                                 -- 1206
#guard lacks [toint, nar] "nar" [box "Adds" m] "plus"                            -- 1182
#guard lacks [pk, ps] "ps" [pair (.box "Splits") (box "Splits" m) (box "Splits" m)] "pk"   -- 1184
#guard lacks [cplus] "cplus" [box "Adds" m] "plus"                        -- new: a box that the code names

/-! ## Right: each passes the check and gives its value, as on the build -/

#guard gives [add] "add" [pair M m m] m
#guard gives [same1, two] "two" [pair M m m] m
#guard gives [same1, two] "two" [pair U m m] m                            -- a union, and the two values happen to agree
#guard gives (col ++ [usetwo]) "usetwo" [pair M m m] m
#guard gives [anon] "anon" [pair M m m] m
#guard gives [toint, nar] "nar" [m] (.obj int [])
#guard gives [toint, nar] "nar" [mixed] (.obj int [])                                  -- the test says no
#guard gives [pk, ps] "ps" [pair M m m] m
#guard gives [say] "say" [mixed] (.obj int [])                            -- `Self` alone, at a union
#guard gives [say] "say" [pair (.box "Speaks") (box "Speaks" m) (box "Speaks" s)] (.obj int [])   -- and at a box
#guard gives [sayanon] "sayanon" [mixed] (.obj int [])
#guard gives [nsp] "nsp" [box "Speaks" s] (.obj int [])
#guard gives [first1] "first1" [mixed] m
#guard gives [dup] "dup" [m] (pair M m m)
#guard gives [ag] "ag" [box "Again" m] (box "Again" m)                -- the declared result `T` boxes it again

/-- The union held in one type is a member of its own (finding 1211), and the four methods that failed run at it. -/
def held : List Item := [
  .method { fn := "plus", params := [("x", oneOf U), ("y", oneOf U)], result := oneOf U, body := .arg "x" },
  .implement { trait := "Adds", member := oneOf U }]
def heldPair : Val := pair (oneOf U) (.obj (oneOf U) [m]) (.obj (oneOf U) [s])
#guard gives (held ++ [add]) "add" [heldPair] (.obj (oneOf U) [m])
#guard gives (held ++ [same1, two]) "two" [heldPair] (.obj (oneOf U) [m])
#guard gives (held ++ [anon]) "anon" [heldPair] (.obj (oneOf U) [m])

/-- A type that joins after the methods were checked. -/
def later : List Item := [.struct "Ft", .method { fn := "plus", params := [("x", .con "Ft"), ("y", .con "Ft")], result := .con "Ft", body := .arg "x" },
  .implement { trait := "Adds", member := .con "Ft" }]
def ft : Val := .obj (.con "Ft") []
#guard gives ([add] ++ later) "add" [pair (.con "Ft") ft ft] ft
#guard gives ([toint, nar] ++ later) "nar" [ft] (.obj int [])

/-! ## Wrong, and refused by the check -/

def refused (items : List Item) (rule : Rule := A) : Bool := (run items "" [] rule).isNone
-- `bad(v::Vec{T}) where {T} = plus(v.a, v.b)`: nothing says that a `T` adds
#guard refused [.method { fn := "bad", vars := [{ name := "T" }], params := [("v", vec T)], body := f "plus" [v "a", v "b"] }]
-- the union is written, and the pair without a method is seen
#guard refused [.method { fn := "bad", params := [("v", vec U)], body := f "plus" [v "a", v "b"] }]
-- a membership without its method
#guard refused [.struct "Ft", .implement { trait := "Adds", member := .con "Ft" }]

end TraitBound.Known

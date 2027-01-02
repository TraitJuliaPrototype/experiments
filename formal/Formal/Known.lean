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

/-! ## Programs that the work on S4 brought -/

def U : Ty := .union M S
/-- `selfres(x::T)::Vec{T} where {T<:Again} = Vec(again(x), x)`: an operation with the plain result `Self`, at a box -/
def selfres : List Item := [.method { fn := "selfres", vars := [{ name := "T", bound := .con "Again" }], params := [("x", T)], result := vec T, body := f "Vec" [f "again" [.arg "x"], .arg "x"] }]
/-- `g` takes the first of two; `callg(x::M, y::S) = g(Vec{Union{M,S}}(x, y))`; later a narrower `g` needs two of one type. -/
def narrowerLater : List Item := [
  .method { fn := "g", vars := [{ name := "T" }], params := [("v", vec T)], result := T, body := v "a" },
  .method { fn := "callg", params := [("x", M), ("y", S)], result := U, body := f "g" [.new (vec U) [.arg "x", .arg "y"]] },
  .method { fn := "g", vars := [{ name := "T", bound := .con "Adds" }], params := [("v", vec T)], result := T, body := f "plus" [v "a", v "b"] }]
/-- A cell of `Any` forgets that its `Vec{Union{M,S}}` holds a union; `look` then finds it in `Col`. -/
def forgotten : List Item := col ++ [.struct "Cell" [] [("held", .any)],
  .method { fn := "ask", params := [("x", .any)], body := .test "x" (.con "Col") (f "both" [.arg "x"]) (.arg "x") },
  .method { fn := "look", params := [("c", .con "Cell")], body := f "ask" [.field (.arg "c") "held"] },
  .method { fn := "put", params := [("v", vec U)], result := .con "Cell", body := .new (.con "Cell") [.arg "v"] },
  .method { fn := "through", params := [("v", vec U)], body := f "look" [f "put" [.arg "v"]] }]
/-- `ann(c::T) where {@enforce_concrete_only T <: Col} = both(c)`: `T` is one type, `Vec{Union{M,S}}` -/
def ann : List Item := col ++ [.method { fn := "ann", vars := [{ name := "T", bound := .con "Col", one := true }], params := [("c", T)], body := f "both" [.arg "c"] }]

/-- `same2(v::Vec{T}) = v`, and `handon(v::Vec{<:Adds})::Any = same2(v)`: nothing here needs two values of one type -/
def handon : List Item := [.method { fn := "same2", vars := [{ name := "T" }], params := [("v", vec T)], result := vec T, body := .arg "v" },
  .method { fn := "handon", vars := [{ name := "_1", bound := .con "Adds", named := false }], params := [("v", vec (.var "_1"))], body := f "same2" [.arg "v"] }]
/-- The smallest that the search found against A: `beside(v::Vec{T}, x::T)::Vec{T} = Vec(v.a, x)`, and `double(x::T)::T where {T<:Adds} = plus(x, x)`. -/
def beside : List Item := [.method { fn := "beside", vars := [{ name := "T" }], params := [("v", vec T), ("x", T)], result := vec T, body := f "Vec" [v "a", .arg "x"] }]
def double : List Item := [.method { fn := "double", vars := [{ name := "T", bound := .con "Adds" }], params := [("x", T)], result := T, body := f "plus" [.arg "x", .arg "x"] }]
/-- the same as `selfres`, at a box that the code names: the check sees an `Again` and a box, and refuses it -/
def direct : List Item := [.method { fn := "direct", params := [("x", .box "Again")], result := vec (.box "Again"), body := f "Vec" [f "again" [.arg "x"], .arg "x"] }]
/-- `pairup(v::Vec{<:Adds})::Adds = Vec(v.a, v.b).a` -/
def pairup : List Item := [.method { fn := "pairup", vars := [{ name := "_1", bound := .con "Adds", named := false }], params := [("v", vec (.var "_1"))], result := .con "Adds", body := .field (f "Vec" [v "a", v "b"]) "a" }]

/-! ## Values -/

def m : Val := .obj M []
def s : Val := .obj S []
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
#guard lacks [cplus] "cplus" [box "Adds" m] "plus"                        -- 1263: a box that the code names
#guard lacks beside "beside" [mixed, s] "Vec"
#guard lacks double "double" [box "Adds" m] "plus"
#guard lacks selfres "selfres" [box "Again" m] "Vec"                      -- 1264: a plain result `Self`, at a box
#guard lacks pairup "pairup" [mixed] "Vec"                                -- 1206, and no operation
#guard lacks ann "ann" [mixed] "same1"                                    -- 1181, at a variable
#guard lacks narrowerLater "callg" [m, s] "plus"                          -- 1266: a narrower method that comes later
#guard lacks forgotten "through" [mixed] "same1"                          -- 1267: a field typed `Any`
/-! The same through a checked caller, `caller(x::t) = fn(x)`, at the types of the values. -/
def caller (fn : String) (t : Ty) : Item := .method { fn := "caller", params := [("x", t)], body := f fn [.arg "x"] }
#guard lacks [add, caller "add" (vec U)] "caller" [mixed] "plus"
#guard lacks [same1, two, caller "two" (vec U)] "caller" [mixed] "same1"
#guard lacks (col ++ [usetwo, caller "usetwo" (vec U)]) "caller" [mixed] "same1"
#guard lacks [anon, caller "anon" (vec U)] "caller" [mixed] "plus"
#guard lacks [toint, nar, caller "nar" (.box "Adds")] "caller" [box "Adds" m] "plus"
#guard lacks [pk, ps, caller "ps" (vec (.box "Splits"))] "caller" [pair (.box "Splits") (box "Splits" m) (box "Splits" m)] "pk"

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
#guard gives [say, caller "say" (vec U)] "caller" [mixed] (.obj int [])
#guard gives beside "beside" [pair M m m, m] (pair M m m)
#guard gives double "double" [m] m
#guard gives selfres "selfres" [m] (pair M m m)
#guard gives handon "handon" [mixed] mixed                                -- 1268: right today, and not under C as worded
#guard gives pairup "pairup" [pair M m m] m
#guard gives ann "ann" [pair M m m] m
#guard gives forgotten "through" [pair U m m] m
#guard gives (narrowerLater.take 2) "callg" [m, s] m                      -- before the narrower method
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

/-! ## What the comparison with the build corrected (E-1031): `build/differ.jl`, `build/plain.jl`

Each rule of dispatch, by two methods `p` and `q` that both take the call: which one is narrower, or neither. -/

def sig (vars : List Var) (params : List Ty) : Method := { fn := "p", vars, params := ["x", "y", "z"].zip params, body := .arg "x" }
def w0 : World := (load A (base ++ col)).toOption.getD {}
def order (p q : Method) : Bool × Bool := (w0.narrower p q, w0.narrower q p)
def tv : List Var := [{ name := "T" }]
def tx : List Var := [{ name := "T", bound := .con "Adds" }]
#guard order (sig tv [vec T]) (sig tx [T]) == (true, false)             -- a closed type comes before a trait, whether it is in it or not (traits §6.2)
#guard order (sig tv [vec (vec T)]) (sig tx [vec T]) == (true, false)   -- inside a parameter too
#guard order (sig tv [T, .con "Adds"]) (sig tv [T, T]) == (true, false)   -- argument by argument, from here on as in v1.13.2
#guard order (sig tv [M, M, T]) (sig tv [M, T, T]) == (true, false)
#guard order (sig tx [.con "Adds", M]) (sig tx [T, T]) == (true, false)
#guard order (sig tv [M, .any]) (sig tv [T, T]) == (false, false)
#guard order (sig tx [M, .any]) (sig tx [T, T]) == (false, false)
-- a union that holds a part of an abstract type comes before it; of two unions that share a part, neither
def w1 : World := (load A [.abstract "Ab", .struct "M", .struct "S" [] [] (.con "Ab"), .struct "N"]).toOption.getD {}
def order1 (p q : List Ty) : Bool × Bool := (w1.narrower (sig [] p) (sig [] q), w1.narrower (sig [] q) (sig [] p))
#guard order1 [U] [.con "Ab"] == (true, false)
#guard (w1.narrower (sig [{ name := "T", bound := U }] [T]) (sig [] [.con "Ab"]), w1.narrower (sig [] [.con "Ab"]) (sig [{ name := "T", bound := U }] [T])) == (true, false)   -- a variable bounded by it too
#guard order1 [U] [.union (.con "N") S] == (false, false)
#guard order1 [.union (.con "N") S] [.union M (.con "Ab")] == (true, false)
#guard order1 [U, .any] [.con "Ab", M] == (false, false)
-- a type comes before an abstract type that it is declared under, at other parameters too
def w2 : World := (load A [.struct "M", .struct "N", .abstract "Am" ["T"], .struct "Va" ["T"] [("a", T)] (.app "Am" [T])]).toOption.getD {}
def order2 (p q : List Ty) : Bool × Bool := (w2.narrower (sig tv p) (sig tv q), w2.narrower (sig tv q) (sig tv p))
#guard order2 [.app "Va" [T]] [.app "Am" [M]] == (true, false)
#guard order2 [.app "Va" [T], .any] [.app "Am" [M], .con "N"] == (false, false)
#guard w2.narrower (sig tv [.app "Va" [T]]) (sig tv [.app "Am" [T]])
-- a box takes an operation's other `Self` only where the trait takes it: no method of `plus` at `(box, Vec{M})`
#guard w0.pick "plus" [.box "Adds", vec M] matches .none
#guard w0.pick "plus" [.box "Adds", M] matches .one ..

/-! ## Wrong, and refused by the check -/

def refused (items : List Item) (rule : Rule := A) : Bool := (run items "" [] rule).isNone
-- `bad(v::Vec{T}) where {T} = plus(v.a, v.b)`: nothing says that a `T` adds
#guard refused [.method { fn := "bad", vars := [{ name := "T" }], params := [("v", vec T)], body := f "plus" [v "a", v "b"] }]
-- the union is written, and the pair without a method is seen
#guard refused [.method { fn := "bad", params := [("v", vec U)], body := f "plus" [v "a", v "b"] }]
#guard refused direct
-- `tst(x::Vec{T}, y::M)::Vec{T} where {T} = x isa Vec{M} ? y : x`: the branch is taken where `T` is `M` (E-1031)
#guard refused [.method { fn := "tst", vars := [{ name := "T" }], params := [("x", vec T), ("y", M)], result := vec T, body := .test "x" (vec M) (.arg "y") (.arg "x") }]
-- `g(x::T)::T where {T} = x`, then `g(x::Adds)::Dynamic{Adds}`: a caller that knows its `T` gets a box. The build takes it (1314)
def idg : Item := .method { fn := "g", vars := [{ name := "T" }], params := [("x", T)], result := T, body := .arg "x" }
#guard refused [idg, .method { fn := "g", params := [("x", .con "Adds")], result := Ty.box "Adds", body := .new (Ty.box "Adds") [.arg "x"] }]
-- `g(x::Col)::Col = x`, then `g(x::Vec{T})::Any where {T}`: they overlap at a `Vec` that is in the trait
#guard refused (col ++ [.method { fn := "g", params := [("x", .con "Col")], result := .con "Col", body := .arg "x" },
  .method { fn := "g", vars := [{ name := "T" }], params := [("x", vec T)], result := .any, body := .arg "x" }])
-- `g(x::T, y::T)::T where {T} = x`, then `g(x::T, y::Adds)::Adds`: at two values of one type
#guard refused [.method { fn := "g", vars := [{ name := "T" }], params := [("x", T), ("y", T)], result := T, body := .arg "x" },
  .method { fn := "g", vars := [{ name := "T" }], params := [("x", T), ("y", .con "Adds")], result := .con "Adds", body := .arg "y" }]
-- `g(x::T)::T where {T} = x`, then `g(x::Union{M,S})::Union{M,S}`: a caller with an `M` may get an `S`
#guard refused [idg, .method { fn := "g", params := [("x", U)], result := U, body := .arg "x" }]
-- the same with an abstract type: `g(x::Ab)::Ab`, where a caller with a `K` may get an `L`
#guard refused [.abstract "Ab", .struct "K" [] [] (.con "Ab"), .struct "L" [] [] (.con "Ab"), idg, .method { fn := "g", params := [("x", .con "Ab")], result := .con "Ab", body := f "L" [] }]
-- and where a variable stands for a trait: `g(x::Vec{<:Adds}, y::T)::T`, then `g(x::Vec{T}, y::T)::T = x.a`, at a `Vec{Adds}` with an `S` and an `M`
def addsT : Var := { name := "T", bound := .con "Adds" }
#guard refused [.method { fn := "g", vars := [{ name := "_1", bound := .con "Adds", named := false }, addsT], params := [("x", vec (.var "_1")), ("y", T)], result := T, body := .arg "y" },
  .method { fn := "g", vars := [addsT], params := [("v", vec T), ("y", T)], result := T, body := v "a" }]
-- two methods that tie at every call, and two that tie at `M` alone: the check asks for a method at the stand-in, and `S4` is silent on a tie (E-1031)
def tq : Ty := .var "Q"
def tie (fn : String) (ps : List Ty) (body : Ex) : Item :=
  .method { fn, vars := ["T", "Q"].filterMap fun n => if ps.any (fun p => p == .var n || p == vec (.var n)) then some { name := n } else none, params := ["x", "y"].zip ps, result := M, body }
#guard refused [tie "p" [vec T, tq] (f "M" []), tie "p" [T, vec tq] (f "M" []), tie "q" [vec T, M] (f "p" [.arg "x", .arg "x"])]
#guard run [tie "p" [M, T] (f "M" []), tie "p" [T, M] (f "M" []), tie "q" [T, M] (f "p" [.arg "x", .arg "y"])] "q" [m, m] == some (.tied "p" [M, M])
-- a membership without its method
#guard refused [.struct "Ft", .implement { trait := "Adds", member := .con "Ft" }]

end TraitBound.Known

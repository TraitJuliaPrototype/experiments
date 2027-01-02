import Formal.Program
/-!
# A program of the model as Julia source
-/
namespace TraitBound

def commas (l : List String) : String := ", ".intercalate l

partial def Ty.julia : Ty → String
  | .any => "Any"
  | .app c [] => c
  | .app c ts => c ++ "{" ++ commas (ts.map Ty.julia) ++ "}"
  | .union a b => s!"Union\{{commas ((Ty.union a b).parts.map Ty.julia)}}"
  | .var x => x

partial def Ex.julia : Ex → String
  | .arg x => x
  | .field e x => s!"{e.julia}.{x}"
  | .new (.app "Type" [t]) [] => t.julia
  | .new t es => s!"{t.julia}({commas (es.map Ex.julia)})"
  | .call f es => s!"{f}({commas (es.map Ex.julia)})"
  | .test x t a b => s!"({x} isa {t.julia} ? {a.julia} : {b.julia})"

partial def Val.julia : Val → String
  | .obj (.app "Type" [t]) [] => t.julia
  | .obj t vs => s!"{t.julia}({commas (vs.map Val.julia)})"

def whereJulia (vs : List Var) : String :=
  let vs := vs.filter (·.named)
  if vs.isEmpty then "" else " where {" ++ commas (vs.map fun v => (if v.one then "@enforce_concrete_only " else "") ++ v.name ++ (if v.bound == .any then "" else " <: " ++ v.bound.julia)) ++ "}"

/-- A variable without a name is written `<:bound` in its place. -/
def unnamed (vs : List Var) : List (String × Ty) := (vs.filter (!·.named)).map fun v => (v.name, .var (if v.bound == .any then "<:Any" else "<:" ++ v.bound.julia))

def Item.julia : Item → String
  | .abstract c ps super => s!"abstract type {c}{if ps.isEmpty then "" else "{" ++ commas ps ++ "}"}{if super == .any then "" else " <: " ++ super.julia} end"
  | .struct c ps fs super bounds => s!"struct {c}{if ps.isEmpty then "" else "{" ++ commas (ps.map fun p => match bounds.lookup p with | some b => p ++ " <: " ++ b.julia | none => p) ++ "}"}{if super == .any then "" else " <: " ++ super.julia}; {"; ".intercalate (fs.map fun (x, t) => x ++ "::" ++ t.julia)} end"
  | .trait x ops oneType supers => s!"@trait {x}{if supers.isEmpty then "" else " <: (" ++ commas supers ++ ")"} begin {if oneType then "one type; " else ""}{"; ".intercalate (ops.map fun (f, as, r) => s!"{f}({commas ((List.range as.length).zip as |>.map fun (i, a) => s!"x{i}::{if a == .var "Self" && i == 0 then x else a.julia}")})::{r.julia}")} end"
  | .method m => s!"function {m.fn}({commas (m.params.map fun (x, t) => x ++ "::" ++ (t.subst (unnamed m.vars)).julia)})::{m.result.julia}{whereJulia m.vars}; {m.body.julia}; end" ++ (if m.plain then "   # plain" else "")
  | .implement m => s!"@implement {m.trait} {m.member.julia}{whereJulia m.vars}"

end TraitBound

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

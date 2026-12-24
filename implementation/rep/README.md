# rep: where the time behind the warnings of `@warn_not_fully_typed` goes (E-969, finding 665)

**The question.** Loading the five packages of [`../comp`](../comp/README.md) and getting the first result takes 14.3 s, 17.0 s with stage chk2, and 0.45 s without the reports behind the warnings
of `@warn_not_fully_typed`. Plain Julia takes 0.16 s. Where does the time go, and which rule lets the session do less?

**Builds, read only:** julia 62d9fc68ef (`wt/ops-julia2`), TraitWorld c3fc087 (`chk2`) as the base; the stage's branch is `rep` (`wt/rep-tw`), off it.

# What decides, written before the first change

*Nothing between this line and "What was found" is changed after the first run on a changed library.*

- **Time:** load and first result of comp's program with the warnings on, at most **2 s** (median of 5, `../comp/ttfx.sh`).
- **The same warnings:** the set of texts and how often each is shown are equal to the base's, on comp's program and on the gates' and corpus' programs that warn. A difference stands only where the old text is shown wrong.
  No warning is lost silently.
- **The library's load** not more than 2 % slower (median of 11, by turns); the size of its image stated.
- **Code in proportion:** the number of lines is stated.
- **What would show a fix wrong as a rule:** it names comp's program or one function; or a report depends on which reports came before it.
- If the only way is to make the reports lazy or shorter, that changes what a user sees: it is proposed, not built.

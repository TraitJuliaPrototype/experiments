# sides.jl: does a kept answer equal the answer from nothing? Asked by two processes, each by SIDE:
# - keep (without SIDE): it asks as a session does;
# - never: it keeps nothing from its first question on, and drops what a question made before the next.
# Each writes its answers to the file ANSWERS, and `sides.py` compares the two files. Never both in one process: a question asked with `_KEEP_CHECKS[] = false`
# between two others ends part of the kept code, and every later answer of the process is one that no session gives (finding 954).
const NEVER = get(ENV, "SIDE", "keep") == "never"
NEVER && isdefined(TraitWorld, :_KEEP_CHECKS) && (TraitWorld._KEEP_CHECKS[] = false)
before_question() = (NEVER && TraitWorld._drop_kept_checks!(); nothing)
# (what decides: the verdict, the calls refused, the errors printed by name, the calls that raise. A statement's number and form in a call's text, and which of
# a call's callers the report names, follow the order of inference, on the base too: `order.jl`, finding 863)
call_of(s) = replace(s, r"%\d+" => "%", r"φ \([^)]*\)+" => "φ", r"\s+" => " ")
decides(r) = (sort!(call_of.(r.refusals)), sort!([string(x[1]) for x in r.by_name]), length(r.raising), length(r.nomethods))
said(r) = sprint(show, MIME("text/plain"), r)
# an answer of the question `id`, the same on both sides
function answer(id, r, ms = 0)
    haskey(ENV, "ANSWERS") || return nothing
    open(ENV["ANSWERS"], "a") do io
        print(io, join((id, isfullytyped(r) ? "accepted" : "refused", string(decides(r)), said(r), string(ms)), '\x1f'), '\x1e')
    end
    return nothing
end
not_asked(id, err) = haskey(ENV, "ANSWERS") && open(io -> print(io, join((id, "not asked", first(sprint(showerror, err), 200), "", "0"), '\x1f'), '\x1e'), ENV["ANSWERS"], "a")

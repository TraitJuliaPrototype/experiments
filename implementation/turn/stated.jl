# The results of a test program's public methods, written by the check's own proposals (rule 5, stage turn): `include_stated(M, text)` includes the
# module `text`; where its end refuses it for results that are not written, each proposal is written on its method and the module included again. A
# program that gives a method no result is so one that says what the check found, and its other faults stand alone in the refusal.
# (The harnesses of the generated programs include it: ../ode/programs.jl, ../decl/pairs.jl, ../chk1-review/harness.jl, ../chk3/load.jl, …)
_root(e) = e isa LoadError ? _root(e.error) : e
_faults(e) = e isa TraitWorld.PackageCheckError ? [f for f in e.report.surface if f.rule == 5] : []
# the end of the bracket opened at `i`
function _closing(s, i)
    d = 0; k = i; text = false
    while k <= lastindex(s)
        c = s[k]
        if text; c == '\\' ? (k = nextind(s, k)) : c == '"' && (text = false)
        elseif c == '"'; text = true
        elseif c in "([{"; d += 1
        elseif c in ")]}"; d -= 1; d == 0 && return k end
        k = nextind(s, k)
    end
    return nothing
end
_args(s) = (d = 0; n = isempty(strip(s)) ? 0 : 1; for c in s; c in "([{" ? (d += 1) : c in ")]}" ? (d -= 1) : (c == ',' && d == 0 && (n += 1)); end; n)
# the line with the proposal `p`, `(f(x::T)::R) where {T}`, in place of the head of the definition it is of; nothing where none is found
function _write(line, p)
    q = lstrip(p, '('); name = q[1:prevind(q, findfirst('(', q))]
    pargs = (i = findfirst('(', q); q[nextind(q, i):prevind(q, _closing(q, i))])
    at = 1; found = nothing
    while (r = findnext(name * "(", line, at)) !== nothing
        at = nextind(line, last(r)); i = first(r); before = line[1:prevind(line, i)]
        occursin(r"(^|;|\"|@\w+|function|@eval)\s*(?:[A-Z]\w*\.)?$", before) || continue
        j = _closing(line, last(r)); j === nothing && continue
        h = match(r"\G( where (?:\{(?:[^{}]|\{[^{}]*\})*\}|\w+(?: *<: *\w+)?))*(?= = |;|$| *\n)", line, nextind(line, j)); h === nothing && continue
        args = first(split(line[nextind(line, last(r)):prevind(line, j)], ';'))
        ends = j + ncodeunits(h.match)
        kws = (a = line[nextind(line, last(r)):prevind(line, j)]; occursin(';', a) ? string(";", split(a, ';'; limit = 2)[2]) : "")
        exact = replace(args, " " => "") == replace(pargs, " " => "")
        (exact || found === nothing && _args(args) == _args(pargs)) && (found = (i, ends, args, kws, h.match))
        exact && break
    end
    found === nothing && return nothing
    i, ends, args, kws, wh = found
    # (a variable that a keyword's type alone names is in no signature: the definition's own `where` stays)
    kws == "" || (q = string(rstrip(first(split(q, " where ")), ')'), wh == "" ? "" : ")", wh); p = wh == "" ? q : "(" * q)
    k = findfirst('(', q); written = string(name, "(", args == "" || _args(args) != _args(pargs) || occursin("A1", p) ? pargs : args, kws, q[_closing(q, k):end])
    return string(line[1:prevind(line, i)], startswith(p, '(') ? "(" : "", written, line[nextind(line, prevind(line, ends + 1)):end])
end
function write_stated(text, faults)
    lines = split(text, '\n'); n = 0
    for f in faults
        m = match(r"^write `(.*?)` \(proposed", f.fix)
        m === nothing && continue
        new = _write(lines[f.line], m[1])
        new === nothing || (lines[f.line] = new; n += 1)
    end
    return join(lines, "\n"), n
end
function include_stated(M, text)
    for _ in 1:4
        e = try return Base.invokelatest(include_string, M, text) catch e; e end
        new, n = write_stated(text, _faults(_root(e)))
        n == 0 && throw(e)
        text = new
    end
    return include_string(M, text)
end

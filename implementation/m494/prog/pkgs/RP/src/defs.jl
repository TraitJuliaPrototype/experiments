# The members of every probe: FW fails its check at Grow (1.5 where Int is declared), GW and GV pass.
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
struct GV{P}; x::P; end
gsz(w::GV) = 2
@implement Grow GV{P} where {P}
nsp(@nospecialize(x::Grow)) = gsz(x)
nspf(n) = nsp(FW(n))
nspg(n) = nsp(GW(n))
ub(n) = nsp(FW(n)) + 1
constf() = nspf(3)
constg() = constf()
short(e) = "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 46)
run0(f) = try repr(f()) catch e; short(e) end
run1(f, x) = try repr(f(x)) catch e; short(e) end

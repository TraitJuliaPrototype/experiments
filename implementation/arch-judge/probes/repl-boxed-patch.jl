# repl-boxed-patch.jl (J1): evaluated before the prompt starts (`julia -i -e 'include(…)'`). The call that shows a result
# is handed to the backend in a box of one type, whatever the type of the value: plain v1.13.2 hands over a closure whose
# type holds the value's type, and compiles `put!(::Channel{Any}, ::Tuple{closure{T}, Int})` for each new T.
const REPLmod = Base.require_stdlib(Base.PkgId(Base.UUID("3fa0cd96-eef1-5676-8a61-b3b8758bbffb"), "REPL"))
@eval REPLmod begin
    struct AnyCall; f::Any; end
    (c::AnyCall)() = c.f()
    function call_on_backend(@nospecialize(f), backend::REPLBackendRef)
        applicable(f) || error("internal error: f is not callable")
        return exchange_on_backend(backend, (AnyCall(f), 2))
    end
end

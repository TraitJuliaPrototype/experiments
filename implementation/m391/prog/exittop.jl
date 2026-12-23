# m391 (E-847), no trait: SIGINT with `exit_on_sigint` (a precompile worker's setting) while the top level compiles or runs its next statement
const WHOLE = Ref(false); hook() = println("the hook sees the state ", WHOLE[] ? "whole" : "half done"); precompile(hook, ()); atexit(hook)
Base.exit_on_sigint(true); Base.sigatomic_begin()
ccall(:kill, Cint, (Cint, Cint), getpid(), 2)
t = time(); while time() - t < 0.5; end
WHOLE[] = true; Base.sigatomic_end(); sleep(20); println("no exit")

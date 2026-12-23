# m391 (E-848): a package whose `__init__` takes 3 s
module QI
const DONE = Ref(false)
__init__() = (t = time(); while time() - t < 3; GC.safepoint(); end; DONE[] = true; nothing)
end

# Gate (stage quick, E-978): a quick build uses an image of the packages only where a new process would load each of them as the
# build the image holds. A package with an extension and a preference is loaded, and an image's record is written for it as the
# writer of one does; the image itself is an empty file, for none is loaded here.
# - found as it is (the control, repeated after each change is taken back);
# - not found after a change to the package's source, to its extension's, to a preference, to the version the manifest names,
#   to its compatibility file; with another Julia; for another set of packages; where the record is cut short;
# - a package's image that is gone;
# - of the images kept, the last ones used stay, and what a killed writer left is removed;
# - what the session has in an earlier state than the program is named.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n272_no_stale_image.jl
using Test, TraitWorld
const TW = TraitWorld
const root = mktempdir()
const depot = mkpath(joinpath(root, "depot"))
pushfirst!(DEPOT_PATH, depot)
const uuids = (Pills = "0b2f6c52-6a51-4d0a-8f0c-1d2f3a4b5c61", Water = "0b2f6c52-6a51-4d0a-8f0c-1d2f3a4b5c62")
put(parts...) = (f = joinpath(root, parts[1:end-1]...); mkpath(dirname(f)); write(f, parts[end]); f)
put("Water", "Project.toml", "name = \"Water\"\nuuid = \"$(uuids.Water)\"\nversion = \"1.0.0\"\n")
put("Water", "src", "Water.jl", "module Water\nend\n")
const pills = "name = \"Pills\"\nuuid = \"$(uuids.Pills)\"\nversion = \"1.0.0\"\n[weakdeps]\nWater = \"$(uuids.Water)\"\n[extensions]\nWaterExt = \"Water\"\n"
put("Pills", "Project.toml", pills)
put("Pills", "src", "Pills.jl", "module Pills\nconst color = Base.get_preferences(Base.PkgId(@__MODULE__).uuid)\nBase.record_compiletime_preference(Base.PkgId(@__MODULE__).uuid, \"color\")\nend\n")
put("Pills", "ext", "WaterExt.jl", "module WaterExt\nusing Pills, Water\nend\n")
put("Pills2", "Project.toml", replace(pills, "1.0.0" => "2.0.0"))
put("Pills2", "src", "Pills.jl", "module Pills\nend\n")
put("Pills2", "ext", "WaterExt.jl", "module WaterExt\nusing Pills, Water\nend\n")
manifest(dir) = """
    julia_version = "$VERSION"
    manifest_format = "2.0"
    [[deps.Pills]]
    path = "../$dir"
    uuid = "$(uuids.Pills)"
    version = "1.0.0"
    weakdeps = ["Water"]
        [deps.Pills.extensions]
        WaterExt = "Water"
    [[deps.Water]]
    path = "../Water"
    uuid = "$(uuids.Water)"
    version = "1.0.0"
    """
put("project", "Project.toml", "[deps]\nPills = \"$(uuids.Pills)\"\nWater = \"$(uuids.Water)\"\n")
put("project", "Manifest.toml", manifest("Pills"))
pushfirst!(LOAD_PATH, joinpath(root, "project"))
@eval using Pills, Water
const ids = [Base.identify_package("Pills"), Base.identify_package("Water")]
const ext = Base.PkgId(Base.get_extension(Pills, :WaterExt))
held = [TW._Held(id, Base.module_build_id(Base.loaded_modules[id]), Base.pkgorigins[id].cachepath, Base.pkgorigins[id].path) for id in [ids; ext]]
function image(name; roots = ids, julia = TW._this_julia())
    d = mkpath(joinpath(TW._quick_dir(depot), name)); touch(joinpath(d, "image.so"))
    TW._write_record(TW._Prepared(d, julia, roots, held))
    return d
end
found(roots = ids) = (Base.invokelatest(empty!, Base.TOML_CACHE.d); p = TW._find_prepared(roots); p === nothing ? nothing : p.dir)
# the file `f` with another text, then as it was, times too
function changed(test, f, text)
    saved = tempname(); cp(f, saved); t = Libc.strftime("%Y-%m-%dT%H:%M:%S", mtime(f)) * string(mtime(f) % 1)[2:end]
    write(f, text)
    try
        return test()
    finally
        write(f, read(saved))
        run(`touch -d $t $f`)
    end
end

@testset "n272: an image of the packages is never stale" begin
    d = image("a")
    @test found() == d
    for (what, f, text) in (
            ("source", joinpath(root, "Pills", "src", "Pills.jl"), "module Pills\nconst more = 1\nend\n"),
            ("extension", joinpath(root, "Pills", "ext", "WaterExt.jl"), "module WaterExt\nusing Pills, Water\nconst more = 1\nend\n"),
            ("manifest", joinpath(root, "project", "Manifest.toml"), manifest("Pills2")),
            ("record cut short", joinpath(d, "record"), first(read(joinpath(d, "record"), String), 80)))
        @testset "$what" begin
            @test changed(found, f, text) === nothing
        end
        @test found() == d
    end
    put("project", "LocalPreferences.toml", "[Pills]\ncolor = \"red\"\n")
    @test found() === nothing
    rm(joinpath(root, "project", "LocalPreferences.toml"))
    @test found() == d
    @test found(ids[1:1]) === nothing
    # another Julia
    rm(d; recursive = true)
    image("b"; julia = replace(TW._this_julia(), string(VERSION) => "1.13.99"))
    @test found() === nothing
    # a package's image that is gone
    d = image("a")
    mv(held[1].cache, held[1].cache * ".away")
    @test found() === nothing
    mv(held[1].cache * ".away", held[1].cache)
    @test found() == d

    # the images kept: `a`, used last, stays
    rm(TW._quick_dir(depot); recursive = true)
    for (i, n) in enumerate(["a", "b", "c", "d", "e"])
        image(n; roots = n == "a" ? ids : ids[1:1])
        sleep(0.02)
    end
    touch(joinpath(TW._quick_dir(depot), "killed.pid")); mkpath(joinpath(TW._quick_dir(depot), "killed.new"))
    run(`touch -d "2 hours ago" $(joinpath(TW._quick_dir(depot), "killed.pid"))`)
    @test found() == joinpath(TW._quick_dir(depot), "a")
    redirect_stdout(TW._prune_prepared, devnull)
    @test readdir(TW._quick_dir(depot)) == ["a", "d", "e"]

    # what the session has in an earlier state
    @test TW._changed(held, String[]) == String[]
    @test TW._changed([TW._Held(h.id, h.build + (h.id == ids[1]), h.cache, h.source) for h in held], String[]) == ["Pills"]
end
println("n272_no_stale_image: OK")

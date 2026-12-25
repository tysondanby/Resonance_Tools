# Natural frequencies of the plates in an input file, printed as a one-page sheet.
using LMBase: check_keys, config_section, read_quantity, read_text, read_toml
using LMStructures: material, plate_bending_stiffness, plate_frequencies
using Unitful
include(joinpath(@__DIR__, "structs.jl"))
include(joinpath(@__DIR__, "fundamentalfrequency.jl"))

function read_material(t)
    check_keys(t, ["name", "E", "nu", "density"], "material")
    own = [haskey(t, k) for k in ("E", "nu", "density")]
    if haskey(t, "name")
        any(own) && error("[material]: give a name or E, nu and density, not both")
        m = material(read_text(t, "name"))
        hasproperty(m.model, :nu) || error("[material]: \"$(m.name)\" is not isotropic")
        return BasicMaterial(m.name, m.model.E, m.model.nu, m.model.rho)
    end
    all(own) || error("[material]: give a name, or all of E, nu and density")
    return BasicMaterial("from the input file", read_quantity(t, "E"; dimension = u"Pa", range = (1e6, 2e12)),
                         read_quantity(t, "nu"; range = (-0.99, 0.499)),
                         read_quantity(t, "density"; dimension = u"kg/m^3", range = (1.0, 3e4)))
end

function read_inputs(path)
    doc = read_toml(path)
    root = config_section(doc)
    check_keys(root, ["modes", "material", "plate"])
    use = read_material(config_section(doc, "material"))
    plates = map(root["plate"]) do t
        check_keys(t, ["name", "a", "b", "thickness"], "plate")
        len(key) = read_quantity(t, key; dimension = u"m", range = (1e-4, 100.0))
        (name = t["name"], plate = RectangularPlate(len("a"), len("b"), len("thickness"), (2, 2, 2, 2), use))
    end
    return (modes = Int(read_quantity(root, "modes"; range = (1, 100))), material = use, plates = plates)
end

solve(p) = [firstffrectangularplate(p.modes, x.plate) for x in p.plates]

function sheet(io, p, source)
    f = solve(p)
    m = p.material
    println(io, "Plate natural frequencies (inputs: $source)\n")
    println(io, "Material: $(m.name), E = $(m.E / 1e9) GPa, nu = $(m.nu), density = $(m.rho) kg/m^3")
    println(io, """

    Assumptions
      All four edges simply supported. Clamped edges raise the frequencies, free edges change the modes.
      Thin flat isotropic plate; no added mass of air, holes, stiffeners or attached masses.

    Sources
      Navier solution (Leissa, NASA SP-160), LMStructures plate_frequencies.
    """)
    for (x, fx) in zip(p.plates, f)
        println(io, "$(x.name): $(x.plate.a) x $(x.plate.b) x $(1000 * x.plate.h) mm thick [a, b in m]")
        println(io, "  frequencies [Hz]: ", join(round.(fx; digits = 1), ", "))
    end
    println(io, "\nValidation: tier 2 (exact thin-plate solution); no plate has been measured. See VALIDATIONS.md.")
    return f
end

if abspath(PROGRAM_FILE) == @__FILE__
    path = isempty(ARGS) ? joinpath(@__DIR__, "inputs.toml") : ARGS[1]
    sheet(stdout, read_inputs(path), basename(path))
end

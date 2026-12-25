# Run with: julia --project=. test/runtests.jl
using Test
include(joinpath(@__DIR__, "..", "run.jl"))

# simply supported rectangular plate, exact (Leissa, NASA SP-160, chapter 4)
function exact(a, b, h, E, nu, rho)
    D = E * h^3 / (12 * (1 - nu^2))
    return sort!(vec([pi / 2 * sqrt(D / (rho * h)) * ((m / a)^2 + (n / b)^2) for m in 1:12, n in 1:12]))[1:10]
end

@testset "Resonance_Tools" begin
    p = read_inputs(joinpath(@__DIR__, "..", "inputs.toml"))
    f = solve(p)
    @test f[1] ≈ exact(0.7, 0.3, 0.0055, 2.3e9, 0.35, 1040.0)
    @test f[1][1] ≈ 52.1 atol = 0.05

    # every declared input changes some output
    out(q) = solve(q)
    m = p.material
    for new in (BasicMaterial("", 1.1m.E, m.nu, m.rho), BasicMaterial("", m.E, 1.1m.nu, m.rho),
                BasicMaterial("", m.E, m.nu, 1.1m.rho))
        plates = [(name = x.name, plate = RectangularPlate(x.plate.a, x.plate.b, x.plate.h, x.plate.BCs, new))
                  for x in p.plates]
        @test out(merge(p, (plates = plates,))) != f
    end
    for field in (:a, :b, :h)
        x = p.plates[1].plate
        v = Dict(k => getfield(x, k) for k in (:a, :b, :h))
        v[field] *= 1.1
        q = RectangularPlate(v[:a], v[:b], v[:h], x.BCs, m)
        @test out(merge(p, (plates = [(name = "x", plate = q)],)))[1] != f[1]
    end
    @test length(solve(merge(p, (modes = 3,)))[1]) == 3

    @test occursin("simply supported", sprint(sheet, p, "test"))
    mktemp() do path, io
        write(io, "modes = 3\n[material]\nnme = \"x\"\n"); close(io)
        @test_throws "nme" read_inputs(path)
    end
    own = read_material(Dict("E" => "2.34 GPa", "nu" => 0.4, "density" => "1065 kg/m^3"))
    @test own.E ≈ 2.34e9 && own.rho == 1065
end

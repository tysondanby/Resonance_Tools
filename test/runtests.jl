# Run with: julia --project=. test/runtests.jl
using Test
using LMStructures: plate_bending_stiffness, plate_frequencies
include("../structs.jl")
include("../fundamentalfrequency.jl")

@testset "Resonance_Tools" begin
    E, nu, rho, h, a, b = 70e9, 0.33, 2700.0, 0.002, 0.4, 0.25
    plate = RectangularPlate(a, b, h, (2, 2, 2, 2), BasicMaterial("Al", E, nu, rho))
    D = E * h^3 / (12 * (1 - nu^2))
    # simply supported rectangular plate, exact (Leissa, NASA SP-160, chapter 4)
    exact = sort!(vec([pi / 2 * sqrt(D / (rho * h)) * ((m / a)^2 + (n / b)^2) for m in 1:12, n in 1:12]))
    got = firstffrectangularplate(10, plate)
    @test length(got) == 10
    @test sort(collect(got isa AbstractVector && first(got) isa Number ? got : getproperty.(got, :f))) ≈ exact[1:10]
end

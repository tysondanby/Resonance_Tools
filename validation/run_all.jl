# julia --project=. -e 'using Pkg; Pkg.add("Plots")' once, then: julia --project=. validation/run_all.jl
using Plots
using LMStructures: plate_bending_stiffness, plate_frequencies
include("../structs.jl")
include("../fundamentalfrequency.jl")
E, nu, rho, h, a, b = 70e9, 0.33, 2700.0, 0.002, 0.4, 0.25
D = E * h^3 / (12 * (1 - nu^2))
exact = sort!(vec([pi / 2 * sqrt(D / (rho * h)) * ((m / a)^2 + (n / b)^2) for m in 1:12, n in 1:12]))[1:10]
got = firstffrectangularplate(10, RectangularPlate(a, b, h, (2, 2, 2, 2), BasicMaterial("Al", E, nu, rho)))
model = sort(collect(first(got) isa Number ? got : getproperty.(got, :f)))
println("largest relative difference over 10 modes: ", maximum(abs.(model ./ exact .- 1)))
mkpath(joinpath(@__DIR__, "figures"))
p = scatter(1:10, exact; label = "Navier solution", xlabel = "mode", ylabel = "frequency [Hz]", ms = 8, marker = :square)
scatter!(p, 1:10, model; label = "this tool")
savefig(p, joinpath(@__DIR__, "figures", "ssss_plate.png"))

# Lowest natural frequencies [Hz] of a rectangular plate simply supported on all four edges.
# The plate's BCs field is not used: other edge conditions need a finite-element model (CLT-tools).
function firstffrectangularplate(quantity,plate::RectangularPlate)
    m = plate.material
    return plate_frequencies(quantity; a = plate.a, b = plate.b, D = plate_bending_stiffness(m.E, plate.h, m.nu),
                             mass_per_area = m.rho*plate.h)
end

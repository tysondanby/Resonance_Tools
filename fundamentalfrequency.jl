function ffrectangularplate(idx,plate::RectangularPlate)
    #TODO: Check BCs and use the appropriate form
    D = platestiffnessfactor(plate.material.E,plate.h,plate.material.nu)
    return ffsimplysupportedrectangularplate(idx,[plate.a,plate.b],D,plate.material.rho,plate.h)
end

function firstffrectangularplate(quantity,plate::RectangularPlate)
    ffs = zeros(quantity,quantity)
    for i = 1:1:quantity
        for j = 1:1:quantity
            ffs[i,j] = ffrectangularplate([i,j],plate::RectangularPlate)
        end
    end
    return sort(vec(ffs))[1:quantity]
end
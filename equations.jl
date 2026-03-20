function platestiffnessfactor(E,h,nu)
    return (E*h^3)/(12*(1-nu^2))
end

function ffsimplysupportedrectangularplate(idx,dims,D,rho,h)
    return (pi/2) * ( sum((idx ./ dims).^2) ) * sqrt(D/(rho*h))
end
using LMStructures: plate_bending_stiffness, plate_frequencies
include("structs.jl")
include("fundamentalfrequency.jl")

l = 0.5
w = 0.5
t = 0.0055

CF = BasicMaterial("Carbon Fibers",260E9,0.2,1800.0)
PEEK = BasicMaterial("PEEK",3.5E9,0.385,1265)

AeroliteC15 = BasicMaterial("AeroliteC15",6.45E9,CF.nu*0.15 + PEEK.nu*0.85,1020.0)
AeroliteC30 = BasicMaterial("AeroliteC30",12.9E9,CF.nu*0.30 + PEEK.nu*0.70,1190.0)
ABS = BasicMaterial("ABS",2.34E9,0.40,1065.0)

use = ABS#AeroliteC30

topplatesection = RectangularPlate(0.7,0.3,t,(2,2,2,2),use)
bottomplatesection = RectangularPlate(0.4,0.3,t,(2,2,2,2),use)

topffs = firstffrectangularplate(10,topplatesection)
bottomffs = firstffrectangularplate(10,bottomplatesection)
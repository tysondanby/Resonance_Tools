abstract type Material end
abstract type Manifold end
abstract type Membrane <: Manifold end
abstract type Plate <: Manifold end

struct BasicMaterial <: Material
    name
    E
    nu
    rho
end

struct RectangularMembrane <: Membrane
    a
    b
    T
    BCs #4 tuple
    material::BasicMaterial
end

struct RectangularPlate <: Plate
    a
    b
    h
    BCs
    material::BasicMaterial
end
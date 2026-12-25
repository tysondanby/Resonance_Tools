# Resonance_Tools

Natural frequencies of flat rectangular plates, **simply supported on all four
edges** (other supports need a finite-element model, such as CLT-tools).

    julia --project -e 'using Pkg; Pkg.instantiate()'
    julia --project run.jl [inputs.toml]
    julia --project test/runtests.jl

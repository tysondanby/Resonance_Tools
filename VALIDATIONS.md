# Validation report: Resonance_Tools

Tiers: 1 self-consistency, 2 empirical rules and formulas, 3 public test cases, 4 internal test cases (none yet).
Results below were run on 2026-12-25 on the `review-fixes` branch (LMStructures 0.3.0).

## Summary

| Model | Tier | Main evidence | Error against tolerance | Blocks the next tier |
|---|---|---|---|---|
| Natural frequencies of a simply supported rectangular plate (`firstffrectangularplate`) | 2 | exact Navier solution | 4e-16 relative, 10 modes | Measured frequencies of a simply supported plate (hard to support ideally; none obtained) |

Only the simply supported case is computed; the edge conditions stored with the plate are ignored.

## How to run

    julia --project=. test/runtests.jl          # tier 1, seconds
    julia --project=. validation/run_all.jl   # needs Plots on the load path

## Simply supported plate (tier 2)

**What is tested.** The ten lowest frequencies, including their ordering, against the exact series.

**Method.** Aluminium, 400 x 250 x 2 mm.

**Reference.** A. W. Leissa, *Vibration of Plates*, NASA SP-160, 1969, chapter 4, [NTRS 19700009156](https://ntrs.nasa.gov/citations/19700009156).

**Result.** All ten modes agree to round-off.

![Simply supported plate (tier 2)](validation/figures/ssss_plate.png)

**Tolerance.** Round-off: an exact solution of thin-plate theory.

**Not covered.** Thick-plate effects, other edge conditions, added mass of air. Membranes are declared but not computed.

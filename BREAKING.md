# Breaking Changes

This document describes breaking changes in CTLie.jl releases and how to migrate your code.

---

## Non-breaking note (Unreleased)

- **`ad_backend=` accepts an ADTypes backend** ([CTBase#676](https://github.com/control-toolbox/CTBase.jl/issues/676)): the type of the keyword of `ad`, `Poisson`, `∂ₜ` and of `dg_ad_backend!` is widened to `Union{AbstractADBackend, ADTypes.AbstractADType, NotProvidedType}`; an ADTypes backend is wrapped in a CPU `DifferentiationInterface`. `ADTypes` moves from a test dependency to a dependency (it was already a dependency of CTBase), and the compat on CTBase requires `0.30.17`. **No breaking change**: every call that worked gives the same result; no migration required.
- **Documentation and CI only**: the `Release` caller and the pins of ct-conventions and ct-agents. **No breaking change**; no migration required.

## [0.3.0] - 2026-10-10

### Guard errors are `IncorrectArgument`, not `NotImplemented`

- `ad` and `Lift` on a `HamiltonianVectorField`, and `ad` and `∂ₜ` on an in-place vector
  field, now throw `CTBase.Exceptions.IncorrectArgument` (with `got`/`expected`/`context`
  naming the operation called) instead of `CTBase.Exceptions.NotImplemented`.

**Migration:** replace `catch e; e isa Exceptions.NotImplemented` (or
`@test_throws Exceptions.NotImplemented`) by `Exceptions.IncorrectArgument` for these calls.

```julia
# Before
@test_throws Exceptions.NotImplemented Lift(hvf)

# After
@test_throws Exceptions.IncorrectArgument Lift(hvf)
```

---

## Non-breaking note (0.3.1)

- **`[compat]` specifiers narrowed.** `CUDA = "6"`, `ForwardDiff = "1"`, `JET = "0.9, 0.12"`:
  the dropped versions cannot be selected by any supported Julia version. **No breaking
  change**, no migration required.

---

## Non-breaking note (0.3.0)

- **`@Lie` expansion made hygienic (#40).** The macro now works from any module, whatever the
  caller imported. Code that already worked (with `CTLie` and `CTBase` in scope) behaves
  exactly as before; the generated calls are the same, only referenced differently. **No
  breaking change**, no migration required.

---

## [0.2.3] - 2026-10-04

### CTBase 0.30 is required

- CTLie 0.2.3 no longer supports CTBase 0.29. The `[compat]` entries in
  `Project.toml` and `docs/Project.toml` now require `CTBase = "0.30"`.

**Migration:** update CTBase to version 0.30 before upgrading CTLie to 0.2.3.

---

## Non-breaking note (0.2.2-beta)

- **GPU test-runner detection standardised (#31).** Test-suite and CI only — the
  environment-contract and GPU differential-geometry guards now share a single
  `Main.TestCapabilities.ON_GPU_RUNNER` predicate, and GPU CI runs on `occidata`
  only. No CTLie public API, type, or signature changed. **No breaking change**, no
  migration required.

---

## Non-breaking note (0.2.1-beta)

- **`[compat]` `CTBase` widened to `"0.29, 0.30"`.** CTBase 0.30 adds the Makie
  plotting backend (`Plotting.MakieBackend` + the `CTBaseMakie` extension); it is
  purely additive — no public API, type, or signature of CTBase changed, and CTLie
  touches none of the plotting engine. **No breaking change**, no migration required.

---

## [0.2.0] - 2026-07-30

### First stable release — cumulative breaking changes

This is the first non-beta release. The breaking changes below, introduced
during the beta cycle, are now finalized. **If you are upgrading from CTFlows
or from an early beta, read both sections.**

#### 1. `ad_backend` now takes `Differentiation.AbstractADBackend` (from 0.1.5-beta)

- `ad`, `Poisson`, `∂ₜ`, and `dg_ad_backend!` no longer accept a raw
  `ADTypes.AbstractADType` for the `ad_backend` keyword; they now require a
  `CTBase.Differentiation.AbstractADBackend` instance.
- `ADTypes` is removed from CTLie's hard dependencies (moved to test-only in
  `Project.toml`).

**Migration:**

```julia
# Before
using ADTypes
ad(X, Y; ad_backend=AutoForwardDiff())
dg_ad_backend!(AutoForwardDiff())

# After
using CTBase: Differentiation
using ADTypes: ADTypes

ad(X, Y; ad_backend=Differentiation.DifferentiationInterface(; ad_backend=ADTypes.AutoForwardDiff()))
dg_ad_backend!(Differentiation.DifferentiationInterface())   # CPU default: AutoForwardDiff

# GPU execution:
dg_ad_backend!(Differentiation.DifferentiationInterface{CTBase.Strategies.GPU}())
```

#### 2. Differential-geometry layer moved from CTFlows (from 0.1.0-beta)

- **Module path**: `CTFlows.DifferentialGeometry.ad` → `CTLie.ad` (and similarly
  for `Lift`, `Poisson`, `∂ₜ`, `@Lie`).

**Migration:**

```julia
# Before (CTFlows)
using CTFlows.DifferentialGeometry
ad(f, g)

# After (CTLie)
using CTLie
CTLie.ad(f, g)
```

---

## [0.1.5-beta] - 2026-07-23

### Breaking Changes: `ad_backend` now takes `Differentiation.AbstractADBackend`

#### What Changed

- `ad`, `Poisson`, `∂ₜ`, and `dg_ad_backend!` no longer accept a raw
  `ADTypes.AbstractADType` for the `ad_backend` keyword; they now require a
  `CTBase.Differentiation.AbstractADBackend` instance.
- `ADTypes` is removed from CTLie's hard dependencies (moved to test-only in
  `Project.toml`).
- This is a side effect of fixing a load-time bug: `Differentiation.build_ad_backend`
  (used internally to build the global default backend) was removed from CTBase in
  `0.28.3-beta`, breaking `using CTLie`.

#### Migration

```julia
# Before
using ADTypes
ad(X, Y; ad_backend=AutoForwardDiff())
dg_ad_backend!(AutoForwardDiff())

# After
using CTBase: Differentiation
using ADTypes: ADTypes

ad(X, Y; ad_backend=Differentiation.DifferentiationInterface(; ad_backend=ADTypes.AutoForwardDiff()))
dg_ad_backend!(Differentiation.DifferentiationInterface())   # CPU default: AutoForwardDiff

# GPU execution:
dg_ad_backend!(Differentiation.DifferentiationInterface{CTBase.Strategies.GPU}())
```

#### Rationale

CTLie should depend on CTBase's differentiation *abstraction*
(`Differentiation.AbstractADBackend`, parameterized over the CPU/GPU execution
device) rather than on one concrete implementation's underlying `ADTypes` type.
This lets users pick CPU or GPU execution explicitly, and means a future
non-`ADTypes`-based backend can be dropped in without any change to CTLie.

---

## [0.1.4-beta] - 2026-07-15

### No Breaking Changes

This release restores dropped type-parameter bounds in `where` clauses (42 sites)
and adds consistency bounds to `Poisson` and `Lift` entry points. Tightening a
`where`-clause bound cannot invalidate a previously-valid call, so there is no
behavior change.

### Migration

**No action required.** All existing code continues to work without changes.

---

## [0.1.3-beta] - 2026-07-13

### No Breaking Changes

This release bumps CTBase compat to `0.28` and reworks the test system.

#### Dependency Updates

- **CTBase compat widened to `0.28`**: CTLie is compatible with the CTBase 0.28
  strategy parameter contract (`parameter` / `default_parameter` replacing
  `get_parameter_type` / `_default_parameter`). CTLie does not implement
  strategies itself, so no source change is required.
- **No breaking changes**: existing code continues to work unchanged.

#### Test System

- **`test/Project.toml` removed**: test dependencies are now declared in the
  main `Project.toml` as `[extras]` and `[targets]`. This is an internal change
  that does not affect users of the package.

### Migration

**No action required.** All existing code continues to work without changes.

---

## [0.1.2-beta] - 2026-07-09

### No Breaking Changes

This release widens CTBase compat to `0.25, 0.26, 0.27`.

### Migration

**No action required.** All existing code continues to work without changes.

---

## [0.1.1-beta] - 2026-06-28

### No Breaking Changes

This release widens CTBase compat to `0.25, 0.26`.

### Migration

**No action required.** All existing code continues to work without changes.

---

## [0.1.0-beta] - 2026-06-26

### Breaking Changes: Differential-geometry layer moved from CTFlows to CTLie

The differential-geometry operators (`ad`, `Lift`, `Poisson`, `∂ₜ`, `@Lie`)
formerly in `CTFlows.DifferentialGeometry` are now in `CTLie`.

#### What Changed

- **Module path**: `CTFlows.DifferentialGeometry.ad` → `CTLie.ad` (and similarly
  for `Lift`, `Poisson`, `∂ₜ`, `@Lie`).
- **Internal sentinels**: re-rooted to `CTBase.Core.NotProvidedType` /
  `NotProvided` (requires CTBase ≥ 0.25).
- **`@Lie` macro**: generated calls now target `CTLie._lie_mac` /
  `_poisson_mac` / `__dg_ad_backend`.

#### Migration

```julia
# Before (CTFlows)
using CTFlows.DifferentialGeometry
ad(f, g)

# After (CTLie)
using CTLie
CTLie.ad(f, g)
```

```julia
# Before (CTFlows)
using CTFlows.DifferentialGeometry
@Lie ∂ₜ f

# After (CTLie)
using CTLie
@Lie ∂ₜ f
```

#### Rationale

The differential-geometry layer is a standalone mathematical tool that does not
depend on the flow integration machinery. Moving it to its own package (`CTLie`)
clarifies the dependency graph and allows downstream packages to use Lie
derivative calculus without pulling in CTFlows.

### Dependencies

- **CTBase** pinned to `"0.25"` (`Core.NotProvided` lives there).
- **ADTypes**, **DocStringExtensions**, **MacroTools** as hard dependencies.

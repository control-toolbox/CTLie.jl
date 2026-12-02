# Changelog

All notable changes to CTLie.jl will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

## [0.3.2] - 2026-12-01

### ✨ New Features

- **`ad_backend=` accepts an ADTypes backend** ([CTBase#676](https://github.com/control-toolbox/CTBase.jl/issues/676)):
  `ad`, `Poisson`, `∂ₜ`, `@Lie` and `dg_ad_backend!` take either a strategy
  (`AbstractADBackend`), as before, or an ADTypes backend such as
  `AutoForwardDiff(chunksize=1)`, wrapped in a CPU `DifferentiationInterface` by
  `CTBase.Differentiation.as_ad_backend`. This is the form a `Flow` of CTFlows takes, so one
  value now works everywhere. A GPU backend is still given as a strategy.

### 🧪 Testing

- `test_ad_backend_forms_dg.jl`: every operation, and `@Lie`, give the same result with both
  forms; `dg_ad_backend!` with an ADTypes backend; any other value is still rejected.

- Release workflows: `ReleaseGate.yml` (the gate of a release PR, `REL1`–`REL7`) and
  `ReleaseTag.yml` (tag and GitHub release of a merged release PR) call CTActions;
  `Breakage.yml` moves to `breakage-suite.yml` (one report, the `REL1` check of a release
  PR) and also runs on push to `main`; `Documentation.yml` accepts `workflow_dispatch`.

### 📚 Documentation

- Documentation previews now deploy only when requested with the
  `documentation push preview` label ([#81](https://github.com/control-toolbox/CTLie.jl/issues/81)).
- ct-conventions pinned at `v0.7.0` in `AGENTS.md`: the release rules `REL1`–`REL7` in the
  index, and a *Recurring tasks* section pointing to the release recipe of ct-agents.
- ct-agents pinned at `v0.2.0` and ct-conventions at `v0.7.1` in `AGENTS.md`: the recipes (the
  release) are read from a git-ignored clone in `.ct-agents/` at that tag, not from `main`
  of ct-agents, and the proposal of a release states the versions applied. The clone of the
  conventions is now `.ct-conventions/` (it was `.conventions/`), like `.ct-agents/`.
- ct-agents pinned at `v0.3.0` in `AGENTS.md`: at the close of a release the agent runs
  `release.jl audit`, which checks the trail the release left.
- ct-conventions pinned at `v0.13.0` and ct-agents at `v0.5.0` in `AGENTS.md`; the `Release` workflow of CTActions is called from `.github/workflows/Release.yml`.
- ct-conventions pinned at `v0.14.0` in `AGENTS.md`; the header of `docs/make.jl` gives the docs build command `julia --project=docs docs/make.jl`, the command of CI, instead of `--project=.`, which let the root environment shadow `docs/` (`SITE18`, [ct-conventions#63](https://github.com/control-toolbox/ct-conventions/issues/63)).
- ct-conventions pinned at `v0.15.0` in `AGENTS.md`.

### ✅ Compatibility

- **No breaking changes**: documentation and CI only. See [BREAKING.md](BREAKING.md).

## [0.3.1] - 2026-10-16

### 📚 Documentation

- **Error examples are evaluated.** The error snippets of `lie_macro.md` and
  `limitations.md` are `@repl` blocks, so the exceptions are rendered by the build rather
  than written by hand; the missing-extension error uses
  `CTBase.DevTools.repl_without_extensions`. Reviewed for the ANSI limitation fixed in
  DocumenterVitepress v0.3.5 (no `try/catch` or `showerror` workaround was present);
  `DocumenterVitepress` and `CTBase` compat raised to `0.3.5` and `0.30.10`.
- **Corrected wrong statements.** Trait mismatches in `ad`, `Poisson` and `@Lie` raise
  `PreconditionError` (the docs said `IncorrectArgument`); the default AD backend needs
  both `DifferentiationInterface` and `ForwardDiff` loaded (the docs mentioned only the
  former, which raises `ExtensionError` on first use).
- **Docstrings refreshed.** Wrong example values fixed (`Lift`, `Poisson`), constructors
  qualified (`Data.VectorField`, …), `show` outputs updated, `@Lie` dispatch described
  accurately; `src/guards.jl` added to the API reference.
- **Guide pages cleaned up.** Landing page with a Quick start, an admonition on the
  exported API and the trait/signature table; unused imports removed, error snippets
  checked, 1-D examples use scalars, code wrapped to ~75 characters.
- **Site.** Shared VitePress theme added; deployment skipped when no base is built.
- ct-conventions pinned at v0.4.0 in `AGENTS.md` (read from a git-ignored clone in
  `.conventions/`), `AGENTS.md` cites rules by identifier, `CLAUDE.md` redirects to it, and
  the references to the former Handbook are updated. `CONTRIBUTING.md` documents it, and
  the spell check excludes `.conventions/`.

### 📦 Dependencies

- **Unselectable `[compat]` specifiers dropped.** `CUDA = "6"`, `ForwardDiff = "1"` and
  `JET = "0.9, 0.12"`: the removed versions are not selected by any supported Julia version.
  `DocumenterVitepress` and `CTBase` compat raised in `docs/Project.toml`.

### ✅ Compatibility

- **No breaking changes**: documentation and compat housekeeping only, no CTLie API
  affected. See [BREAKING.md](BREAKING.md).

---

## [0.3.0] - 2026-10-10

### 💥 Breaking Changes

#### Rejected operands raise `IncorrectArgument` instead of `NotImplemented` (#41)

- **`ad` and `Lift` on a `HamiltonianVectorField`, and `ad` and `∂ₜ` on an in-place vector
  field, now throw `CTBase.Exceptions.IncorrectArgument`** instead of
  `CTBase.Exceptions.NotImplemented`.
- **Why**: the operand is a valid object that the operation does not accept, not a missing
  interface method. `IncorrectArgument` carries `got` / `expected` and names the operation.

**Migration**:

```julia
# Before
@test_throws Exceptions.NotImplemented Lift(hvf)

# After
@test_throws Exceptions.IncorrectArgument Lift(hvf)
```

See [BREAKING.md](BREAKING.md).

### 🐛 Bug Fixes

- **Guard errors name the operation actually called (#41).** `Lift` on a
  `HamiltonianVectorField` and `∂ₜ` on an in-place field used to report errors about `ad`.
  The guards now live in `src/guards.jl` and take the calling operation.
- **`@Lie` is hygienic (#40).** The expansion no longer names `CTLie`, `CTBase`, `Val` or
  `throw` in the caller's module: it uses module-qualified references. `@Lie` works from
  any module — `using CTLie: @Lie` (or `using OptimalControl: @Lie`) is enough — and is not
  fooled by a caller that defines its own `CTLie` or `CTBase` binding.

### 🧪 Testing

- New hygiene tests for the `@Lie` expansion, and exception-field checks for the guard
  errors of `ad`, `Lift` and `∂ₜ`.

### ✅ Compatibility

- **Breaking change** for code that catches `NotImplemented` from `ad`, `Lift` or `∂ₜ`
  (see above). No other API change. See [BREAKING.md](BREAKING.md).

---

## [0.2.3] - 2026-10-04

### 📦 Dependencies

- **`CTBase` compatibility is now restricted to `"0.30"`.** CTLie 0.2.3 no longer supports CTBase 0.29.

### ✅ Compatibility

- **This release requires CTBase 0.30.** See [BREAKING.md](BREAKING.md) for migration guidance.

---

## [0.2.2-beta] - 2026-08-29

### 🧪 Tests

- **GPU test-runner detection recognises both `kkt` and `occidata`** (#31). The
  environment-contract "GPU driver required" assertion and the GPU differential-geometry
  gate keyed on an exact `RUNNER_NAME` match, which never fires on the real self-hosted
  runners (registered with the GitHub Actions agent as `kkt-runner` / `occidata-runner`,
  not the bare `kkt` / `occidata` `runs_on` label). They now use the single
  `Main.TestCapabilities.ON_GPU_RUNNER` predicate (substring match), so a broken/absent
  CUDA device fails loudly on either self-hosted GPU runner instead of being silently
  skipped. CPU/developer runners keep the visible `Test.@test_skip`. The per-file
  `_cuda_on()` / `on_gpu_runner()` helpers are removed in favour of
  `Main.TestCapabilities.*`, and the anti-pattern audit now also fails on a bare
  `if is_cuda_on()` / `if _cuda_on()` / `if CUDA.functional()` guard. Mirrors
  control-toolbox/CTFlows.jl#412.

### 🔧 CI

- **GPU CI job runs on `occidata` only** — the `test-gpu-kkt` job was removed from
  `CI.yml`; workflow comments translated to English.

### ✅ Compatibility

- **No breaking changes**: test/CI only, no CTLie API affected. See
  [BREAKING.md](BREAKING.md).

---

## [0.2.1-beta] - 2026-08-28

### 📦 Dependencies

- **`[compat]` `CTBase` widened to `"0.29, 0.30"`** (`Project.toml` and
  `docs/Project.toml`). CTBase 0.30 brings the `Plotting.MakieBackend` and the
  `CTBaseMakie` extension; both 0.30.0-beta and 0.30.1-beta are documented as
  fully additive (`## Non-breaking note` in CTBase `BREAKING.md`). CTLie uses none
  of the plotting engine, so no source change was needed.

### ✅ Compatibility

- **No breaking changes**: compat-only update, no CTLie API affected. See
  [BREAKING.md](BREAKING.md).

---

## [0.2.0] - 2026-07-30

### 🎉 First stable release

This is the first non-beta release of CTLie.jl. It consolidates all beta
releases (0.1.0-beta through 0.1.5-beta) into a stable package. No new code
changes since 0.1.5-beta — only a CI fix for label-gated workflow re-triggering.

### 🐛 Fixed (since 0.1.5-beta)

- **CI: label-gated workflows** no longer re-trigger on every subsequent label
  addition to a PR or issue.

### 🔧 Changed (carried from 0.1.5-beta)

- **Breaking: `ad_backend` keyword now takes `Differentiation.AbstractADBackend`,
  not `ADTypes.AbstractADType`.** See `BREAKING.md` for migration.

---

## [0.1.5-beta] - 2026-07-23

### 🐛 Fixed

- **Restored package loading.** `CTBase.Differentiation.build_ad_backend` was removed
  in CTBase `0.28.3-beta` (it was a trivial wrapper around
  `Differentiation.DifferentiationInterface(; kwargs...)`). CTLie's `DG_AD_BACKEND`
  global was still built by calling it at module load time, so `using CTLie` failed.
  Replaced with `Differentiation.DifferentiationInterface()`.

### 🔧 Changed

- **Breaking: `ad_backend` keyword now takes `Differentiation.AbstractADBackend`,
  not `ADTypes.AbstractADType`.** `ad`, `Poisson`, `∂ₜ`, and `dg_ad_backend!` now
  accept a fully-constructed backend — built via
  `CTBase.Differentiation.DifferentiationInterface(...)` (CPU) or
  `DifferentiationInterface{CTBase.Strategies.GPU}(...)` (GPU) — instead of a raw
  `ADTypes` object. This depends on CTBase's differentiation *abstraction* rather
  than one concrete implementation's underlying type, and lets users pick CPU or GPU
  execution explicitly. `ADTypes` is no longer a hard dependency of CTLie (moved to
  test-only in `Project.toml`). See `BREAKING.md` for migration.

---

## [0.1.4-beta] - 2026-07-15

### 🐛 Fixed

- **Restored dropped type-parameter bounds in `where` clauses (42 sites).**
  Several call-operator, `Base.show`, and dispatch methods named a type
  parameter bare in their `where` clause, silently widening its declared bound
  to `Any`. Two families were affected:
  - The AD-backend parameter `B<:Differentiation.AbstractADBackend` carried by
    `Ad`, `PoissonBracket`, `TimeDeriv_F`, `TimeDeriv_HVF`, `TimeDeriv_VF` and
    `TimeDeriv_Ham` (33 methods).
  - The CTBase trait bounds `TD<:Traits.TimeDependence`,
    `VD<:Traits.VariableDependence` and `MD<:Traits.AbstractMutabilityTrait` on
    methods dispatching over `Data.AbstractVectorField`,
    `Data.AbstractHamiltonianVectorField` and `Data.AbstractHamiltonian`
    (9 methods, in `ad`, `Poisson`, `Lift` and `∂ₜ`).

  A dropped bound is a latent dispatch hazard: `<:` is a purely structural
  comparison, so the affected signatures stopped being formal subtypes of the
  types they specialize. No live ambiguity existed today
  (`Aqua.test_ambiguities` already passed), but a future overlapping method
  could have mis-ranked or thrown a `MethodError: ... is ambiguous`. Tightening
  a `where`-clause bound cannot invalidate a previously-valid call, so there is
  no behavior change. See the CTLie audit report
  (`.reports/2026-07-12_alias-where-bounds-audit.md`) and the Handbook rule
  *"Aliases and `where`: never let a bound default to `Any`"*.

### 🔧 Changed

- **Consistency:** the typed `::Type{TD}, ::Type{VD}` entry points of `Poisson`
  and `Lift` now carry `TD<:Traits.TimeDependence, VD<:Traits.VariableDependence`,
  matching the already-bounded `ad` entry point.

---

## [0.1.3-beta] - 2026-07-13

### 🔧 Changed

- **CTBase compat bumped to `0.28`** in `Project.toml` and `docs/Project.toml`.
  CTLie is compatible with the CTBase 0.28 strategy parameter contract
  (`parameter` / `default_parameter`); no source change required.

### 🧪 Testing

- **Test system reworked**: `test/Project.toml` removed. Test dependencies
  (Aqua, DifferentiationInterface, ForwardDiff, Test) are now declared in the
  main `Project.toml` as `[extras]` and `[targets]`, following the pattern used
  across the control-toolbox ecosystem (CTBase, CTModels, CTSolvers). This
  simplifies the test environment setup and avoids a separate test project file.

### 📚 Documentation

- **`docs/Project.toml`**: CTLie removed from `[deps]` (it is resolved via the
  package itself); CTBase compat bumped to `0.28`.

---

## [0.1.2-beta] - 2026-07-09

### 🔧 Changed

- **CTBase compat widened to `0.25, 0.26, 0.27`** in `Project.toml`.
  No source change; CTLie is compatible with CTBase 0.27 (Plotting engine,
  strategy parameter contract preparations).

---

## [0.1.1-beta] - 2026-06-28

### 🔧 Changed

- **CTBase compat widened to `0.25, 0.26`** in `Project.toml`.
  CTBase 0.26 adds the `ControlDependence` trait family (purely additive);
  CTLie has no source change and is compatible with both 0.25 and 0.26.

---

## [0.1.0-beta] - 2026-06-26

### ✨ New Features

#### **Differential-geometry layer**

- **Ported from CTFlows into CTLie**: the differential-geometry operators
  (`ad`, `Lift`, `Poisson`, `∂ₜ`, `@Lie`) formerly in `CTFlows.DifferentialGeometry`
  are now in the top-level `CTLie` module (no submodule).
  - **`ad`**: adjoint operator for vector fields and Hamiltonians.
  - **`Lift`**: lift of a function to a vector field / Hamiltonian vector field.
  - **`Poisson`**: Poisson bracket for Hamiltonians.
  - **`∂ₜ`**: partial time derivative.
  - **`@Lie`**: macro for Lie derivative computation.
  - Internal sentinel re-rooted to `CTBase.Core.NotProvidedType` / `NotProvided`.
  - `@Lie` macro's generated calls re-rooted to `CTLie._lie_mac` / `_poisson_mac`
    / `__dg_ad_backend`.
  - All docstrings re-rooted to `CTLie` (CTBase symbols via `@extref`).

### 📚 Documentation

- **Migrated to DocumenterVitepress**: guide pages ported from CTFlows,
  re-rooted to CTLie. Seven guide pages covering the differential-geometry
  operators. Build with DocumenterVitepress mirroring CTBase's docs setup
  (`.vitepress` scaffolding, components, `api_reference.jl`, `InterLinks` to
  CTBase).

### 🧪 Testing

- **Test suite migrated**: six differential-geometry unit-test files under
  `test/suite/differential_geometry/`, Aqua check under `test/suite/meta/`.
  Driven by `CTBase.run_tests` (TestRunner extension). 374 tests pass.

### 📦 Dependencies

- **CTBase** pinned to `"0.25"` (`Core.NotProvided` lives there).
- **ADTypes**, **DocStringExtensions**, **MacroTools** as hard dependencies.
- **DifferentiationInterface**, **ForwardDiff** as test-only dependencies
  (to activate the `CTBaseDifferentiationInterface` extension).

---

## [0.0.1] - 2026-06-25

### 📦 Initial setup

- Repository created and configured with CI workflows, auto-assign,
  JuliaFormatter, typos check, and ct-registry integration.

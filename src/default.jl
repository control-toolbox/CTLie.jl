# Default AD backend sentinel — uses global DG_AD_BACKEND when not overridden
"""
$(TYPEDSIGNATURES)

Return the sentinel value indicating no AD backend was explicitly provided.

This function is used as the default value for the `ad_backend` keyword argument
in CTLie operations. When returned, the global backend
`DG_AD_BACKEND` is used instead.

# Returns
- `CTBase.Core.NotProvided` (singleton `CTBase.Core.NotProvidedType`): sentinel indicating backend should use global default.

# Notes
- This is an internal function used by [`CTLie._resolve_backend`](@extref).
- Users should use [`CTLie.dg_ad_backend`](@extref) to get the current backend.

See also: [`CTLie.DG_AD_BACKEND`](@extref), [`CTLie._resolve_backend`](@extref).
"""
__dg_ad_backend()::CTBase.Core.NotProvidedType = CTBase.Core.NotProvided

# Global default backend ref — built once at module load
"""
$(TYPEDEF)

Global reference to the automatic differentiation backend used by CTLie operations.

This `Ref` holds the current AD backend that is used by [`CTLie.ad`](@extref),
[`CTLie.Poisson`](@extref), and [`CTLie.∂ₜ`](@extref) when no explicit
`ad_backend` keyword argument is provided.

# Type
- `Ref{Differentiation.AbstractADBackend}`: Mutable reference to an AD backend.

# Notes
- Initialized at module load time with a CPU [`CTBase.Differentiation.DifferentiationInterface`](@extref CTBase) (`AutoForwardDiff` under the hood).
- Modified via [`CTLie.dg_ad_backend!`](@extref).
- Accessed via [`CTLie.dg_ad_backend`](@extref).

See also: [`CTLie.dg_ad_backend`](@extref), [`CTLie.dg_ad_backend!`](@extref), [`CTLie.__dg_ad_backend`](@extref).
"""
const DG_AD_BACKEND = Ref{Differentiation.AbstractADBackend}(
    Differentiation.DifferentiationInterface(),   # CPU default: AutoForwardDiff
)

"""
$(TYPEDSIGNATURES)

Return the current global automatic differentiation backend used by CTLie operations.

The backend is used by [`CTLie.ad`](@extref), [`CTLie.Poisson`](@extref), and [`CTLie.∂ₜ`](@extref) when no explicit
`ad_backend` keyword argument is provided.

# Returns
- `Differentiation.AbstractADBackend`: The current AD backend.

# Example
```julia
using CTLie

backend = dg_ad_backend()
```

See also: [`CTLie.dg_ad_backend!`](@extref), [`CTLie.ad`](@extref), [`CTLie.Poisson`](@extref), [`CTLie.∂ₜ`](@extref)
"""
dg_ad_backend() = DG_AD_BACKEND[]

"""
$(TYPEDSIGNATURES)

Set the global automatic differentiation backend used by CTLie operations.

The new backend will be used by [`CTLie.ad`](@extref), [`CTLie.Poisson`](@extref), and
[`CTLie.∂ₜ`](@extref) when no explicit `ad_backend` keyword argument is provided.

# Arguments
- `ad_backend`: The AD backend to use, e.g. a CPU or GPU
  [`CTBase.Differentiation.DifferentiationInterface`](@extref CTBase), or an ADTypes backend
  such as `AutoForwardDiff(chunksize=1)`, wrapped in a CPU `DifferentiationInterface` by
  [`CTBase.Differentiation.as_ad_backend`](@extref CTBase).

# Returns
- `nothing`

# Example
```julia
using CTLie
using CTBase: Differentiation

dg_ad_backend!(Differentiation.DifferentiationInterface())
```

See also: [`CTLie.dg_ad_backend`](@extref), [`CTLie.ad`](@extref), [`CTLie.Poisson`](@extref), [`CTLie.∂ₜ`](@extref)
"""
function dg_ad_backend!(
    ad_backend::Union{Differentiation.AbstractADBackend,ADTypes.AbstractADType}
)
    DG_AD_BACKEND[] = Differentiation.as_ad_backend(ad_backend)
    return nothing
end

# Resolution: NotProvided → global ref; AbstractADBackend → itself; ADTypes → wrapped
"""
Resolve the AD backend from a keyword argument.

If `NotProvided`, returns the global backend. If an `AbstractADBackend`, returns it
unchanged. If an ADTypes backend, wraps it in a CPU `DifferentiationInterface` (see
[`CTBase.Differentiation.as_ad_backend`](@extref CTBase)).

# Arguments
- `::CTBase.Core.NotProvidedType`: Sentinel value indicating no backend specified.
- `ad_backend::Differentiation.AbstractADBackend`: Backend to use as-is.
- `ad_backend::ADTypes.AbstractADType`: ADTypes backend to wrap.

# Returns
- `Differentiation.AbstractADBackend`: The resolved backend.
"""
_resolve_backend(::CTBase.Core.NotProvidedType) = DG_AD_BACKEND[]
_resolve_backend(ad_backend::Differentiation.AbstractADBackend) = ad_backend
function _resolve_backend(ad_backend::ADTypes.AbstractADType)
    return Differentiation.as_ad_backend(ad_backend)
end

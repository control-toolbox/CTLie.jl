"""
The keyword `ad_backend=` accepts both forms: a strategy (`AbstractADBackend`) or an ADTypes
backend, wrapped by `CTBase.Differentiation.as_ad_backend` (control-toolbox/CTBase.jl#676).
Every operation gives the same result with both forms.
"""

module TestADBackendFormsDG

using Test: Test
using ForwardDiff: ForwardDiff  # DI ForwardDiff extension (AutoForwardDiff backend)
using DifferentiationInterface: DifferentiationInterface
using ADTypes: ADTypes
using CTBase: Data
using CTBase: Differentiation
using CTBase: Strategies
using CTLie: CTLie

const VERBOSE = isdefined(Main, :TestData) ? Main.TestData.VERBOSE : true
const SHOWTIMING = isdefined(Main, :TestData) ? Main.TestData.SHOWTIMING : true

# ==============================================================================
# Problem data (module top-level, TST3)
# ==============================================================================

const ADT = ADTypes.AutoForwardDiff(; chunksize=1)
const STRATEGY = Differentiation.DifferentiationInterface(; ad_backend=ADT)

X(x) = [x[2], -x[1]]
Y(x) = [x[1]^2, x[2]^2]
f(x) = x[1]^2 + x[2]^2 + x[1]
H(x, p) = p[1] * x[2] + p[2] * x[1]
G(x, p) = x[1]^2 + p[2]^2
g(t, x) = t^2 + x[1] * x[2]

const x0 = [1.0, 2.0]
const p0 = [3.0, 4.0]

function test_ad_backend_forms_dg()
    Test.@testset "ad_backend= : strategy or ADTypes" verbose = VERBOSE showtiming =
        SHOWTIMING begin

        # ======================================================================
        # Unit: resolution
        # ======================================================================

        Test.@testset "Unit: _resolve_backend" begin
            Test.@test CTLie._resolve_backend(STRATEGY) === STRATEGY
            b = CTLie._resolve_backend(ADT)
            Test.@test b isa Differentiation.DifferentiationInterface{Strategies.CPU}
            Test.@test Differentiation.ad_backend(b) === ADT
        end

        # ======================================================================
        # Integration: every operation, both forms, same result
        # ======================================================================

        Test.@testset "ad: Lie derivative and bracket (functions)" begin
            Test.@test CTLie.ad(X, f; ad_backend=ADT)(x0) ≈
                CTLie.ad(X, f; ad_backend=STRATEGY)(x0)
            Test.@test CTLie.ad(X, Y; ad_backend=ADT)(x0) ≈
                CTLie.ad(X, Y; ad_backend=STRATEGY)(x0)
            Test.@test CTLie.ad(X, Y; ad_backend=ADT)(x0) ≈ [0.0, -3.0]
        end

        Test.@testset "ad: typed vector fields" begin
            XV, YV = Data.VectorField(X), Data.VectorField(Y)
            Test.@test CTLie.ad(XV, YV; ad_backend=ADT)(x0) ≈
                CTLie.ad(XV, YV; ad_backend=STRATEGY)(x0)
        end

        Test.@testset "Poisson: functions and typed Hamiltonians" begin
            Test.@test CTLie.Poisson(H, G; ad_backend=ADT)(x0, p0) ≈ -20.0
            Test.@test CTLie.Poisson(H, G; ad_backend=ADT)(x0, p0) ≈
                CTLie.Poisson(H, G; ad_backend=STRATEGY)(x0, p0)
            HT, GT = Data.Hamiltonian(H), Data.Hamiltonian(G)
            Test.@test CTLie.Poisson(HT, GT; ad_backend=ADT)(x0, p0) ≈
                CTLie.Poisson(HT, GT; ad_backend=STRATEGY)(x0, p0)
        end

        Test.@testset "∂ₜ: function" begin
            Test.@test CTLie.∂ₜ(g; ad_backend=ADT)(3.0, x0) ≈ 6.0
            Test.@test CTLie.∂ₜ(g; ad_backend=ADT)(3.0, x0) ≈
                CTLie.∂ₜ(g; ad_backend=STRATEGY)(3.0, x0)
        end

        Test.@testset "@Lie: both brackets" begin
            Test.@test (CTLie.@Lie [X, Y] ad_backend = ADT)(x0) ≈ [0.0, -3.0]
            Test.@test (CTLie.@Lie {H, G} ad_backend = ADT)(x0, p0) ≈ -20.0
            Test.@test (CTLie.@Lie {H, G} ad_backend = ADT)(x0, p0) ≈
                (CTLie.@Lie {H, G} ad_backend = STRATEGY)(x0, p0)
        end

        Test.@testset "dg_ad_backend!: an ADTypes backend becomes the global strategy" begin
            original = CTLie.dg_ad_backend()
            try
                CTLie.dg_ad_backend!(ADT)
                b = CTLie.dg_ad_backend()
                Test.@test b isa Differentiation.AbstractADBackend
                Test.@test Differentiation.ad_backend(b) === ADT
                Test.@test CTLie.ad(X, f)(x0) ≈ CTLie.ad(X, f; ad_backend=STRATEGY)(x0)
            finally
                CTLie.dg_ad_backend!(original)
            end
            Test.@test CTLie.dg_ad_backend() === original
        end

        # ======================================================================
        # Errors: anything else is still rejected by the keyword type
        # ======================================================================

        Test.@testset "Error: a value that is neither form" begin
            Test.@test_throws TypeError CTLie.ad(X, f; ad_backend=:forwarddiff)
            Test.@test_throws TypeError CTLie.Poisson(H, G; ad_backend="ForwardDiff")
            Test.@test_throws MethodError CTLie.dg_ad_backend!(:forwarddiff)
        end
    end
end

end # module

test_ad_backend_forms_dg() = TestADBackendFormsDG.test_ad_backend_forms_dg()

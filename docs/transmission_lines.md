# Transmission Lines

## Introduction

Transmission lines connect the transmitter or receiver to the antenna. Understanding their behavior is critical for efficient power transfer and maintaining signal integrity.

## Basic Transmission Line Theory

### Characteristic Impedance

The characteristic impedance Z₀ is a fundamental property determined by the line geometry and materials.

For a coaxial cable:
Z₀ = (60/√ε_r) × ln(D/d)

Where:
- ε_r is the relative permittivity of the dielectric
- D is the inner diameter of the outer conductor
- d is the outer diameter of the inner conductor

Common values:
- 50 Ω (typical for RF systems)
- 75 Ω (common in video and cable TV)

### Propagation Constant

The propagation constant γ describes how signals change as they travel:

γ = α + jβ

Where:
- α is the attenuation constant (Nepers/m)
- β is the phase constant (radians/m)

### Velocity Factor

The velocity factor (VF) indicates how fast signals travel in the line compared to free space:

VF = v/c = 1/√ε_r

Typical values:
- Polyethylene dielectric: VF ≈ 0.66
- PTFE (Teflon): VF ≈ 0.70
- Foam dielectric: VF ≈ 0.80

## Losses in Transmission Lines

### Conductor Loss

Resistance in the conductors causes signal attenuation. This loss increases with:
- Frequency (due to skin effect)
- Line length
- Conductor resistivity

Skin depth:
δ = √(2ρ/ωμ)

Where:
- ρ is resistivity
- ω is angular frequency
- μ is permeability

### Dielectric Loss

Energy dissipated in the insulating material:

α_d = (π/λ) × tan(δ) × √ε_r

Where tan(δ) is the loss tangent of the dielectric material.

### Total Attenuation

Total line loss (in dB) over length L:

Loss (dB) = (α_c + α_d) × L × 8.686

Where α_c and α_d are in Nepers/m.

## VSWR and Reflection

### Voltage Standing Wave Ratio

VSWR quantifies the impedance mismatch:

VSWR = (1 + |Γ|) / (1 - |Γ|)

Where Γ is the reflection coefficient.

### Reflection Coefficient

Γ = (Z_L - Z₀) / (Z_L + Z₀)

Where:
- Z_L is the load impedance
- Z₀ is the characteristic impedance

Perfect match: Γ = 0, VSWR = 1:1
Open circuit: Γ = 1, VSWR = ∞
Short circuit: Γ = -1, VSWR = ∞

### Return Loss

Return loss (dB) = -20 log₁₀(|Γ|)

Common specifications:
- 10 dB return loss → VSWR = 1.92:1
- 15 dB return loss → VSWR = 1.43:1
- 20 dB return loss → VSWR = 1.22:1

## Impedance Transformation

### Quarter-Wave Transformer

A quarter-wavelength section can match two different impedances:

Z_transformer = √(Z₁ × Z₂)

At the design frequency, this provides perfect matching.

### Stub Matching

Short or open circuit stubs placed at specific locations can cancel reactive components and achieve matching.

## Practical Transmission Line Types

### Coaxial Cable

**Advantages:**
- Shielded from external interference
- Well-defined impedance
- Flexible installation

**Disadvantages:**
- Higher loss than some alternatives
- Limited power handling
- Cost

**Common types:**
- RG-58: 50 Ω, small diameter
- RG-213: 50 Ω, low loss
- LMR-400: 50 Ω, very low loss

### Microstrip Line

A conductor trace on a dielectric substrate above a ground plane.

**Advantages:**
- Integrates with PCB
- Compact
- Low cost

**Disadvantages:**
- Radiation loss
- Dispersion
- Environmental sensitivity

### Waveguide

Hollow metal pipes that guide electromagnetic waves.

**Advantages:**
- Very low loss at high frequencies
- High power handling
- No inner conductor loss

**Disadvantages:**
- Bulky
- Expensive
- Single mode operation per band

## Practical Design Considerations

### Power Handling

Maximum power depends on:
- Voltage breakdown of dielectric
- Current capacity of conductors
- Thermal dissipation

### Frequency Range

Each transmission line type has optimal frequency ranges:
- Coax: DC to 50+ GHz (depending on type)
- Microstrip: DC to millimeter wave
- Waveguide: Single band operation

### Environmental Protection

Consider:
- Weatherproofing for outdoor installations
- UV resistance
- Temperature range
- Moisture ingress

### Installation

Best practices:
- Avoid sharp bends (minimum bend radius)
- Proper connector installation
- Support at regular intervals
- Separation from noise sources

## Time Domain Effects

### Signal Delay

Propagation delay through length L:

t_d = L / (c × VF)

This matters for:
- Timing synchronization
- Phase relationships
- Pulse distortion

### Reflections

Impedance discontinuities cause reflections that appear as echoes in time domain:

Round-trip time = 2L / (c × VF)

## Measurement Techniques

### Time Domain Reflectometry (TDR)

Sends a pulse and observes reflections to locate:
- Impedance discontinuities
- Faults
- Connection quality

### Vector Network Analyzer (VNA)

Measures:
- S-parameters
- Impedance vs frequency
- Loss characteristics
- Group delay

## Summary

Proper transmission line selection and design ensures:
- Minimum signal loss
- Good impedance matching
- Reliable power transfer
- System stability

Understanding these principles enables optimization of the complete antenna system from transmitter to radiating element.

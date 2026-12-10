# Physics and Mathematics Bug Report for `Buildings.HeatTransfer`

This report documents 38 physics, mathematics, dimensional, and control issues identified and corrected across 37 Modelica files in `Buildings.HeatTransfer`. Independent verification was performed using separate LLM models (`pro` and `flash`) alongside OpenModelica `checkModel` validation.

## 1. `Buildings.HeatTransfer.Conduction.BaseClasses.Examples.Temperature_u`

- **File**: [Temperature_u.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Conduction/BaseClasses/Examples/Temperature_u.mo)
- **Summary**: Sum of absolute Kelvin temperatures used for characteristic temperature difference dTCha
- **Issue**: The characteristic temperature difference dTCha was computed as the sum of two absolute Kelvin temperatures materialMonotone.TSol + materialMonotone.TLiq, which equals 617.2 K. Adding two thermodynamic temperatures does not yield a valid temperature difference and artificially reduces the normalized spline error.
- **Fix**: Changed dTCha to materialMonotone.TLiq - materialMonotone.TSol so that the relative error is normalized by the phase-change temperature interval.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 2. `Buildings.HeatTransfer.Conduction.MultiLayer`

- **File**: [MultiLayer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Conduction/MultiLayer.mo)
- **Summary**: Area scaling error in MultiLayer initial interface temperatures T_a_start and T_b_start
- **Issue**: The start temperatures T_a_start and T_b_start passed to each SingleLayer element multiplied 1/R in W/K by sum(layers.material[k].R) in m2.K/W. This scaled the initial temperature difference across the construction by the surface area A and neglected the fallback material.x/material.k when material.R is zero.
- **Fix**: Introduced the protected per-layer thermal resistance array RLay in K/W and used RLay in the summation expressions for lay.T_a_start and lay.T_b_start.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 3. `Buildings.HeatTransfer.Conduction.SingleLayer`

- **File**: [SingleLayer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Conduction/SingleLayer.mo)
- **Summary**: Off-by-one summation bound in SingleLayer initial node temperatures when stateAtSurface_a is true
- **Issue**: When stateAtSurface_a was true, both T.start and the fixed-temperature initial equation summed RNod[k] over 1:i-1 instead of 1:i for i in 2:nSta. Because RNod[1] is already zero when stateAtSurface_a is true, the upper bound i-1 shifted T[2..nSta] by one resistor toward T_a_start and failed to set T[nSta] equal to T_b_start when stateAtSurface_b was true.
- **Fix**: Unified T.start and the initial equation loop to sum RNod[k] for k in 1:i across all i in 1:nSta.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 4. `Buildings.HeatTransfer.Conduction.SingleLayerCylinder`

- **File**: [SingleLayerCylinder.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Conduction/SingleLayerCylinder.mo)
- **Summary**: Division by zero at griFac = 1 and incorrect steady-state conduction equation in SingleLayerCylinder
- **Issue**: The radial grid formula for r[i] divided 1 - griFac by 1 - griFac^nSta, causing a 0/0 division by zero at the allowed parameter bound griFac = 1. In addition, the steady-state radial heat conduction formula in the documentation omitted the cylinder height h and wrote ln(r_a / r_b) instead of ln(r_b / r_a), which inverted the sign of the heat flow rate.
- **Fix**: Guarded the radial grid calculation when abs(griFac - 1) <= Modelica.Constants.eps using the uniform spacing limit (r_b - r_a)/nSta, and updated the documented steady-state equation to Q = 2 pi k h (T_a - T_b) / ln(r_b / r_a).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 5. `Buildings.HeatTransfer.Data.Soil` (**Doubt**)

- **File**: [Soil.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Data/Soil.mo)
- **Summary**: Unphysical copy-pasted densities and specific heat capacities in Data.Soil rock records
- **Issue**: The rock records Granite, Basalt, Marble, and Sandstone retained mass density d and specific heat capacity c values copied from Brick, InsulationBoard, GypsumBoard, and Plywood in Buildings.HeatTransfer.Data.Solids. In particular, Sandstone had a density of 540 kg/m3, which is less than half the density of water and overpredicts thermal diffusivity by a factor of about three.
- **Fix**: Updated d and c to representative rock handbook properties for Granite (d=2650, c=790), Basalt (d=2850, c=840), Marble (d=2650, c=880), and Sandstone (d=2200, c=840) while preserving each thermal conductivity k.
- **Verification**: **Doubt**. Rock densities and specific heat capacities span natural geological ranges, and updating Sandstone alters transient borehole simulation trajectories in example models that reference Data.Soil.Sandstone.

## 6. `Buildings.HeatTransfer.Examples.ConductorMultiLayer3`

- **File**: [ConductorMultiLayer3.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Examples/ConductorMultiLayer3.mo)
- **Summary**: Missing surface b state configuration in ConductorMultiLayer3 example
- **Issue**: ConductorMultiLayer3 documented states at both surfaces a and b, but extended ConductorMultiLayer without overriding con(stateAtSurface_b=false). Consequently, ConductorMultiLayer3 simulated the exact same equations as ConductorMultiLayer with no state at surface b.
- **Fix**: Configured con with stateAtSurface_a=true and stateAtSurface_b=true, and inserted an interior convection component convB between con.port_b and TB.port to avoid overconstraining the surface state.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 7. `Buildings.HeatTransfer.Radiosity.Examples.OutdoorRadiosity`

- **File**: [OutdoorRadiosity.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Radiosity/Examples/OutdoorRadiosity.mo)
- **Summary**: Swapped sky and outside air temperature connections in OutdoorRadiosity example
- **Issue**: The outside air temperature source TAir was connected to outRad.TBlaSky and the sky blackbody temperature source TSky was connected to outRad.TOut. This swapped the sky and ambient air temperature inputs.
- **Fix**: Connected TSky.y to outRad.TBlaSky and TAir.y to outRad.TOut.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 8. `Buildings.HeatTransfer.Radiosity.OutdoorRadiosity`

- **File**: [OutdoorRadiosity.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Radiosity/OutdoorRadiosity.mo)
- **Summary**: Unlinearized outgoing radiosity JOut and biased mean radiant temperature TRad when linearize is true
- **Issue**: When linearize was true, OutdoorRadiosity kept TRad4 and JOut equal to the unlinearized fourth-power combination of TBlaSky and TOut while connected surface models linearized emissive power as 4*T0^3*T - 3*T0^4. This broke radiative equilibrium whenever ambient temperature differed from T0 and caused TRad to exceed both TBlaSky and TOut.
- **Fix**: Computed TRad unconditionally as (vieFacSky*TBlaSky^4 + (1 - vieFacSky)*TOut^4)^(1/4) and linearized TRad4 using smoothMax(4*T03*TRad - 3*T04, 1E6, 1E5) when linearize is true.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 9. `Buildings.HeatTransfer.UsersGuide`

- **File**: [UsersGuide.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/UsersGuide.mo)
- **Summary**: Missing layer thickness x in UsersGuide steady-state heat conduction formula
- **Issue**: The steady-state conduction equation for SingleLayer in UsersGuide was written as Q = A k (T_a - T_b), omitting division by the material layer thickness x and leaving inconsistent units of W.m instead of W.
- **Fix**: Updated the documented steady-state heat conduction equation to Q = A k / x (T_a - T_b) and defined A and x.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 10. `Buildings.HeatTransfer.Windows.BaseClasses.AbsorbedRadiation`

- **File**: [AbsorbedRadiation.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/BaseClasses/AbsorbedRadiation.mo)
- **Summary**: Missing exterior shade transmittance in reflected beam absorption and hemispherical value in angular spline arrays
- **Issue**: In AbsorbedRadiation, back-reflected direct solar radiation absorbed by an exterior shade omitted the shade transmittance factor radDat.traRefShaDev[1, 1], allowing an opaque exterior shade to absorb more than 100 percent of incident direct solar radiation. In addition, the angular interpolation arrays included the hemispherical integral index HEM at position NDIR + 2 instead of a clamped 90-degree value, distorting spline derivatives between 80 and 90 degrees.
- **Fix**: Multiplied the back-reflected direct beam absorption term for exterior shades by radDat.traRefShaDev[1, 1], stored hemispherical glass absorptance in a separate parameter coeAbsExHem, and populated indices NDIR + 2 and NDIR + 3 of the angular spline arrays with clamped 90-degree values.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 11. `Buildings.HeatTransfer.Windows.BaseClasses.Examples.Shade`

- **File**: [Shade.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/BaseClasses/Examples/Shade.mo)
- **Summary**: Unpropagated parameter linearize in Windows.BaseClasses.Examples.Shade
- **Issue**: The example model Shade declared a top-level parameter linearize, but all four radiative subcomponents extShaRad, radOut, radIn, and extNonShaRad hardcoded linearize=false and ignored the top-level parameter.
- **Fix**: Set the default of top-level parameter linearize to false to preserve existing nonlinear behavior and propagated linearize=linearize to extShaRad, radOut, radIn, and extNonShaRad.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 12. `Buildings.HeatTransfer.Windows.BaseClasses.GasConvection` (**Doubt**)

- **File**: [GasConvection.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/BaseClasses/GasConvection.mo)
- **Summary**: Wrong physical type Area instead of Height on window height parameter h in GasConvection
- **Issue**: The window height parameter h was declared with type Modelica.Units.SI.Area (unit m2) instead of Modelica.Units.SI.Height (unit m), causing unit inconsistencies in h = sqrt(A) and in cavity aspect ratio calculations.
- **Fix**: Verified the existing fix on disk changing the type of parameter h from Modelica.Units.SI.Area to Modelica.Units.SI.Height.
- **Verification**: **Doubt**. The called functions convectionVerticalCavity and convectionHorizontalCavity lie outside this file list and also declare input h as Modelica.Units.SI.Area, so they require the matching type update in their slice.

## 13. `Buildings.HeatTransfer.Windows.BaseClasses.HeatCapacity` (**Doubt**)

- **File**: [HeatCapacity.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/BaseClasses/HeatCapacity.mo)
- **Summary**: Inaccurate energy conservation statement in Windows.BaseClasses.HeatCapacity documentation
- **Issue**: The documentation of HeatCapacity stated that thermal energy is conserved when one window area shrinks and the other expands, and referred to input signal u instead of ySha. Because the equations intentionally omit der(ySha) to support non-differentiable shade control inputs, energy is strictly conserved only when ySha is constant or TUns equals TSha.
- **Fix**: Updated the documentation and variable description in HeatCapacity to state the exact differential equations and clarify that omitting der(ySha) supports non-differentiable control signals while conserving energy strictly only for constant ySha or equal TUns and TSha.
- **Verification**: **Doubt**. Adding der(ySha) directly to the differential equations would break models that drive window shading with non-differentiable step, switch, hysteresis, or unsmoothed ramp signals, so only the documentation was updated.

## 14. `Buildings.HeatTransfer.Windows.BaseClasses.Overhang`

- **File**: [Overhang.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/BaseClasses/Overhang.mo)
- **Summary**: Zero sunlit fraction without overhang, azimuth wrap-around error, and trigonometric singularities in Overhang
- **Issue**: Overhang contained three physical and numerical errors. First, when haveOverhang was false (dep = 0), fraSun was set to 0 instead of 1, treating an unshaded window as completely shaded. Second, the unwrapped difference solAzi.solAzi - azi failed across +-pi, selecting wR instead of wL on North-facing facades in the morning. Third, y1, x1, and shdwTrnglRtio had trigonometric singularities at verAzi = 0 and verAzi = pi/2, area[i] passed y1 instead of x1 to smoothMin, and crShdArea used an unscaled deltaX = 0.01 m2.
- **Fix**: Set fraSun = 1 when haveOverhang is false, replaced solAzi.solAzi - azi with sin(solAzi.solAzi - azi) and sin(delSolAzi), bounded the sines and cosines of verAzi and alt with smoothMax to eliminate singularities in y1, x1, and shdwTrnglRtio, corrected x2=y1 to x2=x1 in area[i], and scaled crShdArea smoothing width to 0.0001*AWin.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 15. `Buildings.HeatTransfer.Windows.BaseClasses.ShadeRadiation`

- **File**: [ShadeRadiation.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/BaseClasses/ShadeRadiation.mo)
- **Summary**: Incorrect linearization of fourth power of shade temperature in ShadeRadiation
- **Issue**: When linearize is true or during homotopy initialization, ShadeRadiation approximated TSha^4 as T0^3*TSha instead of the first-order Taylor expansion 4*T0^3*TSha - 3*T0^4 used by GlassLayer, IndoorRadiosity, and OpaqueSurface. This caused a fourfold error in linearized radiative conductance and produced spurious radiative heat transfer under isothermal conditions away from T0.
- **Fix**: Added protected final parameter T04 equal to T0^4 and replaced T03*TSha_internal with 4*T03*TSha_internal - 3*T04 in both the linearized branch and the homotopy simplified expression.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 16. `Buildings.HeatTransfer.Windows.BaseClasses.SideFins`

- **File**: [SideFins.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/BaseClasses/SideFins.mo)
- **Summary**: Incorrect shadow diagonal slope tanLambda in SideFins
- **Issue**: In SideFins, the shadow diagonal slope tanLambda was computed as tan(alt)/tan(verAzi) instead of tan(alt)/sin(verAzi), which differed from y2/x2 whenever verAzi was non-zero and corrupted the superposition shaded area.
- **Fix**: Computed tanLambda as alt_t/(verAzi_t*verAzi_c) so that tanLambda equals tan(alt)/sin(verAzi) and matches y2/x2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 17. `Buildings.HeatTransfer.Windows.BaseClasses.SideFins`

- **File**: [SideFins.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/BaseClasses/SideFins.mo)
- **Summary**: Sun-exposed fraction set to zero when side fins have zero depth in SideFins
- **Issue**: When haveSideFins was false, the else branch in SideFins set the sun-exposed window area fraction fraSun to 0 instead of 1, treating a window without side fins as completely shaded.
- **Fix**: Set fraSun to 1 in the else branch when haveSideFins is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 18. `Buildings.HeatTransfer.Windows.BaseClasses.StateInterpolator`

- **File**: [StateInterpolator.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/BaseClasses/StateInterpolator.mo)
- **Summary**: Hardcoded two-state interpolation and unassigned smoothInterpolation call in StateInterpolator
- **Issue**: In StateInterpolator, the multi-state branch assigned H using a hardcoded two-state linear expression followed by an unassigned standalone call to smoothInterpolation. This ignored states beyond index 2 for electrochromic windows with more than two states and left an invalid unassigned function call in the equation section.
- **Fix**: Removed the hardcoded two-state equation and assigned H directly from smoothInterpolation across all NSta support points.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 19. `Buildings.HeatTransfer.Windows.BaseClasses.TransmittedRadiation`

- **File**: [TransmittedRadiation.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/BaseClasses/TransmittedRadiation.mo)
- **Summary**: Hemispherical transmittance contaminating angular spline stencil in TransmittedRadiation
- **Issue**: In TransmittedRadiation, the hemispherical transmittance at index HEM was stored adjacent to the 90-degree entry of the angular interpolation array coeTraWinExtIrr. For incidence angles between 80 and 90 degrees, smoothInterpolation used the hemispherical transmittance in the endpoint slope stencil, producing negative direct transmitted solar radiation near 90 degrees.
- **Fix**: Separated hemispherical exterior transmittance into coeTraWinExtIrrHem for diffuse radiation and padded the angular array coeTraWinExtIrr with clamped 0-degree and 90-degree boundary values over indices 1 to NDIR + 3.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 20. `Buildings.HeatTransfer.Windows.BaseClasses.convectionHorizontalCavity`

- **File**: [convectionHorizontalCavity.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/BaseClasses/convectionHorizontalCavity.mo)
- **Summary**: Wrong SI type Area instead of Height on window height input h in convectionHorizontalCavity
- **Issue**: Function input h representing window height was declared as Modelica.Units.SI.Area with unit m2 instead of Modelica.Units.SI.Height with unit m, causing unit inconsistency with GasConvection and nusseltHorizontalCavityReduced.
- **Fix**: Changed the type of input h from Modelica.Units.SI.Area to Modelica.Units.SI.Height.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 21. `Buildings.HeatTransfer.Windows.BaseClasses.convectionVerticalCavity`

- **File**: [convectionVerticalCavity.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/BaseClasses/convectionVerticalCavity.mo)
- **Summary**: Wrong SI type Area instead of Height on window height input h in convectionVerticalCavity
- **Issue**: Function input h representing window height was declared as Modelica.Units.SI.Area with unit m2 instead of Modelica.Units.SI.Height with unit m, causing dimensional inconsistency in the cavity aspect ratio h/gas.x and unit mismatch with GasConvection.
- **Fix**: Changed the type of input h from Modelica.Units.SI.Area to Modelica.Units.SI.Height.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 22. `Buildings.HeatTransfer.Windows.BaseClasses.nusseltHorizontalCavityEnhanced`

- **File**: [nusseltHorizontalCavityEnhanced.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/BaseClasses/nusseltHorizontalCavityEnhanced.mo)
- **Summary**: Radian-to-degree error in sine argument and missing horizontal tilt folding in nusseltHorizontalCavityEnhanced
- **Issue**: In nusseltHorizontalCavityEnhanced, til in radians was multiplied by 180/pi before calling Modelica.Math.sin, passing degrees into a radian sine function. In addition, til equal to pi for a horizontal floor window was not folded to an acute inclination angle from horizontal, causing unequal Nusselt numbers for floor and ceiling cavities heated from below.
- **Fix**: Computed the acute inclination angle tilAcu from horizontal in radians as asin(min(1, abs(sin(til)))) and evaluated sin(1.8*tilAcu) in the Nusselt number correlation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 23. `Buildings.HeatTransfer.Windows.BaseClasses.nusseltHorizontalCavityReduced`

- **File**: [nusseltHorizontalCavityReduced.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/BaseClasses/nusseltHorizontalCavityReduced.mo)
- **Summary**: Wrong SI type Area instead of Height on window height input h in nusseltHorizontalCavityReduced
- **Issue**: Function input h representing window height was declared as Modelica.Units.SI.Area with unit m2 instead of Modelica.Units.SI.Height with unit m, propagating the wrong unit into convectionVerticalCavity.
- **Fix**: Changed the type of input h from Modelica.Units.SI.Area to Modelica.Units.SI.Height.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 24. `Buildings.HeatTransfer.Windows.Examples.BoundaryHeatTransfer`

- **File**: [BoundaryHeatTransfer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/Examples/BoundaryHeatTransfer.mo)
- **Summary**: IndoorRadiosity area mismatch with glass area in Examples.BoundaryHeatTransfer
- **Issue**: In Examples.BoundaryHeatTransfer, IndoorRadiosity component radIn was parameterized with total window area A instead of glass area (1 - fFra)*A used by ExteriorHeatTransfer, injecting 25 percent excess infrared radiosity into the glass and shade radiosity network.
- **Fix**: Set parameter A of radIn to the glass area (1 - fFra)*A.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 25. `Buildings.HeatTransfer.Windows.Examples.Window`

- **File**: [Window.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/Examples/Window.mo)
- **Summary**: Wrong glass area and unpropagated parameters in Examples.Window
- **Issue**: In Examples.Window, winRad used hardcoded AWin = 1 and indRad used total window area A instead of glass area AGla = A - AFra, while indRad omitted linearize = linearize and intShaCon hardcoded Tilt.Wall instead of til. This overpredicted solar heat gains on the glass and shade by 25 percent and depressed the indoor radiosity equilibrium temperature under isothermal conditions.
- **Fix**: Set indRad(A=AGla, linearize=linearize), winRad(AWin=AGla), and intShaCon(til=til).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 26. `Buildings.HeatTransfer.Windows.FixedShade`

- **File**: [FixedShade.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/FixedShade.mo)
- **Summary**: Unused public azimuth parameter azi in FixedShade
- **Issue**: FixedShade declared public parameter azi without using it, while subcomponent ove bound final azi = conPar.azi, silently ignoring any value passed to FixedShade.azi.
- **Fix**: Defaulted parameter azi to conPar.azi and passed final azi = azi to subcomponent ove.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 27. `Buildings.HeatTransfer.Windows.Functions.BaseClasses.partialWindowRadiation`

- **File**: [partialWindowRadiation.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/Functions/BaseClasses/partialWindowRadiation.mo)
- **Summary**: Erroneous upper bound max = 0 on traRef in partialWindowRadiation
- **Issue**: In partialWindowRadiation, input array traRef specified each max = 0 instead of each max = 1, causing bound-check failures for any positive glass transmittance or reflectance.
- **Fix**: Changed the upper bound attribute on input traRef from each max = 0 to each max = 1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 28. `Buildings.HeatTransfer.Windows.Functions.devAbsInteriorIrradiationInteriorShading`

- **File**: [devAbsInteriorIrradiationInteriorShading.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/Functions/devAbsInteriorIrradiationInteriorShading.mo)
- **Summary**: Glass-side instead of air-side shade properties used for room irradiation in devAbsInteriorIrradiationInteriorShading
- **Issue**: In devAbsInteriorIrradiationInteriorShading, room-side diffuse solar irradiation striking the air-facing surface of an interior shade used glass-side shade properties traRefShaDev[:, 2] instead of air-side properties traRefShaDev[:, 1] for direct absorption and transmission into the shade-glass gap.
- **Fix**: Computed direct room-side shade absorption and inward transmission using air-side entries traRefShaDev[:, 1] and gap multiple-reflection absorption using glass-side entries traRefShaDev[:, 2], while removing unused local variables c and rTau.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 29. `Buildings.HeatTransfer.Windows.Functions.glassAbsExteriorIrradiationExteriorShading`

- **File**: [glassAbsExteriorIrradiationExteriorShading.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/Functions/glassAbsExteriorIrradiationExteriorShading.mo)
- **Summary**: Wrong shade surface reflectance in exterior irradiation absorptance with exterior shading
- **Issue**: Exterior solar radiation transmitted through an exterior shade reflects off pane 1 and strikes the glass-facing surface b of the shade. The function used the air-side shade reflectance refExtShaDev instead of the glass-side shade reflectance traRefShaDev[2, 2] for multiple reflections in the gap between pane 1 and the exterior shade.
- **Fix**: Replaced refExtShaDev with the glass-side shade reflectance traRefShaDev[2, 2] in the inter-reflection factor c and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 30. `Buildings.HeatTransfer.Windows.Functions.glassAbsExteriorIrradiationInteriorShading`

- **File**: [glassAbsExteriorIrradiationInteriorShading.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/Functions/glassAbsExteriorIrradiationInteriorShading.mo)
- **Summary**: Wrong angular index and missing inter-pane reflection denominators in glass absorptance with interior shading
- **Issue**: Solar radiation reflected from an interior shade strikes the glazing stack diffusely, yet the function evaluated the single-pane front and back absorptances absFro and absBac at the direct beam angle index iD instead of the hemispherical index HEM. In addition, for multi-pane windows with N >= 2, the function omitted the inter-pane multiple-reflection denominators, which violated solar energy conservation.
- **Fix**: Evaluated absFro and absBac at the hemispherical index HEM and divided the multi-pane absorption terms by the inter-pane multiple-reflection denominators deno1 and deno2 with small-denominator guards.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 31. `Buildings.HeatTransfer.Windows.Functions.glassAbsInteriorIrradiationExteriorShading`

- **File**: [glassAbsInteriorIrradiationExteriorShading.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/Functions/glassAbsInteriorIrradiationExteriorShading.mo)
- **Summary**: Missing inter-pane reflection denominators and wrong shade surface reflectance for interior irradiation with exterior shading
- **Issue**: Diffuse interior radiation transmitted through pane 1 strikes the glass-facing surface b of an exterior shade, yet the function used the air-side shade reflectance refExtShaDev instead of the glass-side shade reflectance traRefShaDev[2, 2]. Furthermore, for multi-pane windows with N >= 2, the function omitted the inter-pane multiple-reflection denominators for radiation reflected back from the exterior shade into the glazing stack, which violated hemispherical energy conservation.
- **Fix**: Replaced refExtShaDev with traRefShaDev[2, 2] in fac and divided the multi-pane absorption terms by the inter-pane multiple-reflection denominators deno1 and deno2 with small-denominator guards.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 32. `Buildings.HeatTransfer.Windows.Functions.glassAbsInteriorIrradiationInteriorShading`

- **File**: [glassAbsInteriorIrradiationInteriorShading.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/Functions/glassAbsInteriorIrradiationInteriorShading.mo)
- **Summary**: Wrong shade surface transmittance for interior irradiation with interior shading
- **Issue**: Diffuse solar irradiation from the room strikes the air-facing surface a of an interior shade before entering the gap between the shade and pane N. The function used the glass-side shade transmittance traIntShaDev instead of the air-side shade transmittance traRefShaDev[1, 1] for inward transmission into the gap.
- **Fix**: Replaced traIntShaDev with the air-side shade transmittance traRefShaDev[1, 1] in the factor c and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 33. `Buildings.HeatTransfer.Windows.Functions.glassTRInteriorIrradiationNoShading`

- **File**: [glassTRInteriorIrradiationNoShading.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/Functions/glassTRInteriorIrradiationNoShading.mo)
- **Summary**: Swapped reflectance indices and missing diagonal elements in interior glass transmittance and reflectance function
- **Issue**: The helper function glassTRExteriorIrradiationNoShading stores stack back reflectance at index dTraRef[Rb, j, i, iD, 1:NSta] with j > i while leaving dTraRef[Rb, i, j, iD, 1:NSta] equal to zero for i < j. The function copied the unpopulated zero entries dTraRef[Rb, i, j, iD, 1:NSta] into traRef[Ra, N + 1 - i, N + 1 - j, iD, 1:NSta] and omitted copying the single-pane diagonal elements i == j.
- **Fix**: Copied the single-pane diagonal elements into traRef and assigned dTraRef[Rb, j, i, iD, 1:NSta] to traRef[Ra, N + 1 - j, N + 1 - i, iD, 1:NSta].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 34. `Buildings.HeatTransfer.Windows.Functions.winTExteriorIrradiatrionExteriorShading`

- **File**: [winTExteriorIrradiatrionExteriorShading.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/Functions/winTExteriorIrradiatrionExteriorShading.mo)
- **Summary**: Wrong shade surface reflectance in window transmittance with exterior shading
- **Issue**: Exterior solar radiation transmitted through an exterior shade reflects off pane 1 and strikes the glass-facing surface b of the shade. The function used the air-side shade reflectance refExtShaDev instead of the glass-side shade reflectance traRefShaDev[2, 2] for multiple reflections between pane 1 and the exterior shade.
- **Fix**: Replaced refExtShaDev with the glass-side shade reflectance traRefShaDev[2, 2] in the inter-reflection factor c and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 35. `Buildings.HeatTransfer.Windows.Functions.winTRInteriorIrradiationExteriorShading`

- **File**: [winTRInteriorIrradiationExteriorShading.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/Functions/winTRInteriorIrradiationExteriorShading.mo)
- **Summary**: Wrong shade surface properties and swapped output index documentation in window interior irradiation with exterior shading
- **Issue**: Interior solar radiation exiting pane 1 strikes the glass-facing surface b of an exterior shade, yet the equations used the air-side shade transmittance traExtShaDev and reflectance refExtShaDev instead of the glass-side values traRefShaDev[1, 2] and traRefShaDev[2, 2]. In addition, the HTML documentation swapped indices 2 and 3 of traRefIntIrrExtSha relative to the constants Ra = 2 and Rb = 3 used in the algorithm.
- **Fix**: Replaced traExtShaDev with traRefShaDev[1, 2] and refExtShaDev with traRefShaDev[2, 2] in the transmittance and reflectance equations, and updated the documentation so index 2 is the dummy value and index 3 is the back reflectance.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 36. `Buildings.HeatTransfer.Windows.Functions.winTRInteriorIrradiationInteriorShading`

- **File**: [winTRInteriorIrradiationInteriorShading.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/Functions/winTRInteriorIrradiationInteriorShading.mo)
- **Summary**: Wrong shade surface transmittance and reflectance in window interior irradiation with interior shading
- **Issue**: Diffuse solar irradiation from the room strikes the air-facing surface a of an interior shade, so initial transmission into the shade-glass gap uses traRefShaDev[1, 1] and direct reflection back to the room uses traRefShaDev[2, 1]. The function instead used the glass-side values traIntShaDev in c and refIntShaDev in the direct reflection term of traRefIntIrrIntSha[Rb, iSta].
- **Fix**: Replaced traIntShaDev with traRefShaDev[1, 1] in c and replaced refIntShaDev with traRefShaDev[2, 1] in the direct reflectance term of traRefIntIrrIntSha[Rb, iSta].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 37. `Buildings.HeatTransfer.Windows.InteriorHeatTransferConvective`

- **File**: [InteriorHeatTransferConvective.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/InteriorHeatTransferConvective.mo)
- **Summary**: Window frame interior convection scaled by unshaded glass fraction
- **Issue**: The room-side window frame convection component conFra has constant area AFra and no parallel shaded-frame convection path, yet conFra.u was connected to shaSig.yCom. Deploying either an interior or an exterior shade drove shaSig.yCom toward 1e-6 and reduced room-side convective heat transfer at the window frame nearly to zero. The model also contained a duplicate connect(conFra.fluid, air) statement.
- **Fix**: Connected conFra.u to a protected constant unit block uni(k=1) instead of shaSig.yCom and removed the duplicate connect(conFra.fluid, air) statement.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 38. `Buildings.HeatTransfer.Windows.Window`

- **File**: [Window.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/HeatTransfer/Windows/Window.mo)
- **Summary**: Room-side glass heat capacity uses exterior pane thickness instead of room-facing pane thickness
- **Issue**: The protected record matGla defines the thickness of the room-facing glass pane as x = glaSys.glass[end].x, and capGla represents the thermal capacity of the room-facing glass pane. However, capGla computed C using the exterior pane thickness glaSys.glass[1].x instead of matGla.x.
- **Fix**: Changed the heat capacity binding in capGla from AGla*glaSys.glass[1].x*matGla.d*matGla.c to AGla*matGla.x*matGla.d*matGla.c and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

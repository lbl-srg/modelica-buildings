# Physics and Mathematics Bug Report for `Buildings.ThermalZones`

This report documents 92 physics, mathematics, dimensional, and control issues identified and corrected across 81 Modelica files in `Buildings.ThermalZones`. Independent verification was performed using separate LLM models (`pro` and `flash`) alongside OpenModelica `checkModel` validation.

## 1. `Buildings.ThermalZones.Detailed.BaseClasses.CFDAirHeatMassBalance`

- **File**: [CFDAirHeatMassBalance.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/CFDAirHeatMassBalance.mo)
- **Summary**: Incorrect partition surface tilts in assignSurfaceIdentifier
- **Issue**: In assignSurfaceIdentifier, tilConPar[i] has SI unit rad, where ceiling tilt is 0, wall tilt is pi/2, and floor tilt is pi. The function assigned tilConPar[i] to partition surface a and tilConPar[i] + pi/180 to partition surface b, which added 1 degree instead of flipping the surface normal and inverted surfaces a and b relative to MixedAirHeatMassBalance.
- **Fix**: Set til to Modelica.Constants.pi - tilConPar[i] for partition surface a and tilConPar[i] for partition surface b in assignSurfaceIdentifier.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 2. `Buildings.ThermalZones.Detailed.BaseClasses.CFDAirHeatMassBalance`

- **File**: [CFDAirHeatMassBalance.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/CFDAirHeatMassBalance.mo)
- **Summary**: Zero Kelvin fixed temperature for heat-flow-rate CFD surfaces when useCFD is false
- **Issue**: In initial equation, yFixed[i] was unconditionally set to Q_flow_fixed[i] (default 0 W) for all surface indices i in 1:kSurBou + nSurBou. When useCFD is false, surfaces configured with CFDBoundaryConditions.HeatFlowRate connect cfd.y[i] to T_in, so their surface temperatures were forced to 0 K.
- **Fix**: Added protected helper function selectFixedSurfaceValue and assigned yFixed[i] to Q_flow_fixed[i] when surIde[i].bouCon equals CFDBoundaryConditions.Temperature and to TRooAve_fixed otherwise.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 3. `Buildings.ThermalZones.Detailed.BaseClasses.CFDExchange`

- **File**: [CFDExchange.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/CFDExchange.mo)
- **Summary**: Unguarded CFD co-simulation startup and invalid min=2 bound in assertStringsAreUnique
- **Issue**: In initial equation, CFDExchange unconditionally called sendParameters even when activateInterface was false, starting the external FFD co-simulation thread. In addition, assertStringsAreUnique declared input Integer n(min=2), violating the lower bound when nSen < 2 or nPorts < 2.
- **Fix**: Guarded the calls to assertStringsAreUnique and sendParameters with if activateInterface and changed the lower bound of input Integer n in assertStringsAreUnique from 2 to 0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 4. `Buildings.ThermalZones.Detailed.BaseClasses.CFDFluidInterface`

- **File**: [CFDFluidInterface.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/CFDFluidInterface.mo)
- **Summary**: Wrong sign on species mass flow sum in steady-state mass balance
- **Issue**: For SteadyState mass dynamics, the mass balance equation was written as 0 = sum(ports.m_flow) + sum(mbXi_flow). Because ports.m_flow is total moist-air mass flow rate and mbXi_flow is net entering water-vapor mass flow rate, the plus sign double-counted entering vapor and violated dry-air mass conservation whenever room moisture was added or removed.
- **Fix**: Changed the steady-state mass balance equation to 0 = sum(ports.m_flow) - (if Medium.reducedX then sum(mbXi_flow) else 0).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 5. `Buildings.ThermalZones.Detailed.BaseClasses.CFDSurfaceInterface`

- **File**: [CFDSurfaceInterface.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/CFDSurfaceInterface.mo)
- **Summary**: Inverted convective heat flow sign for temperature CFD boundary condition
- **Issue**: For CFDBoundaryConditions.Temperature, the FFD C code computes surface heat flux as h*(T_fluid - T_wall), which is positive from room air into the solid surface, whereas CFDSurfaceInterface.port.Q_flow is positive from the solid surface into the room air. Equating Q_flow_internal to port.Q_flow without negation inverted convective heat transfer on all temperature-boundary surfaces.
- **Fix**: Set Q_flow_internal equal to -port.Q_flow when bouCon equals CFDBoundaryConditions.Temperature and equal to port.Q_flow otherwise.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 6. `Buildings.ThermalZones.Detailed.BaseClasses.Examples.RadiationTemperature`

- **File**: [RadiationTemperature.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/Examples/RadiationTemperature.mo)
- **Summary**: Inconsistent shade configuration in RadiationTemperature example
- **Issue**: In Examples.RadiationTemperature, radTem enabled haveShade = true with shade boundary condition bouSha, while datConExtWin inherited SingleClear3 with haveInteriorShade = false. That combination caused unphysical radiative weights prior to guarding epsSha and left the example glazing record inconsistent with its shade heat port.
- **Fix**: Set haveInteriorShade = true on SingleClear3 in datConExtWin within the extends PartialInfraredRadiation modification.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 7. `Buildings.ThermalZones.Detailed.BaseClasses.ExteriorBoundaryConditions`

- **File**: [ExteriorBoundaryConditions.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/ExteriorBoundaryConditions.mo)
- **Summary**: Linear angle approximation instead of hemispherical sky view factor in ExteriorBoundaryConditions
- **Issue**: In ExteriorBoundaryConditions, skyRadExc computed vieFacSky as (pi - til)/pi instead of the hemispherical diffuse sky view factor 0.5*(1 + cos(til)), underestimating sky view factors on sloped roofs and exceeding 1 for negative tilts.
- **Fix**: Replaced (Modelica.Constants.pi - conPar[i].til)./Modelica.Constants.pi with 0.5*(1 + Modelica.Math.cos(conPar[i].til)) in skyRadExc.vieFacSky.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 8. `Buildings.ThermalZones.Detailed.BaseClasses.ExteriorBoundaryConditionsWithWindow`

- **File**: [ExteriorBoundaryConditionsWithWindow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/ExteriorBoundaryConditionsWithWindow.mo)
- **Summary**: Linear angle approximation instead of hemispherical sky view factor in ExteriorBoundaryConditionsWithWindow
- **Issue**: In ExteriorBoundaryConditionsWithWindow, both conExtWin and skyRadExcWin computed vieFacSky as (pi - til)/pi instead of the hemispherical diffuse sky view factor 0.5*(1 + cos(til)).
- **Fix**: Replaced (Modelica.Constants.pi - conPar[i].til) ./ Modelica.Constants.pi with 0.5*(1 + Modelica.Math.cos(conPar[i].til)) in both conExtWin and skyRadExcWin.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 9. `Buildings.ThermalZones.Detailed.BaseClasses.InfraredRadiationExchange`

- **File**: [InfraredRadiationExchange.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/InfraredRadiationExchange.mo)
- **Summary**: Division by zero on kOpaInv when opaque area or infrared emissivity is zero
- **Issue**: In initial equation, kOpaInv[i] = 1/kOpa[i] divided by zero whenever an opaque surface had zero area (such as a frameless window with fFra = 0 or a full-area window with A = AWin) or zero infrared emissivity (such as OpaqueSurfaces.White with absIR = 0).
- **Fix**: Added structural parameter haveEmissivePower to guard kOpaInv[i] in initial equation and set J[j] = -rhoOpa[j]*G[j] and T4Opa[j] explicitly from TOpa[j] when haveEmissivePower[j] is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 10. `Buildings.ThermalZones.Detailed.BaseClasses.InfraredRadiationExchange`

- **File**: [InfraredRadiationExchange.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/InfraredRadiationExchange.mo)
- **Summary**: Incorrect linearized fourth-power temperature formula in InfraredRadiationExchange documentation
- **Issue**: The HTML documentation of InfraredRadiationExchange misspelled linearizeRadiation and stated that (T^i)^4 is replaced with T_0^3 * T^i instead of 4 * T_0^3 * T^i - 3 * T_0^4.
- **Fix**: Corrected the parameter name to linearizeRadiation and updated the linearized formula in Documentation(info=...) to 4 T_0^3 T^i - 3 T_0^4.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 11. `Buildings.ThermalZones.Detailed.BaseClasses.MixedAirHeatMassBalance`

- **File**: [MixedAirHeatMassBalance.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/MixedAirHeatMassBalance.mo)
- **Summary**: Incorrect prescribedHeatFlowRate = true setting on room air mixing volume
- **Issue**: MixedAirHeatMassBalance instantiated MixingVolumeMoistAir vol with final prescribedHeatFlowRate = true even though temperature-dependent surface convection models connect to vol.heatPort. For SteadyState energy dynamics with nPorts = 2, this enabled StaticTwoPortConservationEquation and decoupled vol.T from surface convection near zero mass flow rate.
- **Fix**: Changed final prescribedHeatFlowRate = true to final prescribedHeatFlowRate = false on vol.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 12. `Buildings.ThermalZones.Detailed.BaseClasses.PartialSurfaceInterfaceRadiative`

- **File**: [PartialSurfaceInterfaceRadiative.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/PartialSurfaceInterfaceRadiative.mo)
- **Summary**: Incorrect room-side infrared absorptivity epsConExtWinSha for shaded windows
- **Issue**: PartialSurfaceInterfaceRadiative unconditionally set epsConExtWinSha equal to datConExtWin.glaSys.shade.absIR_a, applying the shade absorptivity even when only an exterior shade was present (haveInteriorShade = false) and omitting infrared radiation transmitted through partially transparent interior shades to the interior glass pane.
- **Fix**: Updated epsConExtWinSha to use shade.absIR_a + shade.tauIR_a * glass[end].absIR_b when haveInteriorShade is true and glass[end].absIR_b otherwise.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 13. `Buildings.ThermalZones.Detailed.BaseClasses.RadiationTemperature`

- **File**: [RadiationTemperature.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/RadiationTemperature.mo)
- **Summary**: Unconditional interior shade emissivity epsSha and wrong shade transmittance side in RadiationTemperature
- **Issue**: RadiationTemperature set epsSha to shade.absIR_a without checking haveInteriorShade and used shade.tauIR_a instead of shade.tauIR_b in tauSha. For windows with only an exterior shade, epsSha remained nonzero while tauSha equaled 1, producing an effective emissivity greater than 1 and weighting room air temperature into TRad.
- **Fix**: Guarded epsSha with haveInteriorShade (returning 0 when false) and changed tauSha to use shade.tauIR_b when haveInteriorShade is true.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 14. `Buildings.ThermalZones.Detailed.BaseClasses.RadiationTemperature`

- **File**: [RadiationTemperature.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/RadiationTemperature.mo)
- **Summary**: Wrong shading fraction factor in RadiationTemperature documentation equation
- **Issue**: In Documentation(info=...) of RadiationTemperature, the radiative power of the shaded window fraction multiplied the transmitted glass term by (1 - u) instead of u.
- **Fix**: Factored u out of both terms in the shaded-window equation in Documentation(info=...).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 15. `Buildings.ThermalZones.Detailed.BaseClasses.RoomHeatMassBalance`

- **File**: [RoomHeatMassBalance.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/RoomHeatMassBalance.mo)
- **Summary**: Glass absorptivity passed instead of shade absorptivity for shaRad.absIR_glass
- **Issue**: In RoomHeatMassBalance, the room-side shade radiation component shaRad set absIR_glass to the room-facing glass pane absorptivity glass[end].absIR_b instead of the shade glass-facing absorptivity shade.absIR_b, ignoring shade properties and causing negative shade reflectivity when glass[end].absIR_b + shade.tauIR_b exceeded 1.
- **Fix**: Changed final absIR_glass in shaRad to datConExtWin.glaSys.shade.absIR_b.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 16. `Buildings.ThermalZones.Detailed.BaseClasses.RoomHeatMassBalance`

- **File**: [RoomHeatMassBalance.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/RoomHeatMassBalance.mo)
- **Summary**: Swapped floor flags for partition surfaces a and b in RoomHeatMassBalance
- **Issue**: RoomHeatMassBalance assigned is_floorConPar_a = datConPar.is_floor and is_floorConPar_b = datConPar.is_ceiling, whereas MixedAirHeatMassBalance assigns tilt pi - datConPar.til to opa_a and datConPar.til to opa_b. Consequently, direct solar gains on internal horizontal slabs were applied to the ceiling-facing surface while floor natural convection acted on the opposite surface.
- **Fix**: Set is_floorConPar_a = datConPar.is_ceiling and is_floorConPar_b = datConPar.is_floor to match the partition surface tilts.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 17. `Buildings.ThermalZones.Detailed.BaseClasses.SkyRadiationExchange`

- **File**: [SkyRadiationExchange.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/SkyRadiationExchange.mo)
- **Summary**: Wrong SI unit type on radiative thermal conductance h in SkyRadiationExchange
- **Issue**: Protected variable h[n] in SkyRadiationExchange was declared as Modelica.Units.SI.CoefficientOfHeatTransfer (W/(m2.K)), even though k[i] = 4*A[i]*sigma*absIR[i] (W/K4) already includes surface area A[i], causing unit inconsistencies in h[i] = k[i]*TEnv[i]^3 and port[i].Q_flow = h[i]*(port[i].T - TEnv[i]) at lines 42 and 43.
- **Fix**: Changed the type of protected variable h[n] from Modelica.Units.SI.CoefficientOfHeatTransfer to Modelica.Units.SI.ThermalConductance and updated its description.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 18. `Buildings.ThermalZones.Detailed.BaseClasses.SolarRadiationExchange`

- **File**: [SolarRadiationExchange.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/SolarRadiationExchange.mo)
- **Summary**: Missing absorptivity-plus-transmissivity factor in SolarRadiationExchange documentation formulas
- **Issue**: In Documentation(info=...) of SolarRadiationExchange, the denominator of Q^i_dif omitted (&epsilon;^j + &tau;^j) inside the summation over j, and the text equated J_out^i to Q^i without dividing by (&epsilon;^i + &tau;^i).
- **Fix**: Added (&epsilon;^j + &tau;^j) to the diffuse distribution denominator and updated the expression for J_out^i in Documentation(info=...).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 19. `Buildings.ThermalZones.Detailed.BaseClasses.SolarRadiationExchange`

- **File**: [SolarRadiationExchange.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/BaseClasses/SolarRadiationExchange.mo)
- **Summary**: Missing division by (eps + tau) in room-side window solar irradiance HOutConExtWin
- **Issue**: In SolarRadiationExchange, -Q_flow[j + NOpa] is weighted by epsTauA[j + NOpa] = (eps + tau)*A, representing solar power absorbed or transmitted by window j rather than total incident solar power striking window j. Dividing -Q_flow[j + NOpa] only by AConExtWinGla[j] multiplied HOutConExtWin by (eps + tau) a second time inside AbsorbedRadiation and violated room solar energy conservation.
- **Fix**: Added protected parameter epsTauAWinInv[NWin] in initial equation and computed HOutConExtWin[j] = -Q_flow[j + NOpa]*epsTauAWinInv[j] and JOutConExtWin[j] = AConExtWinGla[j]*HOutConExtWin[j].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 20. `Buildings.ThermalZones.Detailed.CFD`

- **File**: [CFD.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/CFD.mo)
- **Summary**: Broken zero-sensor handling for haveSensor, nSen, and sensorName in CFD room model
- **Issue**: In CFD, haveSensor indexed sensorName[1] unconditionally, causing an out-of-bounds subscript error for an empty array fill("", 0). For sensorName = {""}, haveSensor evaluated to false while nSen remained 1, causing a sensor count mismatch and unallocated sensor buffer in cfdStartCosimulation.c.
- **Fix**: Computed haveSensor by summing string lengths over 1:size(sensorName, 1), set nSen to 0 when haveSensor is false, and passed sensorName[1:nSen] to air.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 21. `Buildings.ThermalZones.Detailed.Constructions.Examples.ExteriorWallTwoWindows`

- **File**: [ExteriorWallTwoWindows.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Constructions/Examples/ExteriorWallTwoWindows.mo)
- **Summary**: Wrong window convection and radiosity areas, unpropagated frame fraction, and broken shade connections in ExteriorWallTwoWindows
- **Issue**: In ExteriorWallTwoWindows, component intShaCon of type InteriorHeatTransferConvective received total wall plus window area A equal to {30, 30} m2 instead of window plus frame area AWin equal to {6, 3} m2, inflating interior glass and frame convective conductances by factors of 5 and 10. Component indRad of type IndoorRadiosity received AWin instead of glass area AGla, injecting 11.1 percent excess blackbody radiosity into the center-of-glass radiosity balance and violating isothermal equilibrium. In addition, top-level parameter fFra was not propagated to conPar, QAbsSha.y of dimension 2 was connected to scalar intShaRad[1].QSolAbs_flow, and shade control signals intShaRad.u and intShaCon.uSha were unconnected.
- **Fix**: Changed intShaCon area from A to AWin, changed indRad area from AWin to AGla, propagated fFra to conPar, connected QAbsSha.y to intShaRad.QSolAbs_flow, and connected replicator.y to intShaRad.u and conditionally to intShaCon.uSha.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 22. `Buildings.ThermalZones.Detailed.Constructions.Examples.ExteriorWallWithWindow`

- **File**: [ExteriorWallWithWindow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Constructions/Examples/ExteriorWallWithWindow.mo)
- **Summary**: Wrong window convection and radiosity areas and unpropagated frame fraction in ExteriorWallWithWindow
- **Issue**: In ExteriorWallWithWindow, component intShaCon of type InteriorHeatTransferConvective received total wall plus window area A equal to 30 m2 instead of window plus frame area AWin equal to 6 m2, inflating interior window convective conductances by a factor of 5. Component indRad of type IndoorRadiosity received AWin instead of glass area AGla, injecting 11.1 percent excess blackbody radiosity into the center-of-glass radiosity balance and violating isothermal equilibrium. In addition, top-level parameter fFra was not propagated to conPar.
- **Fix**: Changed intShaCon area from each A=A to each A=AWin, changed indRad area from AWin to AGla, and propagated fFra=fFra to conPar.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 23. `Buildings.ThermalZones.Detailed.Examples.FFD.RoomOnlyExteriorWallNoWindow`

- **File**: [RoomOnlyExteriorWallNoWindow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Examples/FFD/RoomOnlyExteriorWallNoWindow.mo)
- **Summary**: Missing exterior surface azimuth angles in RoomOnlyExteriorWallNoWindow
- **Issue**: In RoomOnlyExteriorWallNoWindow, record datConExt defined East, West, North, and South walls along with Floor and Ceiling, but omitted parameter azi. All six surfaces inherited azi=0 corresponding to South orientation, which applied South-facing windward and leeward forced exterior convection modifiers and solar orientation to the East, West, and North walls.
- **Fix**: Specified azi={E, W, N, S, S, S} using Buildings.Types.Azimuth constants in datConExt.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 24. `Buildings.ThermalZones.Detailed.Examples.FFD.WindowWithShade`

- **File**: [WindowWithShade.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Examples/FFD/WindowWithShade.mo)
- **Summary**: Missing North wall surface azimuth angle in WindowWithShade
- **Issue**: In WindowWithShade, record datConExt defined North Wall, South Wall, Floor, and Ceiling, but omitted parameter azi. Consequently, North Wall inherited azi=0 corresponding to South orientation for wind-direction-dependent exterior forced convection and solar irradiation.
- **Fix**: Specified azi={N, S, S, S} using Buildings.Types.Azimuth constants in datConExt.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 25. `Buildings.ThermalZones.Detailed.Examples.FFD.WindowWithoutShade`

- **File**: [WindowWithoutShade.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Examples/FFD/WindowWithoutShade.mo)
- **Summary**: Missing North wall surface azimuth angle in WindowWithoutShade
- **Issue**: In WindowWithoutShade, record datConExt defined North Wall, South Wall, Floor, and Ceiling, but omitted parameter azi. Consequently, North Wall inherited azi=0 corresponding to South orientation for wind-direction-dependent exterior forced convection and solar irradiation.
- **Fix**: Specified azi={N, S, S, S} using Buildings.Types.Azimuth constants in datConExt.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 26. `Buildings.ThermalZones.Detailed.FLEXLAB.Data.Constructions.OpaqueConstructions.DividingWalls.TestBedDividingWall`

- **File**: [TestBedDividingWall.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/FLEXLAB/Data/Constructions/OpaqueConstructions/DividingWalls/TestBedDividingWall.mo)
- **Summary**: Tenfold layer thickness errors in TestBedDividingWall material record
- **Issue**: In TestBedDividingWall, four layers of the symmetric 10-layer double-wall assembly had 10x decimal-point errors in thickness x. Layers 5, 6, and 8 specified Plywood(x=0.127) instead of 0.0127 m for 0.5 inch plywood, and layer 10 specified GypsumBoard(x=0.1588) instead of 0.01588 m for 0.625 inch gypsum board, breaking symmetry, overstating conductive resistance, and inflating interior surface thermal capacitance by a factor of 10.
- **Fix**: Corrected x from 0.127 to 0.0127 in plywood layers 5, 6, and 8, and corrected x from 0.1588 to 0.01588 in gypsum board layer 10.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 27. `Buildings.ThermalZones.Detailed.FLEXLAB.Data.Constructions.OpaqueConstructions.DividingWalls.TestCellDividngWall`

- **File**: [TestCellDividngWall.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/FLEXLAB/Data/Constructions/OpaqueConstructions/DividingWalls/TestCellDividngWall.mo)
- **Summary**: Tenfold layer thickness errors in TestCellDividngWall material record
- **Issue**: In TestCellDividngWall, two layers of the symmetric 7-layer dividing wall assembly had 10x decimal-point errors in thickness x. Layer 5 specified Plywood(x=0.127) instead of 0.0127 m matching layer 3, and layer 7 specified GypsumBoard(x=0.1588) instead of 0.01588 m matching layer 1, breaking symmetry and inflating the room-facing gypsum heat capacity by a factor of 10.
- **Fix**: Corrected x from 0.127 to 0.0127 in plywood layer 5 and corrected x from 0.1588 to 0.01588 in gypsum board layer 7.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 28. `Buildings.ThermalZones.Detailed.FLEXLAB.Rooms.Examples.X3WithRadiantFloor`

- **File**: [X3WithRadiantFloor.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/FLEXLAB/Rooms/Examples/X3WithRadiantFloor.mo)
- **Summary**: Short-circuited ventilation airflow on single fluid port of closet AClo in X3WithRadiantFloor
- **Issue**: In X3WithRadiantFloor, closet zone AClo was instantiated with nPorts=1, and both supply air source airInCloA.ports[1] and exhaust boundary airOutCloA.ports[1] were connected to AClo.ports[1]. Because air density in Buildings.Media.Air is independent of temperature and port pressure is fixed by airOutCloA, AClo.ports[1].m_flow was identically zero and all ventilation air bypassed AClo directly into airOutCloA.
- **Fix**: Changed nPorts from 1 to 2 in AClo and connected airInCloA.ports[1] to AClo.ports[2], matching BClo and the other room instances.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 29. `Buildings.ThermalZones.Detailed.FLEXLAB.Rooms.X3A.Closet`

- **File**: [Closet.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/FLEXLAB/Rooms/X3A/Closet.mo)
- **Summary**: Inverted material layer order in floor slab construction slaCon of X3A.Closet
- **Issue**: In X3A.Closet, floor slab construction slaCon in datConBou[3] used the room-to-ground layer order of SingleCircuitSlab instead of the outside-to-room convention required by MixedAir.conBou, where material[1] faces ground port surf_conBou[3] and material[3] faces the room interior. This placed the 0.2 m structural base concrete inside the room above the insulation and placed the 0.1524 m discretized topping slab against the prescribed ground temperature.
- **Fix**: Reversed slaCon.material so that material[1] is the 0.2 m ground-side structural concrete, material[2] is the 0.127 m insulation layer, and material[3] is the 0.1524 m room-side concrete layer with nSta=5.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 30. `Buildings.ThermalZones.Detailed.FLEXLAB.Rooms.X3A.ClosetFullBed`

- **File**: [ClosetFullBed.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/FLEXLAB/Rooms/X3A/ClosetFullBed.mo)
- **Summary**: Inverted material layer order in floor slab construction slaCon of X3A.ClosetFullBed
- **Issue**: In X3A.ClosetFullBed, floor slab construction slaCon in datConBou[2] used the room-to-ground layer order of SingleCircuitSlab instead of the outside-to-room convention required by MixedAir.conBou, placing the 0.2 m structural sub-slab on the room side above the insulation and the 0.1524 m topping slab on the ground side.
- **Fix**: Reversed slaCon.material so that material[1] is the 0.2 m ground-side structural concrete, material[2] is the 0.127 m insulation layer, and material[3] is the 0.1524 m room-side concrete layer with nSta=5.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 31. `Buildings.ThermalZones.Detailed.FLEXLAB.Rooms.X3A.Electrical`

- **File**: [Electrical.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/FLEXLAB/Rooms/X3A/Electrical.mo)
- **Summary**: Inverted material layer order in floor slab construction slaCon of X3A.Electrical
- **Issue**: In X3A.Electrical, floor slab construction slaCon in datConBou[1] used the room-to-ground layer order of SingleCircuitSlab instead of the outside-to-room convention required by MixedAir.conBou, placing the 0.2 m structural sub-slab on the room side above the insulation and the 0.1524 m topping slab on the ground side. In addition, the documentation table swapped eleExt and extDooUn for the west exterior door and wall.
- **Fix**: Reversed slaCon.material so that material[1] is the 0.2 m ground-side structural concrete, material[2] is the 0.127 m insulation layer, and material[3] is the 0.1524 m room-side concrete layer with nSta=5, and corrected the swapped door and wall layer names in the documentation table.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 32. `Buildings.ThermalZones.Detailed.FLEXLAB.Rooms.X3A.TestCellFullBed`

- **File**: [TestCellFullBed.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/FLEXLAB/Rooms/X3A/TestCellFullBed.mo)
- **Summary**: Wrong boundary surface port index surf_surBou[2] in documentation of X3A.TestCellFullBed
- **Issue**: In X3A.TestCellFullBed, surBou[1..4] represent the four horizontal floor slab sections and surBou[5] represents the 33.44 m2 vertical east dividing wall coupling to X3B.TestCell. However, the documentation tables instructed users to connect X3B.TestCell.surf_conBou[1] to surf_surBou[2], which corresponds to a 10.03 m2 horizontal floor slab section.
- **Fix**: Updated the documentation tables in TestCellFullBed to reference surBou[5], surf_surBou[5], and class name TestCellFullBed.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 33. `Buildings.ThermalZones.Detailed.FLEXLAB.Rooms.X3B.Closet`

- **File**: [Closet.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/FLEXLAB/Rooms/X3B/Closet.mo)
- **Summary**: Inverted material layer order in floor slab construction slaCon of X3B.Closet
- **Issue**: In X3B.Closet, floor slab construction slaCon in datConBou[3] used the room-to-ground layer order of SingleCircuitSlab instead of the outside-to-room convention required by MixedAir.conBou, placing the 0.2 m structural sub-slab on the room side above the insulation and the 0.1524 m topping slab on the ground side.
- **Fix**: Reversed slaCon.material so that material[1] is the 0.2 m ground-side structural concrete, material[2] is the 0.127 m insulation layer, and material[3] is the 0.1524 m room-side concrete layer with nSta=5.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 34. `Buildings.ThermalZones.Detailed.FLEXLAB.Rooms.X3B.Electrical`

- **File**: [Electrical.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/FLEXLAB/Rooms/X3B/Electrical.mo)
- **Summary**: Inverted floor slab material layer order in slaCon
- **Issue**: In MixedAir, datConBou[1] connects opa_a (material[1]) to the exterior ground temperature port surf_conBou[1] and opa_b (material[3]) to the room interior. Because slaCon was copied from SingleCircuitSlab without reversing the layer order, the 0.2 m structural sub-slab faced the room interior and the 0.1524 m topping slab faced the ground.
- **Fix**: Reversed slaCon.material so that material[1] is the 0.2 m ground-side structural concrete, material[2] is the 0.127 m insulation layer, and material[3] is the 0.1524 m room-side topping concrete with nSta=5.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 35. `Buildings.ThermalZones.Detailed.Validation.BESTEST.Cases6xx.Case600FF`

- **File**: [Case600FF.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/BESTEST/Cases6xx/Case600FF.mo)
- **Summary**: Double altitude density adjustment on infiltration mass flow rate in Case600FF
- **Issue**: InfiltrationRate.k used the altitude-adjusted rate 0.414 ACH while weaDat read Denver barometric pressure from the weather file into density.d. Multiplying InfiltrationRate.y by density.d applied the altitude density ratio twice and reduced infiltration mass flow rate by about 17.4%.
- **Fix**: Changed InfiltrationRate.k to -48*2.7*0.5/3600 for 0.5 ACH at site altitude and updated res.m_flow_nominal to 0.018 kg/s.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 36. `Buildings.ThermalZones.Detailed.Validation.BESTEST.Cases6xx.Case600FF`

- **File**: [Case600FF.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/BESTEST/Cases6xx/Case600FF.mo)
- **Summary**: Inverted exterior natural convection surface tilt on raised floor underside in Case600FF
- **Issue**: The exterior convection component conOpa on the downward-facing underside of the raised floor used Buildings.Types.Tilt.Floor instead of Buildings.Types.Tilt.Ceiling. This inverted the stable and unstable natural convection heat transfer correlations on the floor underside across Case600FF and extending BESTEST models.
- **Fix**: Set conOpa.til to Buildings.Types.Tilt.Ceiling and updated the component description.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 37. `Buildings.ThermalZones.Detailed.Validation.BESTEST.Cases6xx.Case610`

- **File**: [Case610.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/BESTEST/Cases6xx/Case610.mo)
- **Summary**: Merged south window and shortened overhang geometry in Case610
- **Issue**: Case610 modeled a single merged 6 m wide south window with 0.5 m overhang extensions on each side, giving a 7 m overhang and omitting the 1 m opaque wall pier between the two 3 m windows specified in ANSI/ASHRAE Standard 140. When morning or afternoon shadow offsets exceeded 3.5 m, direct solar beam radiation that strikes the central wall pier instead struck window glazing.
- **Fix**: Set nConExtWin=2 and split roo.datConExtWin into two 3 m by 2 m south windows with overhang extensions wL={0.5, 4.5} and wR={4.5, 0.5} under the 8 m continuous overhang.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 38. `Buildings.ThermalZones.Detailed.Validation.BESTEST.Cases6xx.Case650`

- **File**: [Case650.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/BESTEST/Cases6xx/Case650.mo)
- **Summary**: Double altitude adjustment and room depressurization during night ventilation in Case650
- **Issue**: Case650 set night-ventilation volumetric flow rate vent.table to -1409/3600 m3/s while multiplying by Denver barometric air density density.d, applying the altitude density factor twice. It also routed night-ventilation mass flow through the inherited infiltration resistance res, depressurizing the room by about 3.45 kPa at night and injecting spurious flow-work compression heat each morning when ventilation shut off.
- **Fix**: Changed vent.table from -1409/3600 to -1700/3600, updated the documentation, and configured res with m_flow_nominal=0.5, dp_nominal=1, and linearized=true.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 39. `Buildings.ThermalZones.Detailed.Validation.BESTEST.Cases6xx.Case650FF`

- **File**: [Case650FF.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/BESTEST/Cases6xx/Case650FF.mo)
- **Summary**: Double altitude adjustment and room depressurization during night ventilation in Case650FF
- **Issue**: Case650FF set night-ventilation volumetric flow rate vent.table to -1409/3600 m3/s while multiplying by Denver barometric air density density.d, applying the altitude density factor twice. Routing the night-ventilation mass flow through the inherited quadratic resistance res also depressed zone pressure by about 3.45 kPa and caused daily compression and expansion temperature spikes.
- **Fix**: Changed vent.table from -1409/3600 to -1700/3600 and configured res with m_flow_nominal=0.5, dp_nominal=1, and linearized=true.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 40. `Buildings.ThermalZones.Detailed.Validation.BESTEST.Cases6xx.Case660`

- **File**: [Case660.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/BESTEST/Cases6xx/Case660.mo)
- **Summary**: Incorrect lower heating acceptance limit heaCri.lowerLimit in Case660
- **Issue**: In Case660, heaCri.lowerLimit was set to 4.68*3.6e9 J instead of the ANSI/ASHRAE Standard 140 lower acceptance limit of 2.68*3.6e9 J, causing valid heating results around 3.6 MWh to fall below the lower bound.
- **Fix**: Changed heaCri.lowerLimit from 4.68*3.6e9 to 2.68*3.6e9.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 41. `Buildings.ThermalZones.Detailed.Validation.BESTEST.Cases9xx.Case910`

- **File**: [Case910.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/BESTEST/Cases9xx/Case910.mo)
- **Summary**: Merged south window overhang geometry and swapped cooCri limits in Case910
- **Issue**: Case910 modeled a single merged 6 m wide south window under a 7 m overhang instead of two 3 m windows separated by a 1 m wall pier under an 8 m overhang, overpredicting morning and afternoon beam solar gain. In addition, cooCri swapped the -0.86*3.6e9 J and -2*3.6e9 J cooling acceptance limits relative to all other BESTEST cases.
- **Fix**: Set nConExtWin=2 and split roo.datConExtWin into two 3 m by 2 m south windows with overhang extensions wL={0.5, 4.5} and wR={4.5, 0.5}, and swapped cooCri.lowerLimit and cooCri.upperLimit to -0.86*3.6e9 and -2*3.6e9.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 42. `Buildings.ThermalZones.Detailed.Validation.BESTEST.Cases9xx.Case940`

- **File**: [Case940.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/BESTEST/Cases9xx/Case940.mo)
- **Summary**: Missing 07:00 to 08:00 heating setpoint ramp and inverted thermostat documentation in Case940
- **Issue**: Case940 used an instantaneous step in TSetHea.table from 10 degC to 20 degC at 07:00 instead of the 07:00 to 08:00 linear ramp specified by ANSI/ASHRAE Standard 140, producing an artificial morning peak heating spike. Its info documentation also omitted the ramp and stated that heating turns on when zone temperature is above 20 degC rather than below 20 degC.
- **Fix**: Changed the third row of TSetHea.table from 7*3600 to 8*3600 for the 1-hour morning ramp and updated the thermostat description in Documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 43. `Buildings.ThermalZones.Detailed.Validation.BESTEST.Cases9xx.Case950`

- **File**: [Case950.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/BESTEST/Cases9xx/Case950.mo)
- **Summary**: Double altitude adjustment and room depressurization during night ventilation in Case950
- **Issue**: Case950 set night-ventilation volumetric flow rate vent.table to -1409/3600 m3/s while multiplying by Denver barometric air density density.d, applying the altitude density factor twice, and drove the combined flow through the small infiltration resistance res.
- **Fix**: Changed vent.table from -1409/3600 to -1700/3600, updated the documentation, and configured res with m_flow_nominal=0.5, dp_nominal=1, and linearized=true.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 44. `Buildings.ThermalZones.Detailed.Validation.BESTEST.Cases9xx.Case950FF`

- **File**: [Case950FF.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/BESTEST/Cases9xx/Case950FF.mo)
- **Summary**: Double altitude adjustment and room depressurization during night ventilation in Case950FF
- **Issue**: Case950FF set night-ventilation volumetric flow rate vent.table to -1409/3600 m3/s while multiplying by Denver barometric air density density.d, applying the altitude density factor twice, and drove the combined flow through the small infiltration resistance res.
- **Fix**: Changed vent.table from -1409/3600 to -1700/3600 and configured res with m_flow_nominal=0.5, dp_nominal=1, and linearized=true.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 45. `Buildings.ThermalZones.Detailed.Validation.BESTEST.Cases9xx.Case960`

- **File**: [Case960.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/BESTEST/Cases9xx/Case960.mo)
- **Summary**: Double altitude adjustment on sunspace infiltration and inverted floor underside tilt in Case960
- **Issue**: Case960 set sunspace infiltration InfiltrationRate1.k to 0.414 ACH while multiplying by Denver barometric air density density1.d, applying the altitude density factor twice. It also configured the sunspace raised-floor underside convection component conOpa1 with Buildings.Types.Tilt.Floor instead of Buildings.Types.Tilt.Ceiling, inverting upward and downward natural convection correlations.
- **Fix**: Changed InfiltrationRate1.k to -16*2.7*0.5/3600 for 0.5 ACH at site altitude and set conOpa1.til to Buildings.Types.Tilt.Ceiling.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 46. `Buildings.ThermalZones.Detailed.Validation.BESTEST.Data.ExteriorWallCase680`

- **File**: [ExteriorWallCase680.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/BESTEST/Data/ExteriorWallCase680.mo)
- **Summary**: Wrong specific heat capacity and density for fiberglass quilt insulation in ExteriorWallCase680
- **Issue**: Low-mass ExteriorWallCase680 assigned c=1400 J/(kg.K) and d=10 kg/m3 from high-mass foam insulation to the 0.25 m fiberglass quilt insulation layer instead of the BESTEST fiberglass quilt properties c=840 J/(kg.K) and d=12 kg/m3, inflating the insulation volumetric heat capacity by 38.9%.
- **Fix**: Changed c=1400 and d=10 to c=840 and d=12 in material[2] of ExteriorWallCase680.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 47. `Buildings.ThermalZones.Detailed.Validation.BESTEST.UsersGuide`

- **File**: [UsersGuide.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/BESTEST/UsersGuide.mo)
- **Summary**: Inverted Case910 cooling acceptance limits and corrupted Case960 entries in UsersGuide
- **Issue**: In UsersGuide, the annual cooling load validation table listed Lower limit = 2.00 MWh and Upper limit = 0.86 MWh for Case910, inverting the acceptance bounds. In addition, unsimulated BSIMAC N/A entries for Case960 were rendered as 0.0 or 0.000, and the TRNSYS peak heating hour 09-Feb:6 for Case960 was truncated to 09-Feb:.
- **Fix**: Swapped the Case910 cooling acceptance limits to 0.86 and 2.00 MWh, replaced the six unsimulated BSIMAC zero entries for Case960 with N/A, and restored 09-Feb:6 for Case960.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 48. `Buildings.ThermalZones.Detailed.Validation.BaseClasses.SingleZoneFloor`

- **File**: [SingleZoneFloor.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/BaseClasses/SingleZoneFloor.mo)
- **Summary**: Halved internal heat gain and shading vector dimension mismatch in SingleZoneFloor
- **Issue**: The single-zone floor model represents the same floor as Buildings.Examples.VAVReheat.BaseClasses.Floor. However, gai.K was set to 10*[0.4, 0.4, 0.2] instead of 20*[0.4, 0.4, 0.2], halving the internal heat gains. In addition, replicator had nout=1 while flo has nConExtWin=4, causing a vector dimension mismatch whenever window shading is enabled.
- **Fix**: Changed gai.K to 20*[0.4, 0.4, 0.2] to match the five-zone floor model and set replicator.nout to 4 to match flo.nConExtWin.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 49. `Buildings.ThermalZones.Detailed.Validation.SingleZoneFloorWithHeating`

- **File**: [SingleZoneFloorWithHeating.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/Detailed/Validation/SingleZoneFloorWithHeating.mo)
- **Summary**: Inconsistent south-zone nominal mass flow rate in SingleZoneFloorWithHeating
- **Issue**: The validation model compares heating energy between a single-zone floor and a five-zone floor with identical total nominal mass flow rates. Five of the six heater instances used 3 air changes per hour, whereas heaAndConSou used 6 air changes per hour. This mismatch increased the five-zone mass flow rate by 0.569 kg/s and added 193.5 W of unmeasured fan heat relative to the single-zone model.
- **Fix**: Changed heaAndConSou.m_flow_nominal from VRooSou*6/3600*1.2 to VRooSou*3/3600*1.2 so the five-zone total nominal mass flow rate equals heaAndCon.m_flow_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 50. `Buildings.ThermalZones.EnergyPlus_24_2_0.Actuator`

- **File**: [Actuator.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Actuator.mo)
- **Summary**: Missing controlType in Actuator FMU variable name and outdated lighting controlType in documentation
- **Issue**: The Spawn adapter in Actuator constructed fmiName as variableName plus componentType and inpNames as componentType, omitting controlType. Two actuators in the same building with identical variableName and componentType but different controlType therefore collided on the same FMU variable name. In addition, the documentation example for a lighting actuator specified the obsolete controlType string Electric Power Level instead of Electricity Rate.
- **Fix**: Appended controlType to fmiName and inpNames in adapter, and updated the lighting actuator example in Documentation to use Electricity Rate.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 51. `Buildings.ThermalZones.EnergyPlus_24_2_0.BaseClasses.ThermalZoneAdapter`

- **File**: [ThermalZoneAdapter.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/BaseClasses/ThermalZoneAdapter.mo)
- **Summary**: Synchronization step mismatch and discrete algebraic loop on TAveInlet in ThermalZoneAdapter
- **Issue**: In the synchronization when-clause of ThermalZoneAdapter, exchange received pre(mInlet_flow) from the previous synchronization instant paired with TAveInlet from the current synchronization instant. When supply air flow switched on or off between synchronization steps while infiltration remained active, EnergyPlus received the previous mass flow rate at the current inlet temperature. Passing TAveInlet without pre also left a discrete algebraic loop whenever inlet conditions depended on zone outputs.
- **Fix**: Passed pre(TAveInlet) instead of TAveInlet to exchange in the synchronization when-clause so inlet flow rate and inlet temperature are evaluated at the same synchronization step and discrete algebraic loops are broken.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 52. `Buildings.ThermalZones.EnergyPlus_24_2_0.Data.RunPeriod`

- **File**: [RunPeriod.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Data/RunPeriod.mo)
- **Summary**: Modular arithmetic error in RunPeriod weekday documentation
- **Issue**: The documentation in RunPeriod stated that starting a simulation at t = 365 days with startDayOfYear equal to Sunday yields Saturday as the first simulated day. Because 365 equals 52 times 7 plus 1, advancing 365 days from Sunday shifts the day of the week forward by one day to Monday.
- **Fix**: Replaced Saturday with Monday in the t = 365 days example in Documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 53. `Buildings.ThermalZones.EnergyPlus_24_2_0.Examples.SingleFamilyHouse.ShadeControl`

- **File**: [ShadeControl.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Examples/SingleFamilyHouse/ShadeControl.mo)
- **Summary**: Swapped zone infiltration connections and hysteresis threshold mismatch in ShadeControl
- **Issue**: In ShadeControl, m_flow_nominal is ordered for West, East, and North zone volumes of 113.3 m3, 113.3 m3, and 169.9 m3, respectively. However, res1[1] was connected to zonNor and res1[3] was connected to zonEas, giving 0.20 air changes per hour in the North zone and 0.45 air changes per hour in the East zone instead of 0.30 air changes per hour. In addition, the documentation stated a lower hysteresis threshold of 23 degC whereas shaT.TLow is 295.15 K, which is 22 degC.
- **Fix**: Connected res1[1].port_b to zonWes.ports[1], res1[2].port_b to zonEas.ports[1], and res1[3].port_b to zonNor.ports[1], and updated the lower temperature threshold in Documentation to 22 degC.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 54. `Buildings.ThermalZones.EnergyPlus_24_2_0.Examples.SmallOffice.ASHRAE2006Winter_Autosizing`

- **File**: [ASHRAE2006Winter_Autosizing.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Examples/SmallOffice/ASHRAE2006Winter_Autosizing.mo)
- **Summary**: Mismatch between dry-air humidity ratio and moist-air mass fraction in ASHRAE2006Winter_Autosizing
- **Issue**: In ASHRAE2006Winter_Autosizing, hvac.wCooAirMix_nominal represents dry-air humidity ratio in kg water per kg dry air and is converted to moist-air mass fraction inside WetCoilEffectivenessNTU. However, the model assigned a moist-air mass fraction directly to hvac.wCooAirMix_nominal and then subtracted hvac.wCooAirMix_nominal from the moist-air mass fraction XCooAirSup_nominal in QCooLatAHU_flow_nominal.
- **Fix**: Added protected parameter XCooAirMix_nominal on a moist-air mass fraction basis, used XCooAirMix_nominal in QCooLatAHU_flow_nominal, and set hvac.wCooAirMix_nominal to XCooAirMix_nominal/(1 - XCooAirMix_nominal).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 55. `Buildings.ThermalZones.EnergyPlus_24_2_0.Examples.SmallOffice.BaseClasses.Floor`

- **File**: [Floor.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Examples/SmallOffice/BaseClasses/Floor.mo)
- **Summary**: Missing 1 ACH outdoor air infiltration on Attic zone in SmallOffice Floor
- **Issue**: In RefBldgSmallOfficeNew2004_Chicago.idf, the unconditioned Attic zone has constant outdoor air infiltration of 1.0 air change per hour. Because Floor instantiates att as a Modelica ThermalZone, Spawn removes the EnergyPlus infiltration object for Attic, while nPorts=0 left the attic completely sealed in Modelica.
- **Fix**: Set att.nPorts to 2 and added protected components bouAtt, outAtt, and resAtt connected to weaBus and att.ports to supply 1.0 air change per hour of outdoor air to the attic.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 56. `Buildings.ThermalZones.EnergyPlus_24_2_0.Examples.SmallOffice.Guideline36Winter_Autosizing`

- **File**: [Guideline36Winter_Autosizing.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Examples/SmallOffice/Guideline36Winter_Autosizing.mo)
- **Summary**: Mismatch between dry-air humidity ratio and moist-air mass fraction in Guideline36Winter_Autosizing
- **Issue**: In Guideline36Winter_Autosizing, hvac.wCooAirMix_nominal expects dry-air humidity ratio in kg water per kg dry air, whereas the model assigned a moist-air mass fraction to hvac.wCooAirMix_nominal and subtracted hvac.wCooAirMix_nominal from XCooAirSup_nominal in QCooLatAHU_flow_nominal.
- **Fix**: Added protected parameter XCooAirMix_nominal on a moist-air mass fraction basis, used XCooAirMix_nominal in QCooLatAHU_flow_nominal, and set hvac.wCooAirMix_nominal to XCooAirMix_nominal/(1 - XCooAirMix_nominal).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 57. `Buildings.ThermalZones.EnergyPlus_24_2_0.Examples.SmallOffice.Guideline36Winter_Autosizing`

- **File**: [Guideline36Winter_Autosizing.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Examples/SmallOffice/Guideline36Winter_Autosizing.mo)
- **Summary**: Unpropagated autosized outdoor air flow rates in Guideline36Winter_Autosizing
- **Issue**: Guideline36Winter_Autosizing passed autosized system outdoor air flow only to hvac.Vot_flow_nominal, which is unused in Buildings.Examples.VAVReheat.BaseClasses.Guideline36. Instead, Guideline36 parameterizes conAHU and conVAV from Vou_flow_nominal, ratOAFlo_A, ratOAFlo_P, and VZonOA_flow_nominal. In addition, VZonOA_flow_nominal used sizHea.mOut_flow rather than the maximum of cooling and heating design outdoor air flow rates.
- **Fix**: Set hvac.Vou_flow_nominal, hvac.ratOAFlo_A, and hvac.ratOAFlo_P from the autosized system outdoor air flow rate and set hvac.VZonOA_flow_nominal from the maximum of cooling and heating zone design outdoor air flow rates using typed nominal air density rhoAir.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 58. `Buildings.ThermalZones.EnergyPlus_24_2_0.Examples.SmallOffice.IdealHeatingCoolingWinter_Autosizing`

- **File**: [IdealHeatingCoolingWinter_Autosizing.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Examples/SmallOffice/IdealHeatingCoolingWinter_Autosizing.mo)
- **Summary**: Inverted heating controller action for zero-capacity zone in IdealHeatingCoolingWinter_Autosizing
- **Issue**: In IdealHeatingCoolingWinter_Autosizing, the core zone belongs to an HVAC system with autosizeHVAC=false, which returns QSen_flow=0 W. Because BaseClasses.IdealHeaterCooler sets conPID.reverseActing to Q_flow_nominal > 0, zero heating capacity flipped hea[5].conPID.reverseActing to false and caused the core heater controller to act as a cooling controller saturated at y=1.
- **Fix**: Explicitly set conPID(reverseActing=fill(false, 5)) on coo and conPID(reverseActing=fill(true, 5)) on hea while preserving the documented autosizeHVAC=false test configuration for the core zone.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 59. `Buildings.ThermalZones.EnergyPlus_24_2_0.OpaqueConstruction` (**Doubt**)

- **File**: [OpaqueConstruction.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/OpaqueConstruction.mo)
- **Summary**: Incorrect ground boundary heat transfer specification in OpaqueConstruction documentation
- **Issue**: The documentation in OpaqueConstruction stated that if the back-side surface is above ground, EnergyPlus returns the heat flow rate from the ground. In Spawn, buildingSurfaceDetailed disables internal conduction and returns only convective, radiative, and solar boundary fluxes, so an EnergyPlus surface with Outside Boundary Condition set to Ground returns zero back-side heat flow rate.
- **Fix**: Updated Documentation to state that EnergyPlus surfaces with Outside Boundary Condition set to Ground return heaPorBac.Q_flow = 0 and that ground-coupled surfaces should use ZoneSurface with a Modelica ground heat transfer model.
- **Verification**: **Doubt**. Changing the physical coupling for Ground boundaries to impose the EnergyPlus ground temperature would require modifying the external Spawn C++ interface and changing the heat port causality of OpaqueConstruction, so only the erroneous physical specification in Documentation was corrected in the Modelica file.

## 60. `Buildings.ThermalZones.EnergyPlus_24_2_0.Schedule`

- **File**: [Schedule.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Schedule.mo)
- **Summary**: Missing moist-air to dry-air humidity conversion in Schedule
- **Issue**: When unit equals Types.Units.HumidityAbsolute, Schedule receives the water vapor mass fraction per total mass of moist air, whereas EnergyPlus schedules expect humidity ratio per unit mass of dry air. Because FMI 2.0 unit conversions in SpawnUtil.c are affine, passing u directly omitted the nonlinear conversion u/(1 - u).
- **Fix**: Added a domain assertion checking u < 1 and converted the value sent to BaseClasses.exchange using u/(1 - u) when unit equals Types.Units.HumidityAbsolute.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 61. `Buildings.ThermalZones.EnergyPlus_24_2_0.Schedule`

- **File**: [Schedule.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Schedule.mo)
- **Summary**: Schedule output y returns next event time instead of schedule value
- **Issue**: The public output Schedule.y is documented as the value written to EnergyPlus, yet it was assigned yEP[1]. Because Schedule sets nOut equal to 0 and nDer equal to 0, SpawnObjectExchange.c populates yEP[1] with the next EnergyPlus event timestamp in seconds rather than the input value u.
- **Fix**: Added a protected non-inlined function passthrough that takes u and yEP[1] and returns u. This outputs the written schedule value u on y while preserving the incidence dependency on yEP[1] required for block sorting with dependent OutputVariable instances.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 62. `Buildings.ThermalZones.EnergyPlus_24_2_0.SystemSizing`

- **File**: [SystemSizing.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/SystemSizing.mo)
- **Summary**: Missing dry-air to total-air humidity conversion in SystemSizing
- **Issue**: BaseClasses.Sizing defines XOut as outdoor humidity mass fraction per total air mass, whereas EnergyPlus reports XOutCoo and XOutHea per unit mass of dry air. SystemSizing assigned the dry-air humidity ratios from getParameters directly to sizCoo.XOut and sizHea.XOut without converting to total-air mass fraction.
- **Fix**: Introduced protected parameters XOutCoo and XOutHea to receive the EnergyPlus dry-air humidity ratios and added initial equations computing sizCoo.XOut = XOutCoo/(1 + XOutCoo) and sizHea.XOut = XOutHea/(1 + XOutHea).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 63. `Buildings.ThermalZones.EnergyPlus_24_2_0.ThermalZone`

- **File**: [ThermalZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/ThermalZone.mo)
- **Summary**: Missing air density factor in occupant CO2 generation rate
- **Issue**: The occupant CO2 generation gain CTot_flow.k2 multiplied the volumetric generation rate per unit metabolic heat gain 3.82e-8 m3/J by the molar mass ratio MM_CO2/MM_Air, omitting air density rhoAir. This left CTot_flow.k2*QPeo_flow with units of volume flow rate m3/s instead of mass flow rate kg/s and underpredicted CO2 mass emission by a factor of rhoAir.
- **Fix**: Introduced typed constant volCO2PerMet with unit m3/J and multiplied CTot_flow.k2 by rhoAir with unit attribute kg/J so occupant CO2 inflow has units of kg/s.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 64. `Buildings.ThermalZones.EnergyPlus_24_2_0.ThermalZone`

- **File**: [ThermalZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/ThermalZone.mo)
- **Summary**: Missing density in m_flow_nominal and single-component medium incompatibilities in ThermalZone
- **Issue**: In ThermalZone, protected parameter m_flow_nominal omitted rhoAir and lacked a frequency unit on the air change rate, h_fg called Medium.enthalpyOfCondensingGas which is absent on PartialMedium, and direct indexing vol.XiOut[1] and vol.mXiOut[1] failed when Medium.nXi equals zero.
- **Fix**: Multiplied m_flow_nominal by rhoAir and typed constant airChaRat_nominal, evaluated h_fg via Buildings.Media.Air.enthalpyOfCondensingGas, and extracted water vapor mass fraction and mass using a species-indicator dot product s*vol.XiOut and s*vol.mXiOut.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 65. `Buildings.ThermalZones.EnergyPlus_24_2_0.ThermalZone`

- **File**: [ThermalZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/ThermalZone.mo)
- **Summary**: Occupant CO2 emissions discarded when use_C_flow is false
- **Issue**: In ThermalZone, vol.use_C_flow, QPeaRep, and CTot_flow were conditioned on use_C_flow instead of Medium.nC > 0. When Medium declared CO2 as a trace substance and use_C_flow remained at its default false, all CO2 emitted by EnergyPlus occupants through fmuZon.QPeo_flow was omitted from the zone species balance.
- **Fix**: Enabled vol.use_C_flow, QPeaRep, and CTot_flow whenever Medium.nC > 0 and connected a conditional zero constant source CZero_flow to CTot_flow.u1 when use_C_flow is false and Medium.nC > 0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 66. `Buildings.ThermalZones.EnergyPlus_24_2_0.ThermalZone`

- **File**: [ThermalZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/ThermalZone.mo)
- **Summary**: Wrong input port assigned power unit on CTot_flow in ThermalZone
- **Issue**: CTot_flow declared final unit W on input u1, which is connected to the trace-substance mass flow input C_flow, rather than on input u2, which is connected to occupant metabolic heat gain fmuZon.QPeo_flow.
- **Fix**: Moved the final unit W attribute from CTot_flow.u1 to CTot_flow.u2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 67. `Buildings.ThermalZones.EnergyPlus_24_2_0.Validation.SurfaceComparison.BaseClasses.ExteriorWall`

- **File**: [ExteriorWall.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Validation/SurfaceComparison/BaseClasses/ExteriorWall.mo)
- **Summary**: Unpropagated initialization parameters, duplicate layers declaration, and inaccurate documentation in ExteriorWall
- **Issue**: ExteriorWall extended PartialConstruction, redeclared layers without redeclare, failed to propagate steadyStateInitial, T_a_start, and T_b_start to MultiLayer walCon, and contained inaccurate documentation stating that extSurHea reads exterior surface temperature rather than outside face conduction heat transfer rate.
- **Fix**: Removed the duplicate layers declaration inherited from PartialConstruction, propagated steadyStateInitial, T_a_start, and T_b_start to walCon, and updated the documentation to describe the outside face conduction boundary condition accurately while preserving all public components.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 68. `Buildings.ThermalZones.EnergyPlus_24_2_0.Validation.SurfaceComparison.BaseClasses.InteriorWall`

- **File**: [InteriorWall.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Validation/SurfaceComparison/BaseClasses/InteriorWall.mo)
- **Summary**: Unpropagated initialization parameters and duplicate layers declaration in InteriorWall
- **Issue**: InteriorWall extended PartialConstruction, redeclared layers without redeclare, and failed to propagate steadyStateInitial, T_a_start, and T_b_start to MultiLayer walCon.
- **Fix**: Removed the duplicate layers declaration inherited from PartialConstruction and propagated steadyStateInitial, T_a_start, and T_b_start to walCon.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 69. `Buildings.ThermalZones.EnergyPlus_24_2_0.Validation.SurfaceComparison.BaseClasses.ReferenceSurfaces`

- **File**: [ReferenceSurfaces.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Validation/SurfaceComparison/BaseClasses/ReferenceSurfaces.mo)
- **Summary**: Wrong EnergyPlus zone key for garage air temperature in ReferenceSurfaces
- **Issue**: OutputVariable TGarAir, which represents the garage air temperature for validating replaced garage walls, queried EnergyPlus key LIVING ZONE instead of GARAGE ZONE.
- **Fix**: Changed TGarAir.key from LIVING ZONE to GARAGE ZONE.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 70. `Buildings.ThermalZones.EnergyPlus_24_2_0.Validation.SurfaceComparison.BaseClasses.ZoneSurfaces`

- **File**: [ZoneSurfaces.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Validation/SurfaceComparison/BaseClasses/ZoneSurfaces.mo)
- **Summary**: Interior wall insulation thickness mismatch in ZoneSurfaces
- **Issue**: In ZoneSurfaces, the interior wall insulation layer ins used thickness x = 0.09 m corresponding to R-11 material IN02 rather than x = 0.2458 m corresponding to R-30 material IN05 used by INTERIORWall in SingleFamilyHouse_TwoSpeed_ZoneAirBalance.idf. This made the interior wall conductance 2.61 times larger than in the reference EnergyPlus model.
- **Fix**: Updated ins.x from 0.09 to 0.2458 and updated its description to Mineral Wool/Fiber Batt R-30.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 71. `Buildings.ThermalZones.EnergyPlus_24_2_0.Validation.ThermalZone.InternalGain`

- **File**: [InternalGain.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Validation/ThermalZone/InternalGain.mo)
- **Summary**: Missing air density and mismatched air change rate in InternalGain nominal flow
- **Issue**: In InternalGain.OneZoneWithGainExposed, bui.m_flow_nominal was set to bui.VRoo*10*0.3/3600, replacing air density 1.2 kg/m3 with 10 rather than replacing 0.3 air changes per hour with 10. This omitted air density and made m_flow_nominal four times smaller than bou.m_flow.
- **Fix**: Updated bui.m_flow_nominal to bui.VRoo*1.2*10/3600 to include air density while keeping a compile-time constant expression for resistance nominal scaling.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 72. `Buildings.ThermalZones.EnergyPlus_24_2_0.Validation.ThermalZone.TwoIdenticalZones`

- **File**: [TwoIdenticalZones.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/EnergyPlus_24_2_0/Validation/ThermalZone/TwoIdenticalZones.mo)
- **Summary**: Conflicting Kelvin unit attributes on Celsius and percent data columns in TwoIdenticalZones
- **Issue**: CombiTimeTable datRea declared each unit K and each displayUnit degC on columns from TwoIdenticalZones.dat that store temperatures in degC and relative humidity in percent. This caused a unit conflict with From_degC.u and assigned Kelvin units to relative humidity.
- **Fix**: Removed the erroneous Kelvin unit and displayUnit modifiers on datRea.y and specified unit 1 on relHumEnePlu.y.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 73. `Buildings.ThermalZones.ISO13790.BaseClasses.GainSurface`

- **File**: [GainSurface.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ISO13790/BaseClasses/GainSurface.mo)
- **Summary**: Untyped heat transfer coefficient literal causing unit mismatch in GainSurface
- **Issue**: In GainSurface, the ISO 13790 heat transfer coefficient 9.1 W/(m2.K) was written as an untyped literal in HWinGai/(9.1*ATot), giving that term unit W/(m2.K) instead of dimensionless 1 when subtracted from 1 - AMas/ATot.
- **Fix**: Declared protected constant Modelica.Units.SI.CoefficientOfHeatTransfer hSur = 9.1 and replaced the literal 9.1 with hSur in the surGai equation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 74. `Buildings.ThermalZones.ISO13790.BaseClasses.GlazedElements`

- **File**: [GlazedElements.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ISO13790/BaseClasses/GlazedElements.mo)
- **Summary**: Missing hemispherical diffuse solar modifier, hardcoded sky view factor, and unit mismatches in GlazedElements
- **Issue**: In GlazedElements, diffuse solar irradiation was added with unit weight instead of the hemispherical integral of the incidence-angle modifier polynomial coeFac, negative values of polynomial.y near grazing incidence were not clamped, sky view factor 0.5 was hardcoded in theRadWin regardless of surface tilt surTil, Gain parameters lacked area and heat-flux units, solRadWin lacked unit W, and the documentation omitted the sky thermal radiation loss term.
- **Fix**: Scaled diffuse irradiation in irr by the analytical hemispherical integral of coeFac, clamped polynomial.y at zero, computed the tilted sky view factor 0.5*(1 + cos(surTil[i])) in theRadWin, added consistent SI unit attributes to gains and solRadWin, and updated the documentation equations.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 75. `Buildings.ThermalZones.ISO13790.BaseClasses.OpaqueElements`

- **File**: [OpaqueElements.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ISO13790/BaseClasses/OpaqueElements.mo)
- **Summary**: Unit mismatches, hardcoded sky view factor, and documentation unit error in OpaqueElements
- **Issue**: In OpaqueElements, Gain parameters solRadOpa.k and solRadRoo.k had default unit 1 while assigned expressions of unit m2, theRadOpa hardcoded sky view factor 0.5 regardless of surTil and lacked heat-flux units, output y lacked unit W and had a window description, and the documentation stated wrong units m K/W for R_se.
- **Fix**: Added consistent SI unit attributes to solRadOpa, solRadRoo, theRadOpa, theRadRoo, facOpa, facRoo, and output y, computed the sky view factor 0.5*(1 + cos(surTil[i])) from surTil, and corrected the documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 76. `Buildings.ThermalZones.ISO13790.Validation.BESTEST.Cases6xx.Case600FF`

- **File**: [Case600FF.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ISO13790/Validation/BESTEST/Cases6xx/Case600FF.mo)
- **Summary**: Obsolete ASHRAE 140-2017 glazing solar heat gain coefficient in Case600FF
- **Issue**: Case600FF retained the ASHRAE Standard 140-2017 normal-incidence glazing solar heat gain coefficient gFac = 0.789 instead of the ASHRAE Standard 140-2020 value gFac = 0.769 used in Case600, overestimating transmitted window solar heat gains across Case600FF and its five derived free-floating validation cases.
- **Fix**: Updated zonHVAC.gFac from 0.789 to 0.769 in accordance with ASHRAE Standard 140-2020.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 77. `Buildings.ThermalZones.ISO13790.Validation.BESTEST.Cases6xx.Case620`

- **File**: [Case620.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ISO13790/Validation/BESTEST/Cases6xx/Case620.mo)
- **Summary**: Unupdated net opaque wall areas per orientation in Case620
- **Issue**: Case620 moved the 12 m2 window from the south wall to two 6 m2 windows on the east and west walls by setting AWin = {0, 6, 0, 6}, but left net opaque wall areas AWal at the Case600 values {21.6, 16.2, 9.6, 16.2}, distorting directional opaque solar heat gains on the east, south, and west walls.
- **Fix**: Updated zonHVAC.AWal in Case620 to {21.6, 10.2, 21.6, 10.2} to match the net opaque wall areas of each orientation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 78. `Buildings.ThermalZones.ISO13790.Validation.BESTEST.Cases6xx.Case630`

- **File**: [Case630.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ISO13790/Validation/BESTEST/Cases6xx/Case630.mo)
- **Summary**: Missing update of net opaque wall areas AWal in Case630
- **Issue**: Case630 extends Case600 and sets east and west window areas AWin={0, 6, 0, 6} without updating the net opaque wall areas AWal from {21.6, 16.2, 9.6, 16.2} to {21.6, 10.2, 21.6, 10.2}. Consequently, OpaqueElements scales east and west opaque solar irradiance by 16.2 m2 instead of 10.2 m2 and south opaque solar irradiance by 9.6 m2 instead of 21.6 m2.
- **Fix**: Added AWal={21.6, 10.2, 21.6, 10.2} to the zonHVAC modifier in Case630 so net opaque wall areas match the east and west window placement.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 79. `Buildings.ThermalZones.ISO13790.Validation.BESTEST.Cases9xx.Case920`

- **File**: [Case920.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ISO13790/Validation/BESTEST/Cases9xx/Case920.mo)
- **Summary**: Missing update of net opaque wall areas AWal in Case920
- **Issue**: Case920 extends Case900 and sets east and west window areas AWin={0, 6, 0, 6} without updating the net opaque wall areas AWal from {21.6, 16.2, 9.6, 16.2} to {21.6, 10.2, 21.6, 10.2}. Consequently, OpaqueElements overestimates east and west opaque solar heat gains and underestimates south opaque solar heat gains.
- **Fix**: Added AWal={21.6, 10.2, 21.6, 10.2} to the zonHVAC modifier in Case920 so net opaque wall areas match the east and west window placement.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 80. `Buildings.ThermalZones.ISO13790.Validation.BESTEST.Cases9xx.Case930`

- **File**: [Case930.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ISO13790/Validation/BESTEST/Cases9xx/Case930.mo)
- **Summary**: Missing update of net opaque wall areas AWal in Case930
- **Issue**: Case930 extends Case900 and sets east and west window areas AWin={0, 6, 0, 6} without updating the net opaque wall areas AWal from {21.6, 16.2, 9.6, 16.2} to {21.6, 10.2, 21.6, 10.2}. Consequently, OpaqueElements overestimates east and west opaque solar heat gains and underestimates south opaque solar heat gains.
- **Fix**: Added AWal={21.6, 10.2, 21.6, 10.2} to the zonHVAC modifier in Case930 so net opaque wall areas match the east and west window placement.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 81. `Buildings.ThermalZones.ISO13790.Validation.BESTEST.UsersGuide` (**Doubt**)

- **File**: [UsersGuide.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ISO13790/Validation/BESTEST/UsersGuide.mo)
- **Summary**: Swapped lower and upper annual cooling load limits for Case910 in UsersGuide
- **Issue**: In the annual cooling load validation table of UsersGuide, Case910 lists a lower limit of 2.00 MWh and an upper limit of 0.86 MWh, which inverts the acceptance interval [0.86, 2.00] MWh.
- **Fix**: Swapped the lower limit and upper limit table entries for Case910 in UsersGuide so the lower limit is 0.86 MWh and the upper limit is 2.00 MWh.
- **Verification**: **Doubt**. The external data file ASHRAE140_data.dat lies outside the allowed .mo file list and still contains the swapped limits if simulateAndPlot.py is rerun.

## 82. `Buildings.ThermalZones.ISO13790.Zone5R1C.ZoneHVAC`

- **File**: [ZoneHVAC.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ISO13790/Zone5R1C/ZoneHVAC.mo)
- **Summary**: Missing latent heat flow connection to mixing volume heat port in ZoneHVAC
- **Issue**: ZoneHVAC converts intLatGai into water vapor mass flow rate mWat_flow.y connected to vol.mWat_flow without adding the corresponding enthalpy flow rate to vol.heatPort. Because MixingVolumeMoistAir adds mWat_flow only to the species mass balance and not to the energy balance, positive intLatGai violates first-law energy conservation by -intLatGai and cools the zone air.
- **Fix**: Added a protected PrescribedHeatFlow instance conQLat_flow and connected intLatGai to conQLat_flow.Q_flow and conQLat_flow.port to vol.heatPort.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 83. `Buildings.ThermalZones.ReducedOrder.EquivalentAirTemperature.UsersGuide`

- **File**: [package.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ReducedOrder/EquivalentAirTemperature/package.mo)
- **Summary**: Inverted sign of sunblind factor in EquivalentAirTemperature UsersGuide
- **Issue**: The UsersGuide documentation in EquivalentAirTemperature states that window long-wave correction terms are multiplied by the sunblind status variable minus one, which yields -1 when the sunblind is open. PartialVDI6007 multiplies the correction term by one minus the status variable.
- **Fix**: Updated the UsersGuide description to state that the window long-wave correction terms are multiplied with one minus the status variable.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 84. `Buildings.ThermalZones.ReducedOrder.Examples.SimpleRoomFourElements`

- **File**: [SimpleRoomFourElements.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ReducedOrder/Examples/SimpleRoomFourElements.mo)
- **Summary**: Missing radiative heat transfer coefficient in outdoor window conductance in SimpleRoomFourElements
- **Issue**: SimpleRoomFourElements parameterizes eqAirTemp with withLongwave=true, hConWinOut=20 W/(m2.K), and hRad=5 W/(m2.K), which uses denominator hConWinOut + hRad = 25 W/(m2.K) in delTEqLWWin. However, hConWin sets k=20*14 instead of 25*14, omitting hRad and scaling outdoor window heat transfer by 0.8.
- **Fix**: Updated hConWin(k=20*14) to hConWin(k=25*14) to match hConWinOut + hRad in eqAirTemp.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 85. `Buildings.ThermalZones.ReducedOrder.Examples.SimpleRoomOneElement`

- **File**: [SimpleRoomOneElement.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ReducedOrder/Examples/SimpleRoomOneElement.mo)
- **Summary**: Missing radiative heat transfer coefficient in outdoor window conductance in SimpleRoomOneElement
- **Issue**: SimpleRoomOneElement parameterizes eqAirTemp with withLongwave=true, hConWinOut=20 W/(m2.K), and hRad=5 W/(m2.K), which uses denominator hConWinOut + hRad = 25 W/(m2.K) in delTEqLWWin. However, hConWin sets k=20*14 instead of 25*14, omitting hRad and scaling outdoor window heat transfer by 0.8.
- **Fix**: Updated hConWin(k=20*14) to hConWin(k=25*14) to match hConWinOut + hRad in eqAirTemp.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 86. `Buildings.ThermalZones.ReducedOrder.Examples.SimpleRoomThreeElements`

- **File**: [SimpleRoomThreeElements.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ReducedOrder/Examples/SimpleRoomThreeElements.mo)
- **Summary**: Missing radiative heat transfer coefficient in outdoor window conductance in SimpleRoomThreeElements
- **Issue**: SimpleRoomThreeElements parameterizes eqAirTemp with withLongwave=true, hConWinOut=20 W/(m2.K), and hRad=5 W/(m2.K), which uses denominator hConWinOut + hRad = 25 W/(m2.K) in delTEqLWWin. However, hConWin sets k=20*14 instead of 25*14, omitting hRad and scaling outdoor window heat transfer by 0.8.
- **Fix**: Updated hConWin(k=20*14) to hConWin(k=25*14) to match hConWinOut + hRad in eqAirTemp.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 87. `Buildings.ThermalZones.ReducedOrder.Examples.SimpleRoomTwoElements`

- **File**: [SimpleRoomTwoElements.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ReducedOrder/Examples/SimpleRoomTwoElements.mo)
- **Summary**: Missing radiative heat transfer coefficient in outdoor window conductance in SimpleRoomTwoElements
- **Issue**: SimpleRoomTwoElements parameterizes eqAirTemp with withLongwave=true, hConWinOut=20 W/(m2.K), and hRad=5 W/(m2.K), which uses denominator hConWinOut + hRad = 25 W/(m2.K) in delTEqLWWin. However, hConWin sets k=20*14 instead of 25*14, omitting hRad and scaling outdoor window heat transfer by 0.8.
- **Fix**: Updated hConWin(k=20*14) to hConWin(k=25*14) to match hConWinOut + hRad in eqAirTemp.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 88. `Buildings.ThermalZones.ReducedOrder.RC.BaseClasses.splitFacVal`

- **File**: [splitFacVal.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ReducedOrder/RC/BaseClasses/splitFacVal.mo)
- **Summary**: Division by zero in splitFacVal for single-facade zones
- **Issue**: splitFacVal divides by ATot - AWall - AWin[k], which equals zero whenever all non-zero zone surfaces lie on a single orientation k, such as in RC.OneElement with nOrientations=1 or a single exterior facade. This causes a 0/0 division by zero during parameter evaluation.
- **Fix**: Guarded the denominator against a small area threshold ASma = Modelica.Constants.small and fell back to area-weighted factors A/ATot when ATot - AWall - AWin[k] <= ASma so each column remains finite and sums to one.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 89. `Buildings.ThermalZones.ReducedOrder.RC.FourElements`

- **File**: [FourElements.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ReducedOrder/RC/FourElements.mo)
- **Summary**: Disconnection of roof-to-floor radiative conductor when ATotExt is zero in FourElements
- **Issue**: In FourElements, resRoofFloor is enabled when ARoof > 0 and AFloor > 0, but resRoofFloor.port_b is connected to resExtWallFloor.port_b, which is conditionally removed whenever ATotExt == 0. When ATotExt == 0 with ARoof > 0 and AFloor > 0, resRoofFloor.port_b is left unconnected and roof-to-floor radiative heat transfer is eliminated.
- **Fix**: Connected resRoofFloor.port_b directly to floorRC.port_a instead of resExtWallFloor.port_b.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 90. `Buildings.ThermalZones.ReducedOrder.RC.OneElement`

- **File**: [OneElement.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ReducedOrder/RC/OneElement.mo)
- **Summary**: Mismatched conditional enable expressions for moisture balance components in OneElement
- **Issue**: In OneElement, volMoiAir is conditioned on VAir > 0 and use_moisture_balance, whereas QLat_flow, mWat_flow, and conQLat_flow are conditioned on use_moisture_balance and ATot > 0. When use_moisture_balance is true and either VAir == 0 with ATot > 0 or VAir > 0 with ATot == 0, the mismatched conditions leave unconnected mandatory inputs or heat ports and make the model structurally singular.
- **Fix**: Changed the conditional expression on QLat_flow, mWat_flow, and conQLat_flow to use_moisture_balance and VAir > 0 to match volMoiAir while preserving identical behavior for all previously compilable configurations.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 91. `Buildings.ThermalZones.ReducedOrder.RC.ThreeElements`

- **File**: [ThreeElements.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ReducedOrder/RC/ThreeElements.mo)
- **Summary**: Conditional disconnection of floor-to-window radiative heat conductor when ATotExt is zero
- **Issue**: The floor-to-window radiative conductor resFloorWin had its port_b connected to resExtWallFloor.port_b instead of floorRC.port_a. Because resExtWallFloor is conditionally enabled only when ATotExt > 0 and AFloor > 0, setting ATotExt to zero removed resExtWallFloor and all connections referencing it. This left resFloorWin.port_b unconnected with zero heat flow and disabled radiative heat exchange between the floor plate and the windows.
- **Fix**: Connected resFloorWin.port_b directly to floorRC.port_a instead of resExtWallFloor.port_b so floor-to-window radiative heat transfer remains connected whenever ATotWin > 0 and AFloor > 0. Added a revision note to the model documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 92. `Buildings.ThermalZones.ReducedOrder.SolarGain.CorrectionGDoublePane`

- **File**: [CorrectionGDoublePane.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/ThermalZones/ReducedOrder/SolarGain/CorrectionGDoublePane.mo)
- **Summary**: Unclamped incidence angle, division-by-zero singularities, and wrong bounds in double-pane solar gain correction
- **Issue**: The incidence angle input inc[i] spans [0, pi] rad when connected from solar geometry models, whereas the sixth-order VDI 6007-3 polynomial for Ta_dir[i] is valid only on [0, 90] deg and evaluates to negative values above 89.815 deg. This produced negative transmittance, three division-by-zero singularities in XN2_dir[i], 1 - (rho_11_dir[i]*Tai_dir[i])^2, and 2 - rho_T1_dir[i], and bound violations on [0, 1] optical variables. In addition, the 10^(-20) term in 1 + 10^(-20) - rho_1_dir[i]^2 underflowed in IEEE-754 double precision, and the dimensionless correction ratios CorG_diff, CorG_gr, and CorG_dir were typed as TransmissionCoefficient with max=1 even though CorG_dir exceeds 1 at normal incidence for UWin below 2.83 W/(m2.K).
- **Fix**: Introduced protected variable incCla clamped to [0, Modelica.Constants.pi/2] for the direct-beam optical equations, clamped Ta_dir to [0, 1], guarded a1_dir against negative rounding, and replaced the underflowing 10^(-20) offset in XN2_dir with (1 - rho_1_dir[i]^2) + 10*Modelica.Constants.eps. Changed protected quantities XN2_diff, XN2_dir, CorG_diff, CorG_gr, and CorG_dir to dimensionless Real declarations with min=0, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

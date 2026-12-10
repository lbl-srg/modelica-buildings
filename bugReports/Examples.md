# Physics and Mathematics Bug Report for `Buildings.Examples`

This report documents 42 physics, mathematics, dimensional, and control issues identified and corrected across 36 Modelica files in `Buildings.Examples`. Independent verification was performed using separate LLM models (`pro` and `flash`) alongside OpenModelica `checkModel` validation.

## 1. `Buildings.Examples.ChillerPlant.DataCenter.BaseClasses.Controls.ChillerSwitch`

- **File**: [ChillerSwitch.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ChillerPlant/DataCenter/BaseClasses/Controls/ChillerSwitch.mo)
- **Summary**: Temperature deadband deaBan declared as absolute temperature instead of temperature difference
- **Issue**: Parameter deaBan represents a temperature deadband around zero Kelvin for chiller hysteresis control. It was declared as Modelica.Units.SI.Temperature with displayUnit="degC" instead of Modelica.Units.SI.TemperatureDifference.
- **Fix**: Changed parameter deaBan to Modelica.Units.SI.TemperatureDifference deaBan(min=0) and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 2. `Buildings.Examples.ChillerPlant.DataCenter.BaseClasses.Controls.Examples.ChillerSwitch`

- **File**: [ChillerSwitch.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ChillerPlant/DataCenter/BaseClasses/Controls/Examples/ChillerSwitch.mo)
- **Summary**: Missing Kelvin offset on Celsius sine-wave inputs in Examples.ChillerSwitch
- **Issue**: Sine sources TSet and CHWST generated signals with offsets of 12 and 15 without adding 273.15, passing values of 4 K to 20 K into Kelvin ThermodynamicTemperature inputs.
- **Fix**: Added 273.15 to the offset parameters of TSet and CHWST so the test signals are in Kelvin, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 3. `Buildings.Examples.ChillerPlant.DataCenter.BaseClasses.Controls.LinearPiecewiseTwo`

- **File**: [LinearPiecewiseTwo.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ChillerPlant/DataCenter/BaseClasses/Controls/LinearPiecewiseTwo.mo)
- **Summary**: Missing x0 offset in piecewise linear interpolation documentation formula
- **Issue**: The documentation formula for y1 on the first interval [x0, x1] omitted the -x0 shift and wrote u*(y11 - y10)/(x1 - x0), which contradicts the linear table interpolation for nonzero x0.
- **Fix**: Updated the documentation formula on [x0, x1] to y10 + (u - x0)*(y11 - y10)/(x1 - x0) and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 4. `Buildings.Examples.ChillerPlant.DataCenter.BaseClasses.Controls.TrimAndRespond`

- **File**: [TrimAndRespond.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ChillerPlant/DataCenter/BaseClasses/Controls/TrimAndRespond.mo)
- **Summary**: Unpropagated trigger threshold uTri and sign error in TrimAndRespond documentation
- **Issue**: TrimAndRespond declared parameter uTri as the request trigger threshold, but incY hardcoded threshold=0. Non-negative inputs below uTri triggered requests at every sample and ramped y to 1.0. In addition, the documentation subtracted negative parameter yDec, producing a sign error.
- **Fix**: Set incY(threshold=uTri), updated the documentation to use samplePeriod, uTri, y + yInc, and y + yDec, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 5. `Buildings.Examples.ChillerPlant.DataCenter.BaseClasses.Controls.WSEControl` (**Doubt**)

- **File**: [WSEControl.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ChillerPlant/DataCenter/BaseClasses/Controls/WSEControl.mo)
- **Summary**: Missing Kelvin offset in 0.9*TWetBul waterside economizer threshold and wrong quantity on towTApp
- **Issue**: Transition T1 multiplied Kelvin input TWetBul directly by 0.9 in wseCHWST > 0.9*TWetBul + towTApp + dTW. Applying the 0.9 factor in Kelvin rather than degrees Celsius shifted the threshold down by 27.315 K and kept T1.condition permanently true under realistic weather conditions. Input towTApp also used ThermodynamicTemperature instead of TemperatureDifference.
- **Fix**: Updated T1.condition to wseCHWST > 273.15 + 0.9*(TWetBul - 273.15) + towTApp + dTW, changed towTApp attributes to quantity="TemperatureDifference" and displayUnit="K", updated the documentation formula, and added a revision note.
- **Verification**: **Doubt**. Test model Controls.Examples.WSEControl (outside the allowed file list for this slice) uses a 300 s pulse period on wseCHWST, which is shorter than T1.waitTime = 1200 s and previously transitioned only because T1.condition was stuck true.

## 6. `Buildings.Examples.ChillerPlant.DataCenter.Renewables`

- **File**: [Renewables.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ChillerPlant/DataCenter/Renewables.mo)
- **Summary**: Inverted load power sign on dcLoad.Pow and acLoad.Pow in DataCenter.Renewables
- **Issue**: Electrical load models dcLoad and acLoad inherit from Buildings.Electrical.Interfaces.Load, which defines negative Pow as power consumption and positive Pow as power generation. Positive consumed powers PDC and PAC were wired directly to dcLoad.Pow and acLoad.Pow without negation, causing the data center loads to generate about 565 kW of electricity.
- **Fix**: Inserted protected gain blocks gainDC(final k=-1) and gainAC(final k=-1) between PDC and dcLoad.Pow and between PAC and acLoad.Pow, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 7. `Buildings.Examples.ChillerPlant.DataCenter`

- **File**: [package.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ChillerPlant/DataCenter/package.mo)
- **Summary**: Missing Kelvin offset and mismatched shutoff offset in DataCenter package documentation
- **Issue**: The DataCenter package documentation wrote the waterside economizer enable inequality as Tws > 0.9*Twet + dTt + dTw without accounting for the Kelvin offset, and stated dTwse,off = 0.6 K instead of dTOff = 1 K used in WSEControl.
- **Fix**: Updated the waterside economizer enable equation in the package documentation to Kelvin-consistent form, changed the disable offset from 0.6 K to 1 K, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 8. `Buildings.Examples.ChillerPlant.Guideline36.BaseClasses.Guideline36`

- **File**: [Guideline36.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ChillerPlant/Guideline36/BaseClasses/Guideline36.mo)
- **Summary**: Unscaled 742 kW chiller performance records mismatched with chiDesCap in Guideline36
- **Issue**: Guideline36 sized controller capacity chiDesCap = mChi_flow_nominal*dTChi*Cp (176.3 kW in ClosedLoop), whereas chillers chi1 and chi2 inherited unscaled 742 kW performance records with PLRMin = 0.19, creating a 4.2x capacity mismatch between the plant and the Guideline 36 controller.
- **Fix**: Scaled per on chi1 and chi2 with QEva_flow_nominal=-chiDesCap, mEva_flow_nominal=mChi_flow_nominal, and mCon_flow_nominal=mCon_flow_nominal, aligned chiPlaCon.chiMinCap with chi1.per.PLRMin*chiDesCap and chi2.per.PLRMin*chiDesCap, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 9. `Buildings.Examples.ChillerPlant.Guideline36.BaseClasses.PartialChillerPlant`

- **File**: [PartialChillerPlant.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ChillerPlant/Guideline36/BaseClasses/PartialChillerPlant.mo)
- **Summary**: Water pump volumetric flow curves divided by air density 1.2 instead of water density 1000
- **Issue**: All four water pumps conWatPum1, conWatPum2, chiWatPum1, and chiWatPum2 divided nominal water mass flow rates by air density 1.2 kg/m3 instead of water density 1000 kg/m3 in per.pressure.V_flow, inflating volumetric flow capacity and default motor power by a factor of 833.
- **Fix**: Replaced division by 1.2 with division by 1000 in per.pressure.V_flow of conWatPum1, conWatPum2, chiWatPum1, and chiWatPum2, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 10. `Buildings.Examples.ChillerPlant.Guideline36.BaseClasses.YorkCalc`

- **File**: [YorkCalc.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ChillerPlant/Guideline36/BaseClasses/YorkCalc.mo)
- **Summary**: Cooling tower actual fan speed yFanSpe clamped to yMin when fan is off
- **Issue**: Guideline36.BaseClasses.YorkCalc computed yFanSpe as max(y, yMin), reporting yFanSpe = yMin > 0 when y = 0 even though the base YorkCalc cooling tower switches the fan off to zero speed and zero power below yMin.
- **Fix**: Computed yFanSpe via spliceFunction(pos=y, neg=0, x=y - yMin + yMin/20, deltax=yMin/20) to match the fan off-transition of the base class, and updated the documentation and revision history.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 11. `Buildings.Examples.DualFanDualDuct.ClosedLoop`

- **File**: [ClosedLoop.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/DualFanDualDuct/ClosedLoop.mo)
- **Summary**: Inverted control action on return fan static pressure controller conFanRet
- **Issue**: Return fan controller conFanRet used the default reverseActing=true action to regulate building static pressure flo.p_rel. Because increasing return fan speed reduces building static pressure, reverse-acting control created positive feedback that depressurized the building.
- **Fix**: Set con(reverseActing=false) on conFanRet for direct-acting building static pressure control, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 12. `Buildings.Examples.DualFanDualDuct.ClosedLoop`

- **File**: [ClosedLoop.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/DualFanDualDuct/ClosedLoop.mo)
- **Summary**: Swapped nominal inlet temperatures, negative Q_flow_nominal on heaCoi, and mismatched valve flow rates
- **Issue**: Hot-deck heating coil heaCoi swapped nominal water and air inlet temperatures T_a1_nominal and T_a2_nominal, specified negative Q_flow_nominal using 45 degC air outlet temperature (giving eps_nominal = 0.994), used mWatPre_flow_nominal on valHea instead of mWatHot_flow_nominal, and hardcoded valCoo.m_flow_nominal instead of mWatCol_flow_nominal.
- **Fix**: Set Q_flow_nominal=mAirHot_flow_nominal*1006*(40 - 12), T_a1_nominal=318.15, and T_a2_nominal=285.15 on heaCoi, set valHea.m_flow_nominal=mWatHot_flow_nominal and valCoo.m_flow_nominal=mWatCol_flow_nominal, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 13. `Buildings.Examples.DualFanDualDuct.ClosedLoop`

- **File**: [ClosedLoop.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/DualFanDualDuct/ClosedLoop.mo)
- **Summary**: Swapped water and air streams and undersized negative Q_flow_nominal on preHeaCoi
- **Issue**: Preheat coil preHeaCoi assigned air to Medium1 and water to Medium2 in DryCoilEffectivenessNTU (whose HADryCoil model hardcodes stream 1 as water and stream 2 as air), computed negative Q_flow_nominal using mAirOut_flow_nominal instead of total mixed-air flow m_flow_nominal, and set nominal water inlet temperature to 323.15 K instead of souHea.T = 318.15 K.
- **Fix**: Assigned Medium1 = MediumW and Medium2 = MediumA on preHeaCoi with reconnected fluid ports, set Q_flow_nominal=m_flow_nominal*1006*(TSupCol_nominal - TMixHea_nominal), T_a1_nominal=318.15, and T_a2_nominal=TMixHea_nominal, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 14. `Buildings.Examples.DualFanDualDuct.Controls.MixedAirTemperatureSetpoint`

- **File**: [MixedAirTemperatureSetpoint.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/DualFanDualDuct/Controls/MixedAirTemperatureSetpoint.mo)
- **Summary**: Inverted economizer damper-closing temperature setpoint in MixedAirTemperatureSetpoint
- **Issue**: Constant block off ("Setpoint temperature to close damper") was set to 273.15 + 13 K, which drove direct-acting controller conTMix to 1.0 (fully open) instead of 0.0 (closed) during unoccupied, warm-up, and safety modes. The model also contained a duplicate connection between ave.y and TSetMix.u[1].
- **Fix**: Changed off(k=273.15 + 35) so direct-acting conTMix closes the outdoor air damper during unoccupied modes, removed the duplicate connection, and added documentation and a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 15. `Buildings.Examples.DualFanDualDuct.ThermalZones.SupplyBranch`

- **File**: [SupplyBranch.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/DualFanDualDuct/ThermalZones/SupplyBranch.mo)
- **Summary**: Hardcoded 3 ACH minimum zone airflow exceeding hot-deck VAV nominal capacity in SupplyBranch
- **Issue**: SupplyBranch hardcoded room controller minimum airflow con.m_flow_min = VRoo*3*1.2/3600 (3 ACH), exceeding the hot-deck VAV damper nominal flow mAirHot_flow_nominal = 0.3*m_flow_nominal (0.9 ACH in the core zone) by up to 3.33x and total AHU hot-deck capacity by 1.77x.
- **Fix**: Changed con(m_flow_min=mAirHot_flow_nominal) so minimum zone airflow scales with the zone hot-deck design flow rate, and added documentation and a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 16. `Buildings.Examples.FanCoils.FourPipe`

- **File**: [FourPipe.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/FanCoils/FourPipe.mo)
- **Summary**: North azimuth assigned to south-facing exterior facade in FanCoils.FourPipe
- **Issue**: Thermal zone class MixedAir represents a south-facing perimeter zone of the Chicago medium office building, but datConExtWin set azi={Buildings.Types.Azimuth.N} instead of Buildings.Types.Azimuth.S, eliminating south-facade direct solar gains.
- **Fix**: Changed datConExtWin.azi in MixedAir from {Buildings.Types.Azimuth.N} to {Buildings.Types.Azimuth.S} and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 17. `Buildings.Examples.HydronicHeating.TwoRoomsWithStorage.CoolingControl`

- **File**: [TwoRoomsWithStorage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/HydronicHeating/TwoRoomsWithStorage.mo)
- **Summary**: Missing low room temperature deactivation guard in CoolingControl free-cooling latch
- **Issue**: In CoolingControl, free cooling activated when TRoo > TRooFre, TOut > TOutFre, and TOut < TRoo - dT, but the elsewhen deactivation guard omitted TRoo < TRooFre - dT. Whenever outdoor air remained between 15 degC and TRoo, heat-recovery bypass stayed latched on and overcooled the rooms below the heating setpoint.
- **Fix**: Added TRoo < TRooFre - dT to the elsewhen deactivation condition in CoolingControl and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 18. `Buildings.Examples.HydronicHeating.TwoRoomsWithStorage`

- **File**: [TwoRoomsWithStorage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/HydronicHeating/TwoRoomsWithStorage.mo)
- **Summary**: Wrong SI type on temperature differences, unpropagated radiator nominal temperatures, and tank shutoff documentation mismatch
- **Issue**: Parameters dTRad_nominal and dTBoi_nominal were declared as Modelica.Units.SI.Temperature instead of Modelica.Units.SI.TemperatureDifference, radiators rad1 and rad2 hardcoded 50/40 degC nominal water temperatures instead of TSup_nominal and TRet_nominal (55/45 degC), and the documentation stated a 55 degC tank shutoff temperature instead of TSup_nominal + 5 = 60 degC.
- **Fix**: Changed dTRad_nominal and dTBoi_nominal to Modelica.Units.SI.TemperatureDifference(min=0), set T_a_nominal=TSup_nominal and T_b_nominal=TRet_nominal on rad1 and rad2, updated the documentation shutoff temperature to 60 degrees Celsius, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 19. `Buildings.Examples.ScalableBenchmarks.BuildingVAV.BaseClasses.VAVBranch`

- **File**: [VAVBranch.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ScalableBenchmarks/BuildingVAV/BaseClasses/VAVBranch.mo)
- **Summary**: Water and air streams swapped and nominal sizing inconsistent in VAVBranch reheat coil
- **Issue**: In DryCoilEffectivenessNTU, stream 1 represents the water side with flow exponent 0.85 and stream 2 represents the air side with flow exponent 0.80. Component terHea assigned air to Medium1 and water to Medium2. In addition, terHea sized UA_nominal for 82.2 degC entering water and 50 degC leaving air while souTer supplied water at 50 degC, and valHea used an inconsistent nominal water mass flow rate based on a 15 K air temperature rise.
- **Fix**: Assigned MediumW to Medium1 and MediumA to Medium2 in terHea, reconnected water to port_a1 and port_b1 and air to port_a2 and port_b2, sized terHea for 50 degC entering water and 40 degC leaving air to match souTer, and set valHea.m_flow_nominal equal to terHea.m1_flow_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 20. `Buildings.Examples.ScalableBenchmarks.BuildingVAV.Examples.OneFloor_OneZone`

- **File**: [OneFloor_OneZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ScalableBenchmarks/BuildingVAV/Examples/OneFloor_OneZone.mo)
- **Summary**: Unscaled m_flow_nominal and inactive constantHead on supply fan
- **Issue**: Supply fan fan hardcoded m_flow_nominal to 0.1 kg/s instead of the floor design airflow m_flow_nominal and set the inactive parameter constantHead to 850 Pa while leaving dp_nominal at its 500 Pa default. Consequently, the fan mixing volume, default pressure curve, regularization threshold, and input ramp rate failed to scale with nZon and dP_pre.
- **Fix**: Set m_flow_nominal equal to m_flow_nominal and dp_nominal equal to dP_pre on fan, and removed the inactive constantHead modifier.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 21. `Buildings.Examples.ScalableBenchmarks.BuildingVAV.Examples.OneFloor_OneZone` (**Doubt**)

- **File**: [OneFloor_OneZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ScalableBenchmarks/BuildingVAV/Examples/OneFloor_OneZone.mo)
- **Summary**: Water and air streams swapped in AHU heating coil hex
- **Issue**: In DryCoilEffectivenessNTU, stream 1 represents the water side and stream 2 represents the air side in HADryCoil. Component hex assigned MediumA to Medium1 and MediumW to Medium2, inverting the water-to-air convective thermal resistance ratio and part-load flow exponents.
- **Fix**: Assigned MediumW to Medium1 and MediumA to Medium2 in hex, updated nominal flow rates, temperatures, heat flow rate sign, and allowFlowReversal1 accordingly, and reconnected water to port_a1 and port_b1 and air to port_a2 and port_b2.
- **Verification**: **Doubt**. Subcomponent hex is declared in the public section of OneFloor_OneZone, so swapping Medium1 and Medium2 swaps the media on hex.port_a1 and hex.port_a2 if an external model extends OneFloor_OneZone and modifies hex directly.

## 22. `Buildings.Examples.ScalableBenchmarks.BuildingVAV.ThermalZones.MultiZone`

- **File**: [MultiZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ScalableBenchmarks/BuildingVAV/ThermalZones/MultiZone.mo)
- **Summary**: Shared nested loop bounds omit inter-zone wall and inter-floor slab heat port connections
- **Issue**: Both inter-floor heat port connections and inter-zone wall heat port connections were nested inside a single double loop over 1:nZon-1 and 1:nFlo-1. This omitted all inter-zone wall connections on floor nFlo, including all walls when nFlo equals 1, and omitted all inter-floor slab connections for zone nZon, including all floors when nZon equals 1.
- **Fix**: Split the shared nested loop into one double loop over iZon in 1:nZon and iFlo in 1:nFlo-1 for floor-to-ceiling connections and a second double loop over iZon in 1:nZon-1 and iFlo in 1:nFlo for wall-to-wall connections.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 23. `Buildings.Examples.ScalableBenchmarks.BuildingVAV.ThermalZones.ThermalZone`

- **File**: [ThermalZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ScalableBenchmarks/BuildingVAV/ThermalZones/ThermalZone.mo)
- **Summary**: Ceiling surface port connected to both heaPorCei and heaPorWal2 in ThermalZone
- **Issue**: Boundary surface port roo.surf_surBou[1] representing the ceiling was connected to both heaPorCei and heaPorWal2, leaving the interior common wall port roo.surf_surBou[2] adiabatic and thermally short-circuiting the ceiling and wall heat ports.
- **Fix**: Connected roo.surf_surBou[2] to heaPorWal2 instead of roo.surf_surBou[1].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 24. `Buildings.Examples.ScalableBenchmarks.BuildingVAV.ThermalZones.Validation.MultiZone`

- **File**: [MultiZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/ScalableBenchmarks/BuildingVAV/ThermalZones/Validation/MultiZone.mo)
- **Summary**: Validation model MultiZone sets nFlo to 1 instead of documented value 2
- **Issue**: Parameter nFlo was set to 1 while the model documentation stated that MultiZone is validated with nFlo equal to 2 and nZon equal to 6, leaving inter-floor heat conduction untested.
- **Fix**: Changed default value of parameter nFlo from 1 to 2 to match the documentation and validate inter-floor heat conduction.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 25. `Buildings.Examples.Tutorial.Boiler.System5`

- **File**: [System5.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/Tutorial/Boiler/System5.mo)
- **Summary**: Inverted direct-acting PID explanation and wrong controllerType in System5 documentation
- **Issue**: The documentation for conPIDBoi stated SimpleController.P instead of SimpleController.PI and inverted the control law for reverseActing=false by claiming that an increase in measured boiler inlet temperature decreases the valve control signal toward zero. In CDL.Reals.PID, reverseActing=false implements direct action, where y decreases toward zero when the measured temperature falls below the set point and increases toward one as the measured temperature rises above the set point.
- **Fix**: Updated the code listing in Documentation to SimpleController.PI and corrected the explanation of direct control action for reverseActing=false on conPIDBoi.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 26. `Buildings.Examples.Tutorial.CDL.Controls.SystemOnOff`

- **File**: [SystemOnOff.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/Tutorial/CDL/Controls/SystemOnOff.mo)
- **Summary**: Room temperature deadband parameter dTRoo not propagated to hysteresis block onTRoo
- **Issue**: Public parameter dTRoo specifying the room air temperature deadband was never propagated to hysteresis block onTRoo, which hardcoded uLow to -0.5 and uHigh to 0.5.
- **Fix**: Set uLow to -0.5*dTRoo and uHigh to 0.5*dTRoo in onTRoo.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 27. `Buildings.Examples.Tutorial.CDL.System3`

- **File**: [System3.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/Tutorial/CDL/System3.mo)
- **Summary**: Inverted PID control action derivation in System3 tutorial documentation
- **Issue**: The tutorial documentation in System3 derived an inverted PID control action sign, stating that mapping a positive tracking error to a negative unbounded control output requires reverse action, whereas CDL.Reals.PID and Controls.BoilerReturn use direct action with reverseActing=false.
- **Fix**: Updated Documentation in System3 to state that the boiler return controller uses direct action with reverseActing=false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 28. `Buildings.Examples.VAVCO2.BaseClasses.RoomVAV`

- **File**: [RoomVAV.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVCO2/BaseClasses/RoomVAV.mo)
- **Summary**: Damper face area parameter ADam ignored in RoomVAV damper sizing
- **Issue**: Required parameter ADam for damper face area was unused in RoomVAV because vav hardcoded dpDamper_nominal to 0.27 Pa, forcing a 1 m/s nominal face velocity, oversizing vav.A by 5.5 to 9.7 times across the suite rooms, and reducing damper authority to 0.27 percent.
- **Fix**: Computed nominal open-damper pressure drop dpDam_nominal from ADam, m_flow_nominal, and default medium density rho_default using k1=0.45, and passed dpDamper_nominal=dpDam_nominal and dpFixed_nominal=max(0, 1E2 - dpDam_nominal) to vav.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 29. `Buildings.Examples.VAVCO2.BaseClasses.Suite`

- **File**: [Suite.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVCO2/BaseClasses/Suite.mo)
- **Summary**: Inverted sign on room pressurization output dPRoo in Suite
- **Issue**: Feedback block feeBac had atmospheric pressure input p connected to u1 and room static pressure pRoo.p connected to u2, causing room pressurization output dPRoo to equal atmospheric pressure minus room pressure instead of room pressure minus atmospheric pressure.
- **Fix**: Swapped the connections on feeBac so that pRoo.p connects to feeBac.u1 and p connects to feeBac.u2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 30. `Buildings.Examples.VAVCO2.VAVSystemCTControl`

- **File**: [VAVSystemCTControl.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVCO2/VAVSystemCTControl.mo)
- **Summary**: Scaling parameters not propagated to supply and return fan curves and gains in VAVSystemCTControl
- **Issue**: Public scaling parameters scaM_flow, scaDpFanSup_nominal, and scaDpFanRet_nominal were not propagated to the fan pressure curves in fan32 and fan56 or to the fan pressure gains dp32 and dp56.
- **Fix**: Scaled per.pressure.V_flow by scaM_flow in fan32 and fan56, scaled per.pressure.dp and dp32.k by scaDpFanSup_nominal, and scaled fan56.per.pressure.dp and dp56.k by scaDpFanRet_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 31. `Buildings.Examples.VAVReheat.BaseClasses.ASHRAE2006` (**Doubt**)

- **File**: [ASHRAE2006.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVReheat/BaseClasses/ASHRAE2006.mo)
- **Summary**: Inverted freeze-stat gating causes simultaneous full heating and cooling in ASHRAE2006
- **Issue**: Freeze-stat output freSta.y was combined with modeSelector.yFan through an Or gate to enable conTSup while fan, economizer, and cooling coil hysteresis remained enabled during freeze trips. When freSta.y became true and forced the heating coil valve and pump to 100 percent, conTSup drove cooling to 100 percent, latching the chilled-water pump on for 4 hours and preventing conTSup reset upon recovery.
- **Fix**: Replaced or2 with protected logical blocks notFreSta, andFan, and andEco so that a freeze-stat trip disables conFanSup, conTSup, conEco, sysHysCoo, and sysHysHea while swiFreStaVal and swiFreStaPum command full heating coil flow, and recovery generates a rising-edge reset on conTSup and conEco.
- **Verification**: **Doubt**. Removed internal public block or2 in BaseClasses.ASHRAE2006 and stopped the supply fan and closed the outdoor air damper during freeze protection in accordance with ASHRAE 2006 Sequence VAV 2A2-21232.

## 32. `Buildings.Examples.VAVReheat.BaseClasses.Controls.DuctStaticPressureSetpoint`

- **File**: [DuctStaticPressureSetpoint.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVReheat/BaseClasses/Controls/DuctStaticPressureSetpoint.mo)
- **Summary**: Gauge pressure set points pMin and pMax declared as AbsolutePressure in DuctStaticPressureSetpoint
- **Issue**: Differential duct static pressure set point parameters pMin and pMax were declared as Modelica.Units.SI.AbsolutePressure instead of Modelica.Units.SI.PressureDifference, assigning quantity Pressure and nominal 1e5 Pa to gauge pressure difference set points.
- **Fix**: Changed the type of pMin and pMax from Modelica.Units.SI.AbsolutePressure to Modelica.Units.SI.PressureDifference and added class documentation and revision history.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 33. `Buildings.Examples.VAVReheat.BaseClasses.Controls.Economizer`

- **File**: [Economizer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVReheat/BaseClasses/Controls/Economizer.mo)
- **Summary**: Unused have_reset parameter causes economizer integrator windup and controllerType mismatches CDL enumeration
- **Issue**: Parameter have_reset was unused in Economizer because conV_flow and yOATFre instantiated CDL.Reals.PID without reset capability, causing conV_flow to wind up to 100 percent outdoor air damper opening while disabled. In addition, passing Modelica.Blocks.Types.SimpleController controllerType directly to CDL PID blocks violated Modelica enumeration type equivalence.
- **Fix**: Changed conV_flow and yOATFre to CDL.Reals.PIDWithReset with y_reset=0 and y_reset=1 respectively, wired their trigger inputs to uEna when have_reset is true and to false otherwise, and converted controllerType to Buildings.Controls.OBC.CDL.Types.SimpleController via a protected parameter to preserve public interface compatibility.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 34. `Buildings.Examples.VAVReheat.BaseClasses.Controls.Examples.SystemHysteresis`

- **File**: [SystemHysteresis.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVReheat/BaseClasses/Controls/Examples/SystemHysteresis.mo)
- **Summary**: Pulse width and hold duration mismatch in SystemHysteresis example model
- **Issue**: In Examples.SystemHysteresis, pul1 had a 6 s pulse width that was shorter than the 30 s spike-rejection delay in truDel, causing all pulses after initialization to be filtered out so sysHys1.yPum shut off at 14400 s while sysOn was still true. In addition, sysHys had trueHoldDuration equal to 14400 s exceeding the 3600 s pulse period, preventing the documented repeated on and off switching.
- **Fix**: Set sysHys.truFalHol1.trueHoldDuration to 900 s so sysHys exhibits repeated on and off switching, increased pul1.width to 0.6 so its 36 s pulse exceeds the 30 s delay in truDel, and updated Documentation including the instance name sysHys1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 35. `Buildings.Examples.VAVReheat.BaseClasses.Controls.FanVFD`

- **File**: [FanVFD.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVReheat/BaseClasses/Controls/FanVFD.mo)
- **Summary**: Incompatible controller enumeration type and unpropagated initial fan speed in FanVFD
- **Issue**: The block FanVFD assigned the public parameter controllerType of type Modelica.Blocks.Types.SimpleController directly to con.controllerType of type Buildings.Controls.OBC.CDL.Types.SimpleController, which violates strict Modelica enumeration type compatibility. In addition, the public parameter y_start was not propagated to con, so con initialized and reset its output to zero on every fan startup, below the minimum normalized fan speed r_N_min.
- **Fix**: Added a protected parameter conTyp that converts controllerType to Buildings.Controls.OBC.CDL.Types.SimpleController while preserving the public interface of FanVFD. Propagated min(1, max(y_start, r_N_min)) to con.xi_start and con.y_reset so the controller initializes and resets within its active operating bounds.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 36. `Buildings.Examples.VAVReheat.BaseClasses.Controls.ModeSelector`

- **File**: [ModeSelector.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVReheat/BaseClasses/Controls/ModeSelector.mo)
- **Summary**: Overlapping pre-cooling and warm-up deadbands and missing occupancy transition in ModeSelector
- **Issue**: The finite state machine ModeSelector had three control logic errors. First, pre-cooling exit transition t7 tested the coldest zone temperature TRooMin.y instead of TRooAve.y and used a threshold TRooSetCooOcc + delTRooOnOff/2 that overlapped the entry threshold TRooSetCooOcc in preCooSta, causing an immediate transition to occupied mode before occupancy. Second, warm-up entry in booleanExpression and exit in t3 had overlapping thresholds between TRooSetHeaOcc - delTRooOnOff/2 and TRooSetHeaOcc. Third, unOccNigSetBac lacked a transition to occ when occupied.y became true while TRooAve.y exceeded the warm-up threshold, which could trap the controller in night setback during occupied hours.
- **Fix**: Changed t7 to test TRooAve.y < TRooSetCooOcc or occupied.y and set the start threshold in preCooSta to TRooSetCooOcc + delTRooOnOff/2. Separated the warm-up entry threshold in booleanExpression to TRooSetHeaOcc - delTRooOnOff/2 and the exit threshold in t3 to TRooSetHeaOcc, and guarded t1 and booleanExpression with not occupied.y. Added protected transition t10 from unOccNigSetBac to occ when occupied.y becomes true.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 37. `Buildings.Examples.VAVReheat.BaseClasses.Controls.SupplyAirTemperature`

- **File**: [SupplyAirTemperature.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVReheat/BaseClasses/Controls/SupplyAirTemperature.mo)
- **Summary**: Swapped setpoint and measurement connections on PID controller in SupplyAirTemperature
- **Issue**: The block SupplyAirTemperature connected the measured supply air temperature TSup to the setpoint input con.u_s and connected the setpoint TSupSet to the measurement input con.u_m while leaving con.reverseActing=true. This inverted the internal setpoint, measurement, and diagnostic control error signals inside con.
- **Fix**: Set reverseActing=false on con and connected TSupSet to con.u_s and TSup to con.u_m so the controller inputs and control error match their physical definitions while preserving identical actuator outputs.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 38. `Buildings.Examples.VAVReheat.BaseClasses.Floor`

- **File**: [Floor.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVReheat/BaseClasses/Floor.mo)
- **Summary**: East wall width wExtEas used instead of wExtWes in west zone exterior construction
- **Issue**: In Floor, the west thermal zone wes parameterized datConExtWin with the east facade width wExtEas instead of wExtWes for both the exterior wall area A and the window width wWin. Modifying wExtWes therefore had no effect on the west facade heat transfer geometry.
- **Fix**: Replaced wExtEas with wExtWes in A and wWin of wes.datConExtWin.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 39. `Buildings.Examples.VAVReheat.BaseClasses.Guideline36`

- **File**: [Guideline36.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVReheat/BaseClasses/Guideline36.mo)
- **Summary**: Disconnected chilled-water freeze protection output and disabled coil actuators during Stage 3 freeze protection in Guideline36
- **Issue**: During ASHRAE Guideline 36 Stage 3 freeze protection, conAHU commands the supply fan off via y1SupFan=false, energizes the chilled-water pump via y1EneCHWPum=true, opens the cooling coil valve to 1, and modulates yHeaCoi to maintain coil air temperature at 27 degC until u1SofSwiRes receives a reset pulse. However, Guideline36 left conAHU.y1EneCHWPum unconnected, wired conAHU.y1SupFan directly to sysHysCoo.sysOn and sysHysHea.sysOn, and only triggered u1SofSwiRes from the mixed-air freeze stat freSta, forcing chilled-water and hot-water valves and pumps off during Stage 3 freeze protection.
- **Fix**: Connected conAHU.y1EneCHWPum through protected logic and switches to keep sysHysCoo and sysHysHea enabled, open the cooling coil valve and run the chilled-water and heating-water pumps during Stage 3 freeze protection, and generate a software reset pulse on conAHU.u1SofSwiRes after supply air temperature recovers above 4.4 degC for 3600 s.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 40. `Buildings.Examples.VAVReheat.BaseClasses.Guideline36`

- **File**: [Guideline36.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVReheat/BaseClasses/Guideline36.mo)
- **Summary**: Shared OptimalStart output wired to both cool-down and warm-up zone timers in Guideline36
- **Issue**: A single OptimalStart array optSta with computeHeating=true and computeCooling=true was connected to both zonSta.cooDowTim and zonSta.warUpTim. Whenever one zone required cool-down while another zone required warm-up, opeModSel received identical positive warm-up and cool-down durations and summed integer mode 2 and integer mode 4 into freezeProtection mode 6.
- **Fix**: Configured optSta for heating only and connected optSta.tOpt to zonSta.warUpTim. Added a protected OptimalStart array optStaCoo configured for cooling only and connected optStaCoo.tOpt to zonSta.cooDowTim.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 41. `Buildings.Examples.VAVReheat.BaseClasses.Guideline36`

- **File**: [Guideline36.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVReheat/BaseClasses/Guideline36.mo)
- **Summary**: Unpropagated samplePeriod, minimum fan speed, and design outdoor airflow parameters in Guideline36
- **Issue**: In Guideline36, the public parameter samplePeriod was not propagated to conVAV or conAHU, the minimum fan speed parameter yFanMin from PartialHVAC was not propagated to conAHU.supFanSpe_min, and conAHU hardcoded VUncDesOutAir_flow=0.644 and VDesTotOutAir_flow=1.107 instead of computing them from the PartialHVAC ventilation and airflow parameters.
- **Fix**: Propagated samplePeriod to conVAV.samplePeriod, conAHU.pSamplePeriod, and conAHU.samPerSupTem, propagated yFanMin to conAHU.supFanSpe_min, and parameterized conAHU.VUncDesOutAir_flow and conAHU.VDesTotOutAir_flow from Vou_flow_nominal and the ASHRAE 62.1 design system ventilation efficiency effVenDes.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 42. `Buildings.Examples.VAVReheat.BaseClasses.PartialHVAC`

- **File**: [PartialHVAC.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Examples/VAVReheat/BaseClasses/PartialHVAC.mo)
- **Summary**: Inverted and contradictory portFlowDirection settings on hydronic coil junctions in PartialHVAC
- **Issue**: In PartialHVAC, when allowFlowReversal=false, the return hydronic junctions splCooRet and splHeaRet set portFlowDirection_1=Entering on the return sink port and portFlowDirection_2=Leaving on the coil outlet port, which is opposite to the physical water flow direction. In addition, all four hydronic junctions splCooSup, splCooRet, splHeaSup, and splHeaRet set portFlowDirection_3=Leaving on both ends of the bypass bridges, which is mutually contradictory and fails to represent bidirectional bypass flow. This caused inStream() to evaluate default medium enthalpy instead of upstream water enthalpy when allowFlowReversal=false, violating energy conservation.
- **Fix**: Swapped portFlowDirection_1 to Leaving and portFlowDirection_2 to Entering when allowFlowReversal=false on splCooRet and splHeaRet, and set portFlowDirection_3 to Bidirectional on splCooSup, splCooRet, splHeaSup, and splHeaRet.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

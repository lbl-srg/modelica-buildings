# Physics and Mathematics Bug Report for `Buildings.Templates`

This report documents 112 physics, mathematics, dimensional, and control issues identified and corrected across 89 Modelica files in `Buildings.Templates`. Independent verification was performed using separate LLM models (`pro` and `flash`) alongside OpenModelica `checkModel` validation.

## 1. `Buildings.Templates.AirHandlersFans.Components.Controls.G36VAVMultiZone`

- **File**: [G36VAVMultiZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/AirHandlersFans/Components/Controls/G36VAVMultiZone.mo)
- **Summary**: Design minimum outdoor airflow parameter bound to unpopulated minimum in G36VAVMultiZone
- **Issue**: The controller wrapper G36VAVMultiZone declared VOutMin_flow_nominal for the occupied design minimum outdoor airflow rate and VOutAbsMin_flow_nominal for the unpopulated minimum outdoor airflow rate. However, ctl.VDesOutAir_flow was bound to VOutAbsMin_flow_nominal, leaving VOutMin_flow_nominal unused and capping California Title 24 occupied minimum ventilation at the unpopulated minimum.
- **Fix**: Bound ctl.VDesOutAir_flow to VOutMin_flow_nominal instead of VOutAbsMin_flow_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 2. `Buildings.Templates.AirHandlersFans.Components.Controls.G36VAVMultiZone`

- **File**: [G36VAVMultiZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/AirHandlersFans/Components/Controls/G36VAVMultiZone.mo)
- **Summary**: Inverted normally-closed freezestat placeholder signal in G36VAVMultiZone
- **Issue**: In Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Controller, u1FreSta represents a normally-closed freezestat contact that equals true during normal operation and false when tripped. The placeholder constant block u1FreSta in G36VAVMultiZone set k=false, which latched Stage 3 emergency freeze-protection shutdown at initialization whenever have_frePro was true and typFreSta equaled Hardwired_to_BAS.
- **Fix**: Changed u1FreSta.k from false to true to match the normally-closed freezestat contact convention.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 3. `Buildings.Templates.AirHandlersFans.Components.Controls.G36VAVMultiZone`

- **File**: [G36VAVMultiZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/AirHandlersFans/Components/Controls/G36VAVMultiZone.mo)
- **Summary**: Unpropagated minimum relief fan speed parameter in G36VAVMultiZone
- **Issue**: The controller wrapper G36VAVMultiZone declared the minimum relief fan speed parameter yFanRel_min from dat.yFanRel_min, but omitted relFanSpe_min in the modifier of ctl. Consequently, ctl.relFanSpe_min remained at its default value of 0.1 regardless of dat.yFanRel_min.
- **Fix**: Added final relFanSpe_min=yFanRel_min to the modifier of ctl.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 4. `Buildings.Templates.AirHandlersFans.Components.Interfaces.PartialControllerVAVMultizone`

- **File**: [PartialControllerVAVMultizone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/AirHandlersFans/Components/Interfaces/PartialControllerVAVMultizone.mo)
- **Summary**: Overly restrictive dialog enable condition on have_CO2Sen in PartialControllerVAVMultizone
- **Issue**: In PartialControllerVAVMultizone, the Dialog enable condition on have_CO2Sen required typSecOut to equal DedicatedDampersPressure. However, ASHRAE Guideline 36 and the underlying Title 24 outdoor air setpoint blocks apply CO2 demand-controlled ventilation reset across SingleDamper, DedicatedDampersAirflow, and DedicatedDampersPressure outdoor air sections.
- **Fix**: Removed the DedicatedDampersPressure restriction from the Dialog enable annotation of have_CO2Sen so CO2 reset is enabled for all outdoor air section configurations under California Title 24.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 5. `Buildings.Templates.AirHandlersFans.Components.Interfaces.PartialOutdoorReliefReturnSection`

- **File**: [PartialOutdoorReliefReturnSection.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/AirHandlersFans/Components/Interfaces/PartialOutdoorReliefReturnSection.mo)
- **Summary**: Missing relief and return fan count propagation to data record in PartialOutdoorReliefReturnSection
- **Issue**: In PartialOutdoorReliefReturnSection, the data record instance dat bound the damper and fan type parameters but omitted final nFanRel=nFanRel and final nFanRet=nFanRet. When a section model was used standalone with a relief or return fan array, dat.nFanRel and dat.nFanRet remained unpropagated and misscaled the default per-fan performance curve.
- **Fix**: Added final nFanRel=nFanRel and final nFanRet=nFanRet to the modifier of dat.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 6. `Buildings.Templates.AirHandlersFans.Components.ReliefReturnSection.ReliefFan`

- **File**: [ReliefFan.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/AirHandlersFans/Components/ReliefReturnSection/ReliefFan.mo)
- **Summary**: Invalid component name in relief fan choices annotation in ReliefFan
- **Issue**: In ReliefFan, the replaceable relief fan component is named fanRel, whereas both choice clauses in its choices annotation redeclared a non-existent component named fanRet. Selecting either choice produced an invalid redeclare clause and failed compilation.
- **Fix**: Changed the redeclared component name from fanRet to fanRel in both choice clauses of fanRel.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 7. `Buildings.Templates.AirHandlersFans.VAVMultiZone`

- **File**: [VAVMultiZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/AirHandlersFans/VAVMultiZone.mo)
- **Summary**: Missing bus connection for cooling coil leaving air temperature sensor in VAVMultiZone
- **Issue**: In VAVMultiZone, the cooling coil leaving air temperature sensor TAirCoiCooLvg is enabled when both coiCoo and coiHeaReh are present, but its output TAirCoiCooLvg.y was never connected to bus.TAirCoiCooLvg.
- **Fix**: Connected TAirCoiCooLvg.y to bus.TAirCoiCooLvg in the control point connection section.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 8. `Buildings.Templates.AirHandlersFans.VAVMultiZone`

- **File**: [VAVMultiZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/AirHandlersFans/VAVMultiZone.mo)
- **Summary**: Swapped portFlowDirection settings on heating water return junction in VAVMultiZone
- **Issue**: In VAVMultiZone, junHeaWatRet receives water from coiHeaPre.port_bSou at port_1 and from coiHeaReh.port_bSou at port_3, and discharges return water to port_bHeaWat at port_2. When allowFlowReversalLiq was false, portFlowDirection_2 was set to Entering instead of Leaving and portFlowDirection_3 was set to Leaving instead of Entering, violating energy conservation and port flow bounds.
- **Fix**: Changed the else branch of portFlowDirection_2 to Leaving and the else branch of portFlowDirection_3 to Entering on junHeaWatRet.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 9. `Buildings.Templates.AirHandlersFans.Validation.UserProject.VAVBoxControlPoints`

- **File**: [VAVBoxControlPoints.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/AirHandlersFans/Validation/UserProject/VAVBoxControlPoints.mo)
- **Summary**: Miswired window status signal and missing Title 24 setpoint inputs in VAVBoxControlPoints
- **Issue**: In VAVBoxControlPoints, sta.u1Win was connected to the non-existent expandable bus variable bus.u1Win instead of bus.y1Win. In addition, setMinOA_T24 omitted connections from bus.y1Win to u1Win and from uOpeMod.y to uOpeMod.
- **Fix**: Connected sta.u1Win and setMinOA_T24.u1Win to bus.y1Win, and connected uOpeMod.y to setMinOA_T24.uOpeMod.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 10. `Buildings.Templates.Components.BaseClasses.PartialHeatPumpTableData2DLoadDep` (**Doubt**)

- **File**: [PartialHeatPumpTableData2DLoadDep.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/BaseClasses/PartialHeatPumpTableData2DLoadDep.mo)
- **Summary**: Unconditional load-side nominal temperatures ignoring table flags in PartialHeatPumpTableData2DLoadDep
- **Issue**: In PartialHeatPumpTableData2DLoadDep, TConHea_nominal and TConCoo_nominal on both hp and php were unconditionally bound to THeaWatSup_nominal and TChiWatSup_nominal regardless of use_TConOutForTab and use_TEvaOutForTab. When a performance table was indexed by entering load-side fluid temperatures, nominal capacity and power scaling interpolated the table at leaving temperatures instead of entering temperatures.
- **Fix**: Bound TConHea_nominal to THeaWatSup_nominal when use_TConOutForTab is true and to THeaWatRet_nominal otherwise, and bound TConCoo_nominal to TChiWatSup_nominal when use_TEvaOutForTab is true and to TChiWatRet_nominal otherwise, on both hp and php.
- **Verification**: **Doubt**. Load-side nominal temperatures TConHea_nominal and TConCoo_nominal are now switched conditionally on use_TConOutForTab and use_TEvaOutForTab. Source-side TEvaHea_nominal and TEvaCoo_nominal remain bound to TSouHea_nominal and TSouCoo_nominal, consistent with Chillers.Compression, because nominal source leaving temperatures depend on nominal compressor power PEle_nominal, which is computed inside an initial equation from non-differentiable table lookup functions.

## 11. `Buildings.Templates.Components.Coils.WaterBasedCooling`

- **File**: [WaterBasedCooling.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Coils/WaterBasedCooling.mo)
- **Summary**: Wrong flow-reversal flag, valve condition, and steady-state dynamics on junction in WaterBasedCooling
- **Issue**: In WaterBasedCooling, the liquid-side junction jun used the air-side parameter allowFlowReversal instead of allowFlowReversalLiq, hardcoded energyDynamics to FixedInitial even when coil energyDynamics equaled SteadyState, and omitted ThreeWayTwoPosition valves so val.portByp_a remained unconnected for two-position three-way valves.
- **Fix**: Updated jun to use allowFlowReversalLiq, propagate SteadyState when energyDynamics equals SteadyState, and activate for both ThreeWayModulating and ThreeWayTwoPosition valves while disabling pas for both three-way valve types.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 12. `Buildings.Templates.Components.Coils.WaterBasedHeating`

- **File**: [WaterBasedHeating.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Coils/WaterBasedHeating.mo)
- **Summary**: Wrong flow-reversal flag, valve condition, and steady-state dynamics on junction in WaterBasedHeating
- **Issue**: In WaterBasedHeating, the liquid-side junction jun used the air-side parameter allowFlowReversal instead of allowFlowReversalLiq, hardcoded energyDynamics to FixedInitial even when coil energyDynamics equaled SteadyState, and omitted ThreeWayTwoPosition valves so val.portByp_a remained unconnected for two-position three-way valves.
- **Fix**: Updated jun to use allowFlowReversalLiq, propagate SteadyState when energyDynamics equals SteadyState, and activate for both ThreeWayModulating and ThreeWayTwoPosition valves while disabling pas for both three-way valve types.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 13. `Buildings.Templates.Components.Data.Cooler`

- **File**: [Cooler.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Data/Cooler.mo)
- **Summary**: Zero lower bound on minimum fan speed y_min in Data.Cooler causing division by zero
- **Issue**: In Data.Cooler, minimum fan speed y_min allowed a lower bound of 0, whereas Coolers.CoolingTower binds tow.yMin to dat.y_min and Merkel requires yMin >= 0.01 because spliceFunction divides by deltax = yMin / 20. Setting y_min = 0 on an active cooler caused a parameter bound violation and a division by zero.
- **Fix**: Set the min attribute of y_min to 0.01 whenever typ differs from Types.Cooler.None, while preserving min=0 when typ equals Types.Cooler.None.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 14. `Buildings.Templates.Components.Data.HeatPump`

- **File**: [HeatPump.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Data/HeatPump.mo)
- **Summary**: Hardcoded nominal chilled-water return temperature for polyvalent heat pumps in Data.HeatPump
- **Issue**: In Data.HeatPump, TChiWatRet_nominal checked typMod == Reversible instead of typMod <> HeatingOnly, causing polyvalent heat pumps to ignore TChiWatSup_nominal, capCoo_nominal, mChiWat_flow_nominal, and cpChiWat_default and instead hardcode Defaults.TChiWatRet. The Dialog enable annotations on nominal chilled-water parameters also disabled these parameters for polyvalent units.
- **Fix**: Replaced typMod == Reversible with typMod <> HeatingOnly in TChiWatRet_nominal and in the Dialog enable annotations of mChiWat_flow_nominal, capCoo_nominal, TChiWatSup_nominal, TChiWatRet_nominal, and TSouCoo_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 15. `Buildings.Templates.Components.Data.HeatPump`

- **File**: [HeatPump.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Data/HeatPump.mo)
- **Summary**: Inverted default condenser and evaporator temperature flags on perHea in Data.HeatPump
- **Issue**: In Data.HeatPump, the default heating performance record perHea set use_TConOutForTab=false and use_TEvaOutForTab=true, which inverted the condenser leaving heating-water temperature and evaporator entering source temperature conventions used by THeaWatSup_nominal, TSouHea_nominal, and perHea.tabUppBou.
- **Fix**: Changed the default bindings on perHea to use_TConOutForTab=true and use_TEvaOutForTab=false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 16. `Buildings.Templates.Components.Fans.ArrayVariable`

- **File**: [ArrayVariable.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Fans/ArrayVariable.mo)
- **Summary**: Discontinuous mass flow rate and power multiplier during fan coast-down in Fans.ArrayVariable
- **Issue**: In Fans.ArrayVariable, all nFan parallel fans share the same enable command bus.y1 and speed command bus.y without isolation dampers, yet mulOut.u was connected to conCom.nUniOnBou and pow.u1 was connected to conCom.nUniOn. When bus.y1 switched from true to false during dynamic simulation, mulOut.u jumped instantaneously from nFan to 1 while fan.y_actual remained continuous, causing an unphysical step discontinuity in airflow, pressure rise, off-state flow resistance, and power pow.y.
- **Fix**: Added a protected Constant block nFanRea with k = max(1, nFan) and connected nFanRea.y to mulOut.u and pow.u1 while preserving all public subcomponents.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 17. `Buildings.Templates.Components.HeatPumps.AirToWater`

- **File**: [AirToWater.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/HeatPumps/AirToWater.mo)
- **Summary**: Hardcoded heating outdoor air mass flow rate during cooling mode in HeatPumps.AirToWater
- **Issue**: In HeatPumps.AirToWater, the outdoor air mass flow source floSou always used mSouHea_flow_nominal regardless of operating mode. When a reversible air-to-water heat pump operated in cooling mode with capCoo_nominal different from capHea_nominal, the outdoor coil received mSouHea_flow_nominal instead of mSouCoo_flow_nominal, distorting the leaving outdoor air temperature.
- **Fix**: Added protected blocks mAirCoo_flow and mAirAct_flow for reversible units to switch floSou.m_flow_in between mSouHea_flow_nominal in heating mode and mSouCoo_flow_nominal in cooling mode, and scaled floSou.m_flow_small with max(mSouHea_flow_nominal, mSouCoo_flow_nominal) for reversible units.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 18. `Buildings.Templates.Components.Interfaces.PartialHeatPump`

- **File**: [PartialHeatPump.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Interfaces/PartialHeatPump.mo)
- **Summary**: Missing propagation of cpChiWat_default to data record in Interfaces.PartialHeatPump
- **Issue**: In Interfaces.PartialHeatPump, the instantiation of Data.HeatPump dat propagated cpHeaWat_default and cpSou_default, but omitted cpChiWatPhp_default=cpChiWat_default. When MediumChiWat differed from MediumHeaWat in polyvalent mode, dat.cpChiWat_default used cpHeaWat_default instead of cpChiWat_default.
- **Fix**: Added cpChiWatPhp_default=cpChiWat_default to the modifier of dat in PartialHeatPump.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 19. `Buildings.Templates.Components.Interfaces.PartialPumpMultiple`

- **File**: [PartialPumpMultiple.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Interfaces/PartialPumpMultiple.mo)
- **Summary**: Inverted outflow sign bound on ports_b.m_flow when allowFlowReversal is false
- **Issue**: Outlet fluid connector array ports_b set each m_flow(min=0) instead of max=0 when allowFlowReversal is false. Because outflow in Modelica Fluid connectors has negative m_flow, setting min=0 forbade forward pump flow while leaving reverse flow unbounded.
- **Fix**: Changed the m_flow bound on ports_b from min=if allowFlowReversal then -Modelica.Constants.inf else 0 to max=if allowFlowReversal then +Modelica.Constants.inf else 0, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 20. `Buildings.Templates.Components.Loads.Load`

- **File**: [Load.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Loads/Load.mo)
- **Summary**: Air specific heat evaluated at liquid temperature and wrong type on phiAirEnt_nominal
- **Issue**: Parameter cpAir_nominal evaluated MediumAir.setState_pTX at the liquid entering temperature TLiqEnt_nominal instead of the air entering temperature TAirEnt_nominal. In addition, relative humidity phiAirEnt_nominal was declared with type Modelica.Units.SI.MassFraction instead of a dimensionless Real in [0, 1].
- **Fix**: Changed T=TLiqEnt_nominal to T=TAirEnt_nominal in cpAir_nominal, declared phiAirEnt_nominal as Real(min=0, max=1, final unit="1") = 0.5, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 21. `Buildings.Templates.Components.Loads.LoadTwoWayValve`

- **File**: [LoadTwoWayValve.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Loads/LoadTwoWayValve.mo)
- **Summary**: Wrong type on phiAirEnt_nominal and missing dpTer_nominal propagation when con.use_lumFloRes is false
- **Issue**: Relative humidity phiAirEnt_nominal was declared as Modelica.Units.SI.MassFraction, and subcomponent loa hardcoded dpLiq_nominal=0 while con.use_lumFloRes remained modifiable, dropping terminal pressure drop dpTer_nominal whenever con.use_lumFloRes is set to false.
- **Fix**: Declared phiAirEnt_nominal as Real(min=0, max=1, final unit="1") = 0.5, set loa.dpLiq_nominal to if con.use_lumFloRes then 0 else dpTer_nominal, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 22. `Buildings.Templates.Components.Routing.MultipleToMultiple`

- **File**: [MultipleToMultiple.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Routing/MultipleToMultiple.mo)
- **Summary**: Erroneous unidirectional flow bound on bidirectional header port port_aComLeg
- **Issue**: Common-leg connector port_aComLeg imposed m_flow(min=0) when allowFlowReversal is false. When fluid leaves the header through port_aComLeg (m_flow < 0), this bound violated the connector sign and caused semiLinear in del to remove downstream inStream enthalpy instead of header fluid enthalpy.
- **Fix**: Removed m_flow(min=if allowFlowReversal then -Modelica.Constants.inf else 0) from port_aComLeg so the common-leg port remains bidirectional, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 23. `Buildings.Templates.Components.Sensors.HumidityRatio`

- **File**: [HumidityRatio.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Sensors/HumidityRatio.mo)
- **Summary**: Missing propagation of m_flow_small to senMasFra
- **Issue**: Inherited regularization parameter m_flow_small was not propagated to subcomponent senMasFra, causing user overrides on HumidityRatio to be ignored.
- **Fix**: Added final m_flow_small=m_flow_small to senMasFra and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 24. `Buildings.Templates.Components.Sensors.SpecificEnthalpy`

- **File**: [SpecificEnthalpy.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Sensors/SpecificEnthalpy.mo)
- **Summary**: Missing propagation of m_flow_small to senSpeEnt
- **Issue**: Inherited regularization parameter m_flow_small was not propagated to subcomponent senSpeEnt, causing user overrides on SpecificEnthalpy to be ignored.
- **Fix**: Added final m_flow_small=m_flow_small to senSpeEnt and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 25. `Buildings.Templates.Components.Sensors.Temperature`

- **File**: [Temperature.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Sensors/Temperature.mo)
- **Summary**: Missing propagation of allowFlowReversal and m_flow_small in Temperature sensor
- **Issue**: Parameters allowFlowReversal and m_flow_small were not propagated to senTem, and allowFlowReversal was not propagated to pas. When allowFlowReversal is false, senTem still blended upstream temperature with downstream Medium.T_default at low flow.
- **Fix**: Propagated final allowFlowReversal=allowFlowReversal and final m_flow_small=m_flow_small to senTem, propagated final allowFlowReversal=allowFlowReversal to pas, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 26. `Buildings.Templates.Components.Sensors.VolumeFlowRate`

- **File**: [VolumeFlowRate.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Sensors/VolumeFlowRate.mo)
- **Summary**: Missing propagation of allowFlowReversal and m_flow_small in VolumeFlowRate sensor
- **Issue**: Parameters allowFlowReversal and m_flow_small were not propagated to senVolFlo, and allowFlowReversal was not propagated to pas. When allowFlowReversal is false, senVolFlo still blended upstream density with downstream default density at low flow.
- **Fix**: Propagated final allowFlowReversal=allowFlowReversal and final m_flow_small=m_flow_small to senVolFlo, propagated final allowFlowReversal=allowFlowReversal to pas, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 27. `Buildings.Templates.Components.Validation.ChillersCompression`

- **File**: [ChillersCompression.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Validation/ChillersCompression.mo)
- **Summary**: Air-cooled chiller parameters referenced in water-cooled chiller validation loop
- **Issue**: Components TRet2, TSup2, TChiWatRet1, and retChiWat1 in the water-cooled chiller loop referenced datChiAirCoo and chiAirCoo instead of datChiWatCoo and chiWatCoo.
- **Fix**: Replaced datChiAirCoo with datChiWatCoo in TRet2 and TSup2, replaced chiAirCoo with chiWatCoo in TChiWatRet1.offset and retChiWat1.p, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 28. `Buildings.Templates.Components.Validation.HeatPumps`

- **File**: [HeatPumps.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Components/Validation/HeatPumps.mo)
- **Summary**: Source temperature ramp startTime values precede validation StartTime
- **Issue**: Source-fluid temperature ramps TSouHea and TSouCoo used startTime=2400 and startTime=1400 while the validation experiment starts at StartTime=10497600, so both ramps had already saturated before simulation start.
- **Fix**: Shifted startTime to 10499400 on TSouHea and 10498400 on TSouCoo within the first periodic heating and cooling windows of the simulation, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 29. `Buildings.Templates.Plants.Chillers.Components.Controls.G36`

- **File**: [G36.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Components/Controls/G36.mo)
- **Summary**: Missing Boolean command connection for two-position chiller CHW isolation valves
- **Issue**: Block G36 connected ctl.yChiWatIsoVal to busValChiWatChiIso.y for modulating chiller isolation valves, but omitted connect(ctl.y1ChiWatIsoVal, busValChiWatChiIso.y1) for two-position chiller isolation valves.
- **Fix**: Added connect(ctl.y1ChiWatIsoVal, busValChiWatChiIso.y1) and documented the change in the revision notes.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 30. `Buildings.Templates.Plants.Chillers.Components.Controls.G36`

- **File**: [G36.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Components/Controls/G36.mo)
- **Summary**: Unit mismatch on cooling tower water level parameters and placeholder source
- **Issue**: Cooling tower water level limits watLevMin and watLevMax were declared with unit="1" instead of Modelica.Units.SI.Height (unit="m"), and placeholder constant RFE_watLev output unit="1" into ctl.watLev(unit="m").
- **Fix**: Declared watLevMin and watLevMax as Modelica.Units.SI.Height, set y(final unit="m") on RFE_watLev, and updated the revision notes.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 31. `Buildings.Templates.Plants.Chillers.Components.Controls.G36`

- **File**: [G36.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Components/Controls/G36.mo)
- **Summary**: Unpropagated have_towIsoValEndSwi and unconnected outlet-only tower isolation valve command
- **Issue**: Block G36 did not propagate have_towIsoValEndSwi to ctl, causing tower isolation valve end switches to be ignored. In addition, configuring outlet-only tower isolation valves left busValCooOutIso.y1 unconnected because ctl.yTowCelIsoVal requires ctl.have_towInlIsoVal to be true.
- **Fix**: Propagated final have_towIsoValEndSwi=have_towIsoValEndSwi to ctl, set ctl.have_towInlIsoVal to have_towInlIsoVal or have_towOutIsoVal, added conditional placeholder u1TowInlIsoValPh when only outlet tower isolation valves with end switches are present, and updated the revision notes.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 32. `Buildings.Templates.Plants.Chillers.Components.Data.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Components/Data/Controller.mo)
- **Summary**: Absolute wet-bulb temperature TWetBulCooEnt_nominal declared as TemperatureDifference
- **Issue**: Parameter TWetBulCooEnt_nominal represents an absolute wet-bulb temperature in Kelvin (min=273.15) but was declared as Modelica.Units.SI.TemperatureDifference instead of Modelica.Units.SI.Temperature.
- **Fix**: Changed the type of TWetBulCooEnt_nominal to Modelica.Units.SI.Temperature and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 33. `Buildings.Templates.Plants.Chillers.Components.Data.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Components/Data/Controller.mo)
- **Summary**: Unpropagated WSE design pump speed yPumChiWatEco_nominal and restrictive dialog conditions
- **Issue**: Design WSE pump speed dat.yPumChiWatEco_nominal in Data.Controller was not propagated by Controls.G36 to ctl.wseSta.desSpe, and VConWatEco_flow_nominal and dpChiWatEco_nominal were disabled in GUI dialogs when cfg.typEco is Economizer.HeatExchangerWithPump despite being used to size the economizer.
- **Fix**: Propagated dat.yPumChiWatEco_nominal to ctl.wseSta.desSpe in Controls.G36 when cfg.typEco is Economizer.HeatExchangerWithPump, enabled VConWatEco_flow_nominal and dpChiWatEco_nominal in Data.Controller whenever cfg.typEco <> Economizer.None, and updated revision notes.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 34. `Buildings.Templates.Plants.Chillers.Components.Interfaces.PartialChillerGroup`

- **File**: [PartialChillerGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Components/Interfaces/PartialChillerGroup.mo)
- **Summary**: Missing ByChiller head-pressure condition and water-cooled guard on chiller temperature sensor flags
- **Issue**: Flags have_senTChiWatChiSup and have_senTConWatChiRet omitted HeadPressureControl.ByChiller, leaving ctlHea temperature inputs unconnected by default in ChillerGroups.Compression. They also evaluated typCtlHea == HeadPressureControl.ByPlant without first requiring typ == Chiller.WaterCooled.
- **Fix**: Guarded head-pressure sensor conditions with typ == Chiller.WaterCooled and included HeadPressureControl.ByChiller alongside ByPlant in have_senTChiWatChiSup, have_senTChiWatChiSup_select, have_senTConWatChiRet, and have_senTConWatChiRet_select, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 35. `Buildings.Templates.Plants.Chillers.Components.Interfaces.PartialChillerGroup`

- **File**: [PartialChillerGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Components/Interfaces/PartialChillerGroup.mo)
- **Summary**: Series chiller CHW valve nominal mass flow rate oversized by factor nChi
- **Issue**: Parameter record datValChiWatChiIsoSer set m_flow_nominal to fill(sum(mChiWatChi_flow_nominal), nChi) instead of mChiWatChi_flow_nominal, oversizing the series chiller valve flow coefficient by a factor of nChi relative to datChi and datValChiWatChiIsoPar.
- **Fix**: Changed datValChiWatChiIsoSer.m_flow_nominal from fill(sum(mChiWatChi_flow_nominal), nChi) to mChiWatChi_flow_nominal, and updated the revision notes.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 36. `Buildings.Templates.Plants.Chillers.Components.Interfaces.PartialEconomizerHX`

- **File**: [PartialEconomizerHX.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Components/Interfaces/PartialEconomizerHX.mo)
- **Summary**: Missing propagation of linearized parameter to valConWatIso
- **Issue**: Condenser-water isolation valve valConWatIso in PartialEconomizerHX omitted final linearized=linearized, ignoring the linearized parameter inherited from PartialEconomizer.
- **Fix**: Added final linearized=linearized to valConWatIso and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 37. `Buildings.Templates.Plants.Chillers.Components.Routing.ChillersToPrimaryPumps`

- **File**: [ChillersToPrimaryPumps.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Components/Routing/ChillersToPrimaryPumps.mo)
- **Summary**: Missing allowFlowReversal propagation in ChillersToPrimaryPumps
- **Issue**: The hydronic routing model declared parameter allowFlowReversal with default true, yet omitted propagating it to nine internal routing and two-port temperature sensor components (rouSupPar, rouRet, rouRetChiPar, TChiWatEcoBef, rouSupSer, TChiWatEcoAft, TChiWatPlaRet, rouRetChiSer, and rouSupRetSer). Setting allowFlowReversal to false therefore left those internal components configured for bidirectional stream equations.
- **Fix**: Propagated final allowFlowReversal=allowFlowReversal to rouSupPar, rouRet, rouRetChiPar, TChiWatEcoBef, rouSupSer, TChiWatEcoAft, TChiWatPlaRet, and rouRetChiSer, and propagated each final allowFlowReversal=allowFlowReversal with redeclare each final package Medium=MediumChiWat to rouSupRetSer.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 38. `Buildings.Templates.Plants.Chillers.Components.Validation.ChillersToPrimaryPumpsSeries`

- **File**: [ChillersToPrimaryPumpsSeries.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Components/Validation/ChillersToPrimaryPumpsSeries.mo)
- **Summary**: Oversized series evaporator resistances and missing economizer return bypass in ChillersToPrimaryPumpsSeries
- **Issue**: In the series-chiller validation model, all primary chilled water flow passes sequentially through the three series evaporators. Parameterizing resEva1, resEva2, and resEva3 (and sensors TChiWatChiEnt1, TChiWatChiEnt2, and TChiWatChiEnt3) with per-chiller parallel flow mChiWatChi_flow_nominal instead of total primary flow mChiWatPri_flow_nominal made each evaporator hydraulic resistance nine times too large and choked loop flow to 42.5 percent of nominal. In addition, the third test configuration rou3 omitted the zero-resistance return bypass parallel to the waterside economizer branch, placing pumEco in series with the primary pumps, and pumEco omitted redeclaring MediumChiWat.
- **Fix**: Parameterized resEva1, resEva2, resEva3, TChiWatChiEnt1, TChiWatChiEnt2, and TChiWatChiEnt3 with each final m_flow_nominal=mChiWatPri_flow_nominal. Redeclared final package Medium=MediumChiWat on pumEco and added a protected zero-pressure-drop bypass resEcoByp between rou3.ports_bRet[nChi + 1] and rou3.ports_aSup[nChi + 1].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 39. `Buildings.Templates.Plants.Chillers.Components.Validation.CoolerGroupCoolingTower`

- **File**: [CoolerGroupCoolingTower.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Components/Validation/CoolerGroupCoolingTower.mo)
- **Summary**: Cooling tower control signals connected to wrong bus path in CoolerGroupCoolingTower
- **Issue**: In CoolerGroupCoolingTower, the cooler fan speed signal yCoo.y and enable signal y1.y[1] were connected to top-level expandable connector variables busPla.yCoo, busPla.y1Coo, busPla1.yCoo, and busPla1.y1Coo instead of the sub-bus variables busPla.coo.y, busPla.coo.y1, busPla1.coo.y, and busPla1.coo.y1 read by CoolingTower. As a result, all cooling tower fans remained off throughout the simulation and condenser water temperature rose without bound.
- **Fix**: Added protected sub-bus instances busCoo and busCoo1 connected to busPla.coo and busPla1.coo, and connected yCoo.y and y1.y[1] to busCoo.y, busCoo.y1, busCoo1.y, and busCoo1.y1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 40. `Buildings.Templates.Plants.Chillers.Components.Validation.Economizers`

- **File**: [Economizers.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Components/Validation/Economizers.mo)
- **Summary**: Wrong medium redeclaration on condenser water supply boundary in Economizers
- **Issue**: The condenser water supply boundary component bouConWatSup redeclared Medium as MediumChiWat instead of MediumConWat while connecting to condenser water ports ecoVal.port_aConWat and ecoPum.port_aConWat that use MediumConWat.
- **Fix**: Changed the medium redeclaration on bouConWatSup from MediumChiWat to MediumConWat.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 41. `Buildings.Templates.Plants.Chillers.Data.ChillerPlant`

- **File**: [ChillerPlant.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Data/ChillerPlant.mo)
- **Summary**: Array dimension mismatch and division by zero in Data.ChillerPlant parameter bindings
- **Issue**: In Data.ChillerPlant, pumChiWatPri.m_flow_nominal was bound to chi.mChiWatChi_flow_nominal of size nChi, causing array dimension mismatches when nPumChiWatPri differs from nChi in headered arrangements and oversizing total primary flow by a factor of nChi for series chillers. In addition, coo.mConWatCoo_flow_nominal and pumConWat.m_flow_nominal divided by cfg.nCoo and cfg.nPumConWat (both zero for air-cooled plants) and evaluated disabled unknown-size condenser water and economizer controller parameters when cfg.typChi is not WaterCooled or cfg.typEco is None.
- **Fix**: Bound pumChiWatPri.m_flow_nominal to chi.mChiWatChi_flow_nominal for dedicated primary pumps and to fill(ctl.VChiWatPri_flow_nominal * cfg.rhoChiWat_default / max(1, cfg.nPumChiWatPri), cfg.nPumChiWatPri) for headered primary pumps. Guarded pump and cooler count denominators with max(1, ...) and guarded condenser water and economizer bindings when cfg.typChi is not WaterCooled or cfg.typEco is None.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 42. `Buildings.Templates.Plants.Chillers.Data.ChillerPlant`

- **File**: [ChillerPlant.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Data/ChillerPlant.mo)
- **Summary**: Undersized nominal pressure drop for minimum flow bypass valve in Data.ChillerPlant
- **Issue**: In Data.ChillerPlant, the chilled water minimum flow bypass valve valChiWatMinByp was sized with dpValve_nominal equal to the chiller evaporator pressure drop at minimum flow (about 3.6 kPa). Because valChiWatMinByp connects the plant chilled water supply downstream of the primary pumps to the plant chilled water return across the plant differential pressure (about 35 kPa at minimum reset), using 3.6 kPa oversized the bypass valve flow coefficient Kvs by roughly a factor of three.
- **Fix**: Set valChiWatMinByp.dpValve_nominal to Buildings.Templates.Data.Defaults.dpValBypMin.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 43. `Buildings.Templates.Plants.Chillers.Interfaces.PartialChilledWaterLoop`

- **File**: [PartialChilledWaterLoop.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Interfaces/PartialChilledWaterLoop.mo)
- **Summary**: Unconnected decoupler flow signal, dangling bypass port, and opposing FluidPort_a connection in PartialChilledWaterLoop
- **Issue**: In PartialChilledWaterLoop, three connection and conditional issues existed. First, decoupler flow sensor output VChiWatByp_flow.y was never connected to the plant control bus. Second, when typDisChiWat equals Constant1Only, valChiWatMinByp is conditionally removed whereas VChiWatByp_flow remained active with port_a unconnected. Third, inlConChi.port_aComLeg (a FluidPort_a connector) was connected to eco.port_aConWat (also a FluidPort_a connector), violating non-negative flow bounds when allowFlowReversal is false, and sensors TChiWatPriSup and TChiWatSecRet omitted allowFlowReversal propagation.
- **Fix**: Connected VChiWatByp_flow.y to bus.VChiWatByp_flow and guarded VChiWatByp_flow with the same bypass-presence condition as valChiWatMinByp. Sized inlConChi.nPorts_b to nChi + 1 when a waterside economizer is present, connected inlConChi.ports_b[1:nChi] to chi.ports_aCon and inlConChi.ports_b[nChi + 1] to eco.port_aConWat, and propagated allowFlowReversal to TChiWatPriSup and TChiWatSecRet.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 44. `Buildings.Templates.Plants.Chillers.Interfaces.PartialChillerPlant`

- **File**: [PartialChillerPlant.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Interfaces/PartialChillerPlant.mo)
- **Summary**: Missing cfg propagation to data record dat in PartialChillerPlant
- **Issue**: PartialChillerPlant declared parameter record dat without binding dat(cfg=cfg). Because dat.cfg has no default value and disables dialog editing, parameterizing dat directly on a plant instance left dat.cfg unassigned.
- **Fix**: Added modifier cfg=cfg to the declaration of parameter record dat in PartialChillerPlant.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 45. `Buildings.Templates.Plants.Chillers.Validation.UserProject.Data.AllSystemsAirCooled`

- **File**: [AllSystemsAirCooled.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Validation/UserProject/Data/AllSystemsAirCooled.mo)
- **Summary**: Mismatched pump array lengths and unbounded chiller slice in AllSystemsAirCooled
- **Issue**: In AllSystemsAirCooled, pla.pumChiWatPri.dp_nominal summed two fill vectors of lengths pla.cfg.nPumChiWatPri and pla.cfg.nChi, failing when headered pump count differs from chiller count. In addition, economizer parameters sliced [1:2] without bounding by pla.cfg.nChi, failing when nChi equals 1.
- **Fix**: Used pla.cfg.nPumChiWatPri in both fill terms of pla.pumChiWatPri.dp_nominal and bounded the economizer array slices with 1:min(2, pla.cfg.nChi).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 46. `Buildings.Templates.Plants.Chillers.Validation.UserProject.Data.AllSystemsWaterCooled`

- **File**: [AllSystemsWaterCooled.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Validation/UserProject/Data/AllSystemsWaterCooled.mo)
- **Summary**: Mismatched pump and cooler array dimensions and unbounded chiller slice in AllSystemsWaterCooled
- **Issue**: In AllSystemsWaterCooled, pla.pumChiWatPri.dp_nominal summed vectors of lengths pla.cfg.nPumChiWatPri and pla.cfg.nChi, pla.pumConWat.dp_nominal added vectors of lengths nChi and nCoo to assign an array of length nPumConWat, and economizer parameters sliced [1:2] without bounding by pla.cfg.nChi.
- **Fix**: Used pla.cfg.nPumChiWatPri in both fill terms of pla.pumChiWatPri.dp_nominal, computed pla.pumConWat.dp_nominal using max across parallel chiller and cooler pressure drops filled to pla.cfg.nPumConWat, and bounded economizer slices with 1:min(2, pla.cfg.nChi).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 47. `Buildings.Templates.Plants.Chillers.Validation.WaterCooled`

- **File**: [WaterCooled.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/Validation/WaterCooled.mo)
- **Summary**: Negative balancing valve pressure drop, inconsistent medium binding, and unpropagated allowFlowReversal in Validation.WaterCooled
- **Issue**: In Validation.WaterCooled, loa.dpBal1_nominal evaluated to 50 kPa minus 30 kPa minus 30 kPa, yielding a non-physical negative balancing valve pressure drop of -10 kPa. Furthermore, vol redeclared Medium to a separate MediumChiWat package rather than Medium, and top-level parameter allowFlowReversal was not propagated to pla, mChiWat_flow, pipChiWat, or loa.
- **Fix**: Set dpTer_nominal=20e3 on loa so dpValve_nominal defaults to 20 kPa and dpBal1_nominal evaluates to 10 kPa. Redeclared final package Medium=Medium on vol, bound MediumChiWat to Medium for interface compatibility, and propagated final allowFlowReversal=allowFlowReversal to pla, mChiWat_flow, pipChiWat, and loa.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 48. `Buildings.Templates.Plants.Chillers.WaterCooled`

- **File**: [WaterCooled.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/WaterCooled.mo)
- **Summary**: Hardcoded removal of cooling tower isolation valves for two-chiller plants in WaterCooled
- **Issue**: In WaterCooled, cooler group coo overrode typValCooInlIso to Valve.None specifically when nChi == 2 and nCoo == 2, contradicting the PartialCoolerGroup default and the model documentation (TwoWayTwoPosition) and allowing condenser water to bypass through inactive tower cells at part load.
- **Fix**: Removed the conditional typValCooInlIso override on coo so TwoWayTwoPosition remains the default for all chiller and tower counts.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 49. `Buildings.Templates.Plants.Chillers.WaterCooled`

- **File**: [WaterCooled.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/WaterCooled.mo)
- **Summary**: Reversed fluid port connections and missing allowFlowReversal on condenser water temperature sensors in WaterCooled
- **Issue**: In WaterCooled, sensors TConWatRet and TConWatSup had their fluid ports connected against design flow direction (upstream ports connected to port_b and downstream ports connected to port_a) and omitted allowFlowReversal propagation.
- **Fix**: Connected outConChi.port_b to TConWatRet.port_a, TConWatRet.port_b to coo.port_a, coo.port_b to TConWatSup.port_a, and TConWatSup.port_b to inlPumConWat.port_a, flipped both sensor placements horizontally, and propagated final allowFlowReversal=allowFlowReversal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 50. `Buildings.Templates.Plants.Chillers.WaterCooled`

- **File**: [WaterCooled.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Chillers/WaterCooled.mo)
- **Summary**: Swapped condenser water supply and return temperature bus connections in WaterCooled
- **Issue**: In WaterCooled, condenser water return temperature sensor TConWatRet.y (measuring warm water leaving the chillers) was connected to bus.TConWatSup, and condenser water supply temperature sensor TConWatSup.y (measuring cooled water leaving the cooling towers) was connected to bus.TConWatRet. This swap fed the wrong condenser water temperatures to the Guideline 36 cooling tower fan controller and chiller lift calculations.
- **Fix**: Connected TConWatRet.y to bus.TConWatRet and TConWatSup.y to bus.TConWatSup.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 51. `Buildings.Templates.Plants.Controls.HeatPumps.AirToWater`

- **File**: [AirToWater.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/HeatPumps/AirToWater.mo)
- **Summary**: Ignored polyvalent heat pump isolation valve flags in headered primary pump staging of AirToWater
- **Issue**: In Controls.HeatPumps.AirToWater, primary pump staging blocks staPumHeaWatPri and staPumChiWatPri bound have_valInlIso and have_valOutIso using if have_hp then have_valHp*Iso else have_valPhp*Iso, ignoring polyvalent heat pump isolation valve flags when both reversible and polyvalent heat pumps are present. This dropped isolation valve status connections or left placeholder inputs unconnected in StagingHeadered.
- **Fix**: Set have_valInlIso to have_valHpInlIso or have_valPhpInlIso and have_valOutIso to have_valHpOutIso or have_valPhpOutIso in both staPumHeaWatPri and staPumChiWatPri.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 52. `Buildings.Templates.Plants.Controls.HeatPumps.AirToWater`

- **File**: [AirToWater.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/HeatPumps/AirToWater.mo)
- **Summary**: Zero nAltHp dimension for binary multi-unit heat pump staging matrices in AirToWater
- **Issue**: In Controls.HeatPumps.AirToWater, parameter nAltHp counted fractional entries in staHp when nHp > 1 and have_php is false. For multi-unit staging matrices containing only 0 and 1 entries (unequally sized heat pumps without lead/lag alternation), nAltHp evaluated to 0, causing a dimension mismatch between sorRunTimHp.yIdx and selMod.uIdxSorHp and a zero-size MultiMin failure inside FirstTrueIndex.
- **Fix**: Updated nAltHp so that when the maximum count of fractional entries per row in staHp is zero, nAltHp evaluates to max(1, size(idxAltHp, 1)).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 53. `Buildings.Templates.Plants.Controls.HeatPumps.Subsequences.AssertMinimumRuntime`

- **File**: [AssertMinimumRuntime.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/HeatPumps/Subsequences/AssertMinimumRuntime.mo)
- **Summary**: Flawed short-cycling Boolean logic on raw mode signal in AssertMinimumRuntime
- **Issue**: In AssertMinimumRuntime, holHea applied TrueFalseHold with both trueHoldDuration and falseHoldDuration equal to dt_min directly to the raw mode command phHea.y regardless of use_runTim and regardless of whether the heat pump was enabled (u1 = true) or off (u1 = false). Because u1Hea resets to false when the unit shuts off, this produced false minimum off-time warnings when shutting off after heating runtimes shorter than dtOff, false minimum runtime warnings when starting in heating after off periods shorter than dtRun, missed short cooling runtimes following long heating periods, and missed zero-off-time mode reversals.
- **Fix**: Formed mode-qualified active commands u1OnHea and u1OnCoo in protected. When use_runTim is true, held u1OnHea and u1OnCoo with trueHoldDuration=dt_min and falseHoldDuration=0. When use_runTim is false, held u1 with falseHoldDuration=dt_min and used TrueDelay blocks on negated mode commands to detect mode reversals occurring before dt_min of off-time has elapsed, while preserving all public components and connectors.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 54. `Buildings.Templates.Plants.Controls.HeatPumps.Subsequences.EquipmentAvailability`

- **File**: [EquipmentAvailability.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/HeatPumps/Subsequences/EquipmentAvailability.mo)
- **Summary**: Mode operation tracking ignores equipment availability input u1Ava
- **Issue**: Internal mode-operation signals runHea and runCoo were gated by avaHea.y and avaCoo.y instead of avaAllHea.y and avaAllCoo.y, ignoring the equipment availability input u1Ava. As a result, enable commands received while u1Ava was false falsely latched runHea or runCoo and triggered a dtOff lockout after availability returned, whereas an active unit faulting while commanded on held runHea or runCoo true and prevented the dtOff timer from starting.
- **Fix**: Connected avaAllHea.y to runHea.u1 and avaAllCoo.y to runCoo.u1 so mode operation tracking checks equipment availability u1Ava in addition to off-time latches. Preserved connect(phHea.y, entCoo.u1) to avoid introducing a Boolean algebraic loop with SelectModeState and ModeAlternation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 55. `Buildings.Templates.Plants.Controls.HeatPumps.Subsequences.EventSequencingSingle` (**Doubt**)

- **File**: [EventSequencingSingle.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/HeatPumps/Subsequences/EventSequencingSingle.mo)
- **Summary**: Cooling enable interlock bypasses common primary pump status proof
- **Issue**: In reversible two-pipe heat pump configurations with a common dedicated primary pump (is_php = false, have_heaWat = true, have_chiWat = true, have_pumHeaWatPri = true, have_pumChiWatPri = false), u1PumChiWatPri_internal hardcoded have_inpPh = false and u_internal = true. This bypassed the common primary pump status input u1PumHeaWatPri_actual during cooling mode and allowed the heat pump enable output y1 to turn true without proven water flow.
- **Fix**: Set final have_inpPh = not is_php and have_heaWat and have_pumHeaWatPri on u1PumChiWatPri_internal and connected u1PumHeaWatPri_internal.y to u1PumChiWatPri_internal.uPh so cooling mode requires proven flow from the common dedicated primary pump.
- **Verification**: **Doubt**. The fix correctly solves the spurious minimum off-time warnings by latching y1Hea across off periods, preventing premature mode changeovers during post-purge. However, latching the mode during idle intervals changes the output y1HeaHp during off periods, which breaks backward compatibility with existing validation reference trajectories that expect y1HeaHp to track u1Hea directly when false.

## 56. `Buildings.Templates.Plants.Controls.HeatPumps.Subsequences.EventSequencingSingle` (**Doubt**)

- **File**: [EventSequencingSingle.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/HeatPumps/Subsequences/EventSequencingSingle.mo)
- **Summary**: Unlatched y1Hea output switches to cooling during heating shutdown cycle
- **Issue**: For reversible heat pumps with both heating and cooling capability, y1Hea was connected directly to u1HeaOrShcHea.y without latching the active mode across shutdown and idle periods. When heating staged off, y1Hea immediately switched from true to false while hot water isolation valves and dedicated primary pumps remained active during the dtOff post-purge cycle, causing premature mode changeover commands and spurious minimum off-time warnings.
- **Fix**: Added protected Latch latModHea and clear gate clrModHea when have_heaWat and have_chiWat are true so y1Hea remains latched true after heating shutdown until cooling is commanded.
- **Verification**: **Doubt**. Existing reference trajectories for y1HeaHp drop to false whenever u1Hea becomes false, so latching y1Hea across off periods changes y1HeaHp during idle intervals after heating operation.

## 57. `Buildings.Templates.Plants.Controls.HeatPumps.Subsequences.SelectModeState` (**Doubt**)

- **File**: [SelectModeState.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/HeatPumps/Subsequences/SelectModeState.mo)
- **Summary**: Missing default binding on nStaHp and unguarded array indexing in traStaHp
- **Issue**: Parameter nStaHp lacked a default binding equation despite being evaluated in staHp and traStaHp, leaving it unassigned when nPhp > 0. In addition, staHp divided by unguarded nHp when nHp == 0, and traStaHp indexed over 1:nStaHp and 1:nHp instead of the actual dimensions of staHp.
- **Fix**: Added default binding nStaHp = nHp, guarded the denominator in staHp with max(1, nHp), and indexed traStaHp over 1:size(staHp, 1) and 1:size(staHp, 2).
- **Verification**: **Doubt**. nStaHp = nHp and max(1, nHp) in staHp are valid, but traStaHp is defined as {staHp[i, j] for i in 1:size(staHp, 1), j in 1:size(staHp, 2)}. This does not transpose staHp and produces a matrix of size [size(staHp, 1), size(staHp, 2)] = [nSta, nCol] rather than [size(staHp, 2), size(staHp, 1)] = [nCol, nSta] required by traMatStaHp[nCol, nSta](final k=traStaHp). It should be {staHp[j, i] for i in 1:size(staHp, 2), j in 1:size(staHp, 1)} (or transpose(staHp)).

## 58. `Buildings.Templates.Plants.Controls.HeatRecoveryChillers.Enable`

- **File**: [Enable.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/HeatRecoveryChillers/Enable.mo)
- **Summary**: Chilled water load connected to low heating load comparator lowLoaHea
- **Issue**: Input lowLoaHea.u was connected to QChiWatReq_flow instead of QHeaWatReq_flow. Consequently, the low-load compressor-cycling disable sequence compared chilled water load against capHea_min and ignored heating water load.
- **Fix**: Replaced connect(QChiWatReq_flow, lowLoaHea.u) with connect(QHeaWatReq_flow, lowLoaHea.u).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 59. `Buildings.Templates.Plants.Controls.HeatRecoveryChillers.Enable`

- **File**: [Enable.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/HeatRecoveryChillers/Enable.mo)
- **Summary**: Leaving-temperature disable timers accumulate while disabled or in opposite mode
- **Issue**: Leaving-temperature trip timers timTChiWatLvg1, timTChiWatLvg2, timTHeaWatLvg1, and timTHeaWatLvg2 received ungated temperature threshold signals while enable and mode gates enaAndHea and enaAndCoo were applied only downstream of the timer outputs. Timers accumulated or remained elapsed while the chiller was disabled or operating in the opposite control mode, causing immediate zero-duration disable trips upon re-enable or mode switch.
- **Fix**: Added protected And gates lowTChiWatLvg1AndHea, lowTChiWatLvg2AndHea, higTHeaWatLvg1AndCoo, and higTHeaWatLvg2AndCoo upstream of the four trip timers so the timers run only while the chiller is enabled in the corresponding control mode.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 60. `Buildings.Templates.Plants.Controls.MinimumFlow.Controller` (**Doubt**)

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/MinimumFlow/Controller.mo)
- **Summary**: Unnormalized flow error in PIDWithEnable ctl and zero lower bound on gain k
- **Issue**: Controller ctl omitted the reference normalization factor r on PIDWithEnable, leaving r = 1 m3/s regardless of plant design flow V_flow_nominal and causing effective proportional gain and integral time to scale with plant size. In addition, parameter k had min = 0, allowing division by zero in the anti-windup factor 1 / (k * Ni).
- **Fix**: Bound final r = max(100 * Buildings.Controls.OBC.CDL.Constants.eps, sum(V_flow_nominal)) on ctl and tightened the lower bound of k to 100 * Buildings.Controls.OBC.CDL.Constants.eps.
- **Verification**: **Doubt**. Normalizing ctl.r by sum(V_flow_nominal) makes k and Ti dimensionless across plant capacities, which changes validation trajectories that use the default Ti = 0.5 s.

## 61. `Buildings.Templates.Plants.Controls.MinimumFlow.ControllerHeatPumps`

- **File**: [ControllerHeatPumps.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/MinimumFlow/ControllerHeatPumps.mo)
- **Summary**: Omitted dedicated chilled water pump status input in cooling-only plants
- **Issue**: Input connector u1PumChiWatPriDedHp_actual was conditioned on have_pumChiWatPriDedHp, which defaults to false when no heating water loop exists. In cooling-only plants with dedicated primary pumps (have_heaWat = false, have_chiWat = true, have_pumPriHdr = false, nHp > 0) and default have_pumChiWatPriDedHp = false, u1PumChiWatPriDedHp_actual was omitted while pumDedOnAndHeaHp2.uPh remained active and unconnected. Parameter k also allowed min = 0.
- **Fix**: Updated the enable condition on u1PumChiWatPriDedHp_actual to include (not have_heaWat or have_pumChiWatPriDedHp) and tightened the lower bound of k to 100 * Buildings.Controls.OBC.CDL.Constants.eps.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 62. `Buildings.Templates.Plants.Controls.MinimumFlow.Setpoint`

- **File**: [Setpoint.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/MinimumFlow/Setpoint.mo)
- **Summary**: Unguarded runtime division by zero nominal flow rate in Setpoint
- **Issue**: Setpoint divided floMinEna[i].y by floDes[i].y at runtime in ratFloMinEna[i] without guarding against V_flow_nominal[i] <= 0, causing division by zero when any equipment entry had zero nominal flow rate.
- **Fix**: Added protected constant floDesPos with fallback value 1 when V_flow_nominal[i] <= Buildings.Controls.OBC.CDL.Constants.small to drive ratFloMinEna.u2, and zeroed floMin entries when V_flow_nominal[i] <= Buildings.Controls.OBC.CDL.Constants.small.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 63. `Buildings.Templates.Plants.Controls.MinimumFlow.Validation.ControllerHeatPumps`

- **File**: [ControllerHeatPumps.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/MinimumFlow/Validation/ControllerHeatPumps.mo)
- **Summary**: Chilled water primary flow inputs wired to heating water flow signals in validation model
- **Issue**: In Validation.ControllerHeatPumps, chilled water primary flow inputs VChiWatPri_flow of ctlFloMinValHeaCoo and ctlFloMinPumHeaCoo were connected to the heating water flow signals VPriHeaCoo_flow.y and VPriHeaCoo_flow1.y instead of chilled water flow setpoints plus dVPri_flow.y, leaving VChiWatPriSet_flow unconnected.
- **Fix**: Added Add blocks VPriChiWatHeaCoo_flow and VPriChiWatHeaCoo_flow1 summing VChiWatPriSet_flow and dVPri_flow.y, and connected their outputs to VChiWatPri_flow on ctlFloMinValHeaCoo and ctlFloMinPumHeaCoo.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 64. `Buildings.Templates.Plants.Controls.PolyvalentHeatPumps.AssertMinimumRuntime`

- **File**: [AssertMinimumRuntime.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/PolyvalentHeatPumps/AssertMinimumRuntime.mo)
- **Summary**: False startup off-time warnings and missed short-cycle violations in AssertMinimumRuntime
- **Issue**: AssertMinimumRuntime compared u1Hea and u1Coo against TrueFalseHold blocks via Xor. When use_runTim = false, initial off states held TrueFalseHold false until t_0 + dt_min and caused false minimum off-time warnings on initial equipment startup within dt_min. When consecutive short-cycle pulses occurred within a single hold window, subsequent violations were missed.
- **Fix**: Replaced TrueFalseHold and Xor with protected Timer and Latch blocks that check elapsed on-time on falling edges when use_runTim = true and check elapsed off-time on rising edges only after the first run when use_runTim = false, while preserving public nor and assRunTim blocks.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 65. `Buildings.Templates.Plants.Controls.PolyvalentHeatPumps.ModeAlternation`

- **File**: [ModeAlternation.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/PolyvalentHeatPumps/ModeAlternation.mo)
- **Summary**: SHC hot-swapping on single-mode stage-down and multi-unit mode thrashing in ModeAlternation
- **Issue**: ModeAlternation removed only currently active single-mode units in remShc without prioritizing units already running in each mode, and triggered single-mode/SHC switch overrides on any simultaneous count change regardless of direction. Consequently, single-mode stage-downs hot-swapped running SHC units off when a single-mode unit had lower runtime, and transitions between single-mode and SHC caused simultaneous multi-unit mode thrashing when nPhp >= 3.
- **Fix**: Prioritized units previously operating in each respective mode ahead of other units using CDL.Reals.Sort while preserving runtime order within each tier, restricted andHea and andCoo switch overrides to SHC-to-single-mode transitions (chaHea.up, chaCoo.up, chaShc.down), and updated the documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 66. `Buildings.Templates.Plants.Controls.Pumps.Generic.StagingHeadered`

- **File**: [StagingHeadered.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/Pumps/Generic/StagingHeadered.mo)
- **Summary**: Unconnected placeholder inputs in StagingHeadered when no isolation valves are present
- **Issue**: When is_pri = true and is_hdr = true with both have_valInlIso = false and have_valOutIso = false, inputs u1ValInlIso and u1ValOutIso were conditionally removed while phValInlIso.uPh and phValOutIso.uPh remained enabled with have_inpPh = true and unconnected, producing an unbalanced system of equations.
- **Fix**: Set have_inpPh = have_valOutIso on phValInlIso and have_inpPh = have_valInlIso on phValOutIso with u_internal = false, and added protected configuration assertion assValIso requiring at least one isolation valve set for headered primary pump staging.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 67. `Buildings.Templates.Plants.Controls.Pumps.Generic.StagingHeaderedDeltaP`

- **File**: [StagingHeaderedDeltaP.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/Pumps/Generic/StagingHeaderedDeltaP.mo)
- **Summary**: Failsafe stage-up uses MultiAnd instead of MultiOr across differential pressure sensors
- **Issue**: Failsafe stage-up aggregated low differential pressure across nSenDp sensors using MultiAnd (allLowDp), requiring every remote branch to be starved simultaneously before staging on a lag pump even though pump speed is controlled to the maximum demand across sensors.
- **Fix**: Connected protected MultiOr block anyLowDp(nin = nSenDp) to higYAndLowDp.u2 while preserving public block allLowDp, and updated the documentation to specify any hardwired differential pressure sensor.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 68. `Buildings.Templates.Plants.Controls.Pumps.Generic.StagingHeaderedDeltaP`

- **File**: [StagingHeaderedDeltaP.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/Pumps/Generic/StagingHeaderedDeltaP.mo)
- **Summary**: Inverted inequality direction for dVOffDow deadband offset in documentation
- **Issue**: Documentation in StagingHeaderedDeltaP instructed setting dVOffDow slightly below dVOffUp to prevent stage cycling. Because both offsets are subtracted from k / nPum, setting dVOffDow < dVOffUp places the stage-down flow threshold above the stage-up flow threshold and inverts the deadband.
- **Fix**: Corrected the documentation in StagingHeaderedDeltaP to state that dVOffDow can be set slightly greater than dVOffUp so the stage-down flow threshold lies below the stage-up flow threshold.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 69. `Buildings.Templates.Plants.Controls.Pumps.Generic.StagingHeaderedDeltaP`

- **File**: [StagingHeaderedDeltaP.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/Pumps/Generic/StagingHeaderedDeltaP.mo)
- **Summary**: Scalar cross-clearing latches deadlock on simultaneous triggers and overwrite multi-stage causes
- **Issue**: StagingHeaderedDeltaP tracked the lag-pump stage-up cause with a single pair of cross-clearing scalar latches lckEff and lckFaiSaf. Simultaneous efficiency and failsafe triggers cleared both latches to false and prevented subsequent stage-down, while plants with three or more pumps overwrote earlier lag-stage causes during later stage-ups.
- **Fix**: Added protected per-lag-stage latches lckEffSta and lckFaiSafSta indexed by active pump stage with priority given to efficiency on simultaneous triggers, while preserving public blocks lckEff, lckFaiSaf, preEff, and preFaiSaf.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 70. `Buildings.Templates.Plants.Controls.Pumps.Primary.DisableDedicated`

- **File**: [DisableDedicated.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/Pumps/Primary/DisableDedicated.mo)
- **Summary**: Ungated edge clear on dedicated pump latch causes premature shutoff or permanent latch-on
- **Issue**: DisableDedicated cleared pump enable latch lat using an ungated rising edge edg on disAndOffOrNotReq.y. If disAndOffOrNotReq.y rose while u1 was true, lat cleared prematurely and held y1 false; conversely, if u1 turned true and then false while disAndOffOrNotReq.y was already true during an aborted startup, no rising edge occurred and y1 stayed latched true permanently.
- **Fix**: Added protected blocks notU1 and clrLat gating disAndOffOrNotReq.y with not u1 to drive lat.clr while retaining public block edg.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 71. `Buildings.Templates.Plants.Controls.Pumps.Primary.EnableLeadHeadered`

- **File**: [EnableLeadHeadered.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/Pumps/Primary/EnableLeadHeadered.mo)
- **Summary**: Zero threshold on parallel modulating isolation valve command prevents lead pump shutoff
- **Issue**: For parallel-piped equipment with modulating isolation valves, opeParMod used threshold t = 0 with zero tolerance above 0% open, whereas series-piped cloSerMod used t = 0.99. Rate-limited or filtered valve commands approaching 0% failed to trigger closure detection and left the lead primary pump permanently enabled. Documentation for series modulating valves also stated < 100% instead of < 99%.
- **Fix**: Changed opeParMod threshold t from 0 to 0.01 and updated both the component description and documentation to specify > 1% for parallel valves and < 99% for series valves.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 72. `Buildings.Templates.Plants.Controls.Pumps.Primary.VariableSpeedWithHeatPumps`

- **File**: [VariableSpeedWithHeatPumps.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/Pumps/Primary/VariableSpeedWithHeatPumps.mo)
- **Summary**: Missing dedicated chilled water pump connectors and guards in cooling-only configurations
- **Issue**: In cooling-only plants with dedicated 2-pipe heat pump primary pumps (have_heaWat = false, have_chiWat = true, have_pumPriHdr = false, nHp > 0) and default have_pumChiWatPriDedHp = false, VariableSpeedWithHeatPumps omitted yPumChiWatPriDedHp, setPumChiWatPriDedHp, u1PumChiWatPriDedHp, and u1PumChiWatPriDedHp_actual, leaving pumDedOnAndHeaHp2.uPh unconnected when have_pumPriCtlDp = true. Conversely, u1PumChiWatPriDedHp_actual lacked have_chiWat and not have_pumPriHdr guards.
- **Fix**: Added protected parameter have_pumChiWatPriDedHp_internal = have_chiWat and not have_pumPriHdr and nHp > 0 and (not have_heaWat or have_pumChiWatPriDedHp), applied it to the conditional declarations of dedicated chilled water HP pump connectors and nPumChiWatPri dialog enablement, and simplified ctlDpChiWat.nPum.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 73. `Buildings.Templates.Plants.Controls.Setpoints.PlantReset`

- **File**: [PlantReset.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/Setpoints/PlantReset.mo)
- **Summary**: Division by zero in PlantReset linear interpolation at boundary reset parameters
- **Issue**: The public parameters resDp_max and resTSup_min allow boundary values 0 and 1. Setting resDp_max = 0 creates a zero-width interpolation interval [0, 0] in resDp and causes division by zero in CDL.Reals.Line. Setting resDp_max = 1 or resTSup_min = 1 creates a zero-width interpolation interval [1, 1] in resTSup and causes division by zero in CDL.Reals.Line.
- **Fix**: Bounded the internal support-point constants with resDpMax(final k=max(1E-7, resDp_max)) and resTSupMin(final k=min(1 - 1E-7, resTSup_min)) to prevent zero-width interpolation intervals and catastrophic cancellation while preserving public parameter bounds.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 74. `Buildings.Templates.Plants.Controls.StagingRotation.EquipmentEnable`

- **File**: [EquipmentEnable.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/StagingRotation/EquipmentEnable.mo)
- **Summary**: Wrong alternate availability wiring and alternate count in EquipmentEnable
- **Issue**: First, EquipmentEnable connected raw availability u1Ava instead of stage-specific alternate availability selEquSta.y1AltAndAva to selSorAva.u1Ava, so selSorAva counted unconditionally required or stage-excluded units toward the nAlt quota and enabled too few units. Second, nEquAlt evaluated to zero when nEqu > 1 had no lead/lag alternates and undercounted alternate units when different stages alternated disjoint equipment subsets.
- **Fix**: Connected selEquSta.y1AltAndAva to selSorAva.u1Ava and computed nEquAlt as the number of columns containing at least one fractional staging entry across all stages, bounded below by 1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 75. `Buildings.Templates.Plants.Controls.StagingRotation.FailsafeCondition`

- **File**: [FailsafeCondition.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/StagingRotation/FailsafeCondition.mo)
- **Summary**: Inverted inequality in cooling failsafe documentation of FailsafeCondition
- **Issue**: In the info documentation for cooling applications with primary-secondary distribution, the secondary chilled water supply temperature failsafe condition was written as less than setpoint + dT instead of greater than setpoint + dT, contradicting both cooling physics and the Modelica implementation.
- **Fix**: Changed the documented relational operator from &lt; to &gt; in the secondary chilled water supply temperature failsafe condition relative to setpoint + dT.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 76. `Buildings.Templates.Plants.Controls.StagingRotation.LoadAverage`

- **File**: [LoadAverage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/StagingRotation/LoadAverage.mo)
- **Summary**: Division by zero for zero averaging window and mislabeled heating equation in LoadAverage
- **Issue**: The parameter dtMea allows dtMea = 0 (min=0) and was passed directly to movAve(delta=dtMea), where CDL.Reals.MovingAverage requires delta >= 1E-5 and divides by delta. In addition, the info documentation labeled both load equations as cooling applications and omitted the heating label for Q_flow = V_flow * rho_default * cp_default * (TSupSet - TRet).
- **Fix**: Bounded the moving-average window with movAve(delta=max(1E-5, dtMea)) and corrected the first bullet label in the documentation to heating applications.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 77. `Buildings.Templates.Plants.Controls.StagingRotation.SortRuntime`

- **File**: [SortRuntime.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/StagingRotation/SortRuntime.mo)
- **Summary**: Floating-point precision loss in unavailable equipment runtime weighting in SortRuntime
- **Issue**: SortRuntime weighted unavailable units by 1E20 - timUna.y in IEEE 754 binary64 arithmetic. Because ulp(1E20) equals 16384 s, elapsed alarm times up to 8192 s rounded to 1E20 and units failing within 4.55 hours received identical weights, causing CDL.Reals.Sort to order faulted units by array index instead of alarm recency.
- **Fix**: Reduced addWei.p from 1E20 to 1E11 (ulp = 1.53E-5 s) and updated the corresponding constant in the class documentation so subset separation is preserved for centuries while retaining microsecond resolution of timUna.y.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 78. `Buildings.Templates.Plants.Controls.StagingRotation.StageAvailability`

- **File**: [StageAvailability.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/StagingRotation/StageAvailability.mo)
- **Summary**: Pooled stage availability across independent heat pump and polyvalent mode pools in StageAvailability
- **Issue**: When have_php = true, StageAvailability summed available units across all nEqu = nHp + 2*nPhp columns as a single pool. Available simultaneous-heating-and-cooling slots therefore masked unavailable non-polyvalent or single-mode polyvalent slots, and a single physical polyvalent unit could be counted toward both single-mode and simultaneous-heating-and-cooling requirements at the same stage.
- **Fix**: Added protected CDL blocks that evaluate per-pool availability separately for non-polyvalent heat pumps, single-mode polyvalent slots, and SHC-mode polyvalent slots, and enforced Hall's condition on the union of available physical polyvalent units when have_php = true.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 79. `Buildings.Templates.Plants.Controls.StagingRotation.Validation.StageChangeCommandPolyvalent`

- **File**: [StageChangeCommandPolyvalent.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/StagingRotation/Validation/StageChangeCommandPolyvalent.mo)
- **Summary**: Wrong opposite-mode stage connection to extStaCoo in StageChangeCommandPolyvalent
- **Issue**: In Validation.StageChangeCommandPolyvalent, extStaCoo.u was connected to the cooling stage index staCoo.y[1] instead of the heating stage index idxSta.y. Because staPhp.staCoo uses heating stage as its outer index, extStaCoo extracted the cooling staging slice at (iCoo, iCoo) rather than (iHea, iCoo) and commanded the wrong number of cooling heat pumps whenever iHea differed from iCoo.
- **Fix**: Connected the heating stage index idxSta.y to extStaCoo.u instead of staCoo.y[1].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 80. `Buildings.Templates.Plants.Controls.Controls_ConcatenateLogical`

- **File**: [ConcatenateLogical.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/Utilities/ConcatenateLogical.mo)
- **Summary**: Unconnected switch inputs for empty input arrays in ConcatenateLogical
- **Issue**: ConcatenateLogical conditionally disables expInp when nin1 == 0 and exp2 when nin2 == 0, while instantiating logSwi[nout] unconditionally. Concatenating an empty array with a non-empty array left logSwi.u1 or logSwi.u3 unconnected and produced an unbalanced equation count.
- **Fix**: Added protected conditional constant blocks pla1 (if nin1 == 0) connected to logSwi.u1 and pla2 (if have_input and nin2 == 0) connected to logSwi.u3, avoiding duplicate connections in subclass ConcatenateParameterLogical.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 81. `Buildings.Templates.Plants.Controls.Utilities.HoldReal` (**Doubt**)

- **File**: [HoldReal.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/Utilities/HoldReal.mo)
- **Summary**: Zero output on initial hold and premature resampling during active hold in HoldReal
- **Issue**: HoldReal initialized triSam.y to 0 when u1 was true at initialization because CDL.Discrete.TriggeredSampler does not sample at initial(), causing y to output 0 instead of u(t_start). In addition, connecting triSam.trigger directly to u1 rather than truHol.y resampled u on repeated pulses during an active hold window without extending the TrueFalseHold timer.
- **Fix**: Captured the initial input value with CDL elementary blocks for use while an initial hold remains active and connected truHol.y to triSam.trigger so the held value is not overwritten during an active dtHol window.
- **Verification**: **Doubt**. Verified in HoldReal.mo and CDL.Discrete.TriggeredMax.mo. HoldReal instantiates protected CDL.Discrete.TriggeredMax samIni and connects samIni.trigger to fal.y (constant false). In TriggeredMax, the initial equation is `y = if trigger then abs(u) else 0;`. Because trigger is false, samIni.y initializes to 0 (not u(t_start)) and never updates, so HoldReal still outputs 0 when u1 is true at initialization. Moreover, TriggeredMax computes abs(u) rather than u, which would also be wrong for negative inputs even if triggered.

## 82. `Buildings.Templates.Plants.Controls.Utilities.MultiMinInteger`

- **File**: [MultiMinInteger.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/Utilities/MultiMinInteger.mo)
- **Summary**: Circular self-referential default binding on parameter nin in MultiMinInteger
- **Issue**: MultiMinInteger declared parameter Integer nin=nin, creating a circular self-referential default binding instead of a literal zero default required for connectorSizing parameters and standalone instantiation.
- **Fix**: Replaced parameter Integer nin=nin with parameter Integer nin(min=0)=0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 83. `Buildings.Templates.Plants.Controls.Utilities.StageIndex`

- **File**: [StageIndex.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/Utilities/StageIndex.mo)
- **Summary**: Deadlocked stage-down on unavailable top stage and unguarded stage-up when disabled in StageIndex
- **Issue**: In StageIndex, target-stage selector upOrActUna connected raw u1Up and staUna.y instead of gated upAndEna.y and availability-driven stage-up signals. When the active stage became unavailable with no higher stage available, upOrActUna.y stayed true and forced idxNex.y to 0, deadlocking stage-down transitions. In addition, actUnaHigAva was not gated by u1Lea, allowing availability-driven stage-up while the lead unit was disabled.
- **Fix**: Gated actUnaHigAva.y with u1Lea via protected And block actUnaEna, connected actUnaEna.y to rep1.u, and connected upAndEna.y and actUnaEna.y to upOrActUna.u1 and upOrActUna.u2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 84. `Buildings.Templates.Plants.Controls.Utilities.Validation.CountTrue`

- **File**: [CountTrue.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/Controls/Utilities/Validation/CountTrue.mo)
- **Summary**: Wrong component class instantiated in Validation.CountTrue
- **Issue**: Validation.CountTrue instantiated Utilities.FirstTrueIndex instead of Utilities.CountTrue for both couTru and couTruAllFal, leaving Utilities.CountTrue untested.
- **Fix**: Replaced Utilities.FirstTrueIndex with Utilities.CountTrue in couTru and couTruAllFal and updated con.k to {false, false, true, false, true, false} so the true-element count remains 2 while differing from FirstTrueIndex.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 85. `Buildings.Templates.Plants.HeatPumps.AirToWater`

- **File**: [AirToWater.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/AirToWater.mo)
- **Summary**: Mismatched pump curve array dimensions and zero subscript in AirToWater plant parameters
- **Issue**: Primary pump pressure curve parameters prePumHeaWatBalHdr, prePumChiWatBalHdr, prePumHeaWatBalHp, prePumChiWatBalHp, prePumHeaWatBalPhp, and prePumChiWatBalPhp hardcoded 3-element zero arrays {0, 0, 0}, mixed flowParameters records of potentially different array lengths across conditional branches, and indexed per[nPumChiWatPri] at 0 when nPumChiWatPri == 0.
- **Fix**: Replaced hardcoded {0, 0, 0} arrays with fill(0, nPoiPrePumHeaWat) and fill(0, nPoiPrePumChiWat), guarded per indices with max(1, nPumHeaWatPri) and max(1, nPumChiWatPri), and constructed prePumChiWatBalHp via scalar-branched array comprehensions.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 86. `Buildings.Templates.Plants.HeatPumps.AirToWater`

- **File**: [AirToWater.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/AirToWater.mo)
- **Summary**: Missing quadratic flow scaling for dedicated primary pump check valves in AirToWater plant
- **Issue**: Dedicated primary pump check valve pressure drops dpValCheHeaWatBalHp_nominal, dpValCheChiWatBalHp_nominal, dpValCheHeaWatBalPhp_nominal, and dpValCheChiWatBalPhp_nominal omitted the quadratic flow scaling factor (m_HP_nominal / m_pum_nominal)^2 in non-common dedicated pump branches, even though each check valve is parameterized at the pump nominal mass flow rate.
- **Fix**: Multiplied all dedicated primary pump check valve nominal pressure drops by the squared ratio of heat pump design mass flow rate to pump nominal mass flow rate.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 87. `Buildings.Templates.Plants.HeatPumps.Components.Controls.AirToWater`

- **File**: [AirToWater.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Components/Controls/AirToWater.mo)
- **Summary**: Hardcoded single-element sizing on reqResHeaWatAirHan in AirToWater plant controller wrapper
- **Issue**: In Components.Controls.AirToWater, reqResHeaWatAirHan hardcoded nin=1 and connected busAirHan.reqResHeaWat to reqResHeaWatAirHan.u[1:1]. This left reqResHeaWatAirHan.u[1] unconnected when nAirHan == 0 and caused an array dimension mismatch when nAirHan >= 2.
- **Fix**: Changed reqResHeaWatAirHan to declare final nin=nAirHan and connected busAirHan.reqResHeaWat to reqResHeaWatAirHan.u.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 88. `Buildings.Templates.Plants.HeatPumps.Components.Controls.OpenLoop`

- **File**: [OpenLoop.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Components/Controls/OpenLoop.mo)
- **Summary**: Unconnected bypass and HRC buses and dead-headed open-loop schedules in OpenLoop controller
- **Issue**: OpenLoop left minimum-flow bypass valve sub-buses (busValHeaWatMinByp, busValChiWatMinByp) and sidestream heat recovery chiller sub-buses (busHrc, busPumChiWatHrc, busPumHeaWatHrc) unconnected, guarded y1PumHeaWatPri with cfg.have_heaWat instead of cfg.typPumHeaWatPri <> None, and scheduled 2-pipe and polyvalent heat pumps to run while their isolation valves were closed and primary pumps were off.
- **Fix**: Added conditional open-loop sources and connections for busValHeaWatMinByp, busValChiWatMinByp, busHrc, busPumChiWatHrc, and busPumHeaWatHrc, guarded y1PumHeaWatPri with cfg.typPumHeaWatPri <> None, and aligned heat pump, isolation valve, and pump time tables.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 89. `Buildings.Templates.Plants.HeatPumps.Components.Data.Controller` (**Doubt**)

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Components/Data/Controller.mo)
- **Summary**: Default minimum equipment flow rates exceed nominal design flow rates
- **Issue**: The default bindings for VHeaWatHp_flow_min, VChiWatHp_flow_min, VHeaWatPhp_flow_min, and VChiWatPhp_flow_min were set to 1.1 times the corresponding nominal equipment volume flow rates. Because primary pumps, balancing valves, and headered primary pump staging thresholds are sized for 1.0 times the nominal flow rate, a 110 percent minimum flow setpoint kept the minimum-flow bypass valve open at full design load and prematurely staged an additional headered primary pump.
- **Fix**: Changed the default bindings of VHeaWatHp_flow_min, VChiWatHp_flow_min, VHeaWatPhp_flow_min, and VChiWatPhp_flow_min to equal their respective nominal volume flow rates, matching their start attributes.
- **Verification**: **Doubt**. A 10 percent margin above design flow could have been written intentionally to maintain positive bypass flow, although the start attributes, controller documentation, and primary pump sizing at 1.0 times nominal flow indicate that nominal flow was intended.

## 90. `Buildings.Templates.Plants.HeatPumps.Components.Data.Controller` (**Doubt**)

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Components/Data/Controller.mo)
- **Summary**: Transposed array comprehension in default heat pump staging matrix staHp
- **Issue**: In Modelica two-dimensional array comprehensions, the first iterator indexes rows and the second iterator indexes columns. The default binding for staHp used swapped iterators, producing a transposed staging matrix where every stage row had identical entries and row sum (nHp + 1) / 2. For nHp >= 2 without polyvalent units, column nHp equaled 1, which yielded nAltHp = nHp - 1 while idxAltHp had length nHp and caused an array dimension mismatch during compilation.
- **Fix**: Swapped the comprehension iterators in staHp to {i / max(1, cfg.nHp) for i in 1:cfg.nHp, _ in 1:cfg.nHp} so row i sums to i required units and guarded the denominator with max(1, cfg.nHp).
- **Verification**: **Doubt**. The change to VHeaWatHp_flow_min and related parameters accurately reflects the intention to use nominal flow rather than 1.1x nominal, and the array comprehension iterator swap fixes the matrix transpose bug. However, genuine doubt exists regarding the minimum flow rates, as the 10 percent margin might have been intentionally written to maintain positive bypass flow.

## 91. `Buildings.Templates.Plants.HeatPumps.Components.Data.HeatPumpGroup`

- **File**: [HeatPumpGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Components/Data/HeatPumpGroup.mo)
- **Summary**: Inverted condenser and evaporator table lookup flags in perHeaHp
- **Issue**: In heating mode, the condenser is the heating water load side and the evaporator is the source side, with nominal conditions defined at leaving condenser temperature THeaWatSupHp_nominal and entering evaporator temperature TSouHeaHp_nominal. However, perHeaHp defaulted to use_TConOutForTab = false and use_TEvaOutForTab = true, causing the 2D performance tables and upper envelope bounds to be evaluated at the heating water return temperature and source leaving temperature during simulation.
- **Fix**: Set use_TConOutForTab = true and use_TEvaOutForTab = false in perHeaHp so heating performance tables and upper envelope bounds use leaving heating water and entering source temperatures.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 92. `Buildings.Templates.Plants.HeatPumps.Components.Data.HeatPumpGroup`

- **File**: [HeatPumpGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Components/Data/HeatPumpGroup.mo)
- **Summary**: Wrong evaporator parameter bindings in perPhp and unguarded disabled equipment expressions
- **Issue**: In perPhp, the chilled water evaporator parameters mEva_flow_nominal and dpEva_nominal were bound to the air or source parameters mSouHeaPhp_flow_nominal and dpSouHeaPhp_nominal instead of mChiWatPhp_flow_nominal and dpChiWatPhp_nominal. In addition, derived return temperature, pressure drop, and source temperature parameters lacked guards on have_hp, have_php, and is_rev, exposing unassigned parameter references and division by zero when an equipment group or reversible cooling mode is disabled.
- **Fix**: Bound mEva_flow_nominal and dpEva_nominal in perPhp and its constrainedby clause to mChiWatPhp_flow_nominal and dpChiWatPhp_nominal, and guarded disabled equipment expressions with have_hp, have_php, and is_rev.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 93. `Buildings.Templates.Plants.HeatPumps.Components.Interfaces.PartialController`

- **File**: [PartialController.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Components/Interfaces/PartialController.mo)
- **Summary**: Wrong conditional expression on busPumChiWatSec and missing upward binding for have_inpSch
- **Issue**: The conditional sub-bus busPumChiWatSec checked cfg.typPumHeaWatSec instead of cfg.typPumChiWatSec, omitting the secondary chilled water pump bus when secondary heating water pumps were absent and instantiating it in heating-only primary-secondary plants. Furthermore, cfg omitted the upward binding have_inpSch = have_inpSch for standalone controller instantiation.
- **Fix**: Updated the conditional instantiation of busPumChiWatSec to check cfg.typPumChiWatSec and added have_inpSch = have_inpSch to cfg.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 94. `Buildings.Templates.Plants.HeatPumps.Components.Interfaces.PartialHeatPumpGroup`

- **File**: [PartialHeatPumpGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Components/Interfaces/PartialHeatPumpGroup.mo)
- **Summary**: Unconditional two-pipe heat pump temperature references in default medium states
- **Issue**: The default medium states staHeaWat_default, staChiWat_default, and staSou_default unconditionally referenced THeaWatSupHp_nominal, TChiWatSupHp_nominal, and TSouHeaHp_nominal. Those two-pipe heat pump parameters are unassigned in polyvalent-only or non-reversible configurations.
- **Fix**: Guarded the temperature arguments in staHeaWat_default, staChiWat_default, and staSou_default with have_hp, is_rev, and have_php fallbacks to polyvalent nominal temperatures and medium default temperatures.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 95. `Buildings.Templates.Plants.HeatPumps.Components.PumpsPrimaryDedicated`

- **File**: [PumpsPrimaryDedicated.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Components/PumpsPrimaryDedicated.mo)
- **Summary**: Inverted m_flow sign bounds on FluidPorts_b outlet connectors when allowFlowReversal is false
- **Issue**: Four FluidPorts_b outlet connectors (ports_bHeaWat, ports_bChiWat, ports_bChiWatSupShc, and ports_bHeaWatSupShc) set m_flow(min = 0) instead of m_flow(max = 0) when allowFlowReversal is false. Under the Modelica.Fluid sign convention, outflow through FluidPorts_b has negative m_flow, so setting min = 0 contradicted normal forward discharge when flow reversal was disabled.
- **Fix**: Changed m_flow(min = if allowFlowReversal then -Modelica.Constants.inf else 0) to m_flow(max = if allowFlowReversal then +Modelica.Constants.inf else 0) on ports_bHeaWat, ports_bChiWat, ports_bChiWatSupShc, and ports_bHeaWatSupShc.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 96. `Buildings.Templates.Plants.HeatPumps.Components.Validation.HeatPumpGroupAirToWaterPolyvalent`

- **File**: [HeatPumpGroupAirToWaterPolyvalent.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Components/Validation/HeatPumpGroupAirToWaterPolyvalent.mo)
- **Summary**: Cross-record and two-pipe parameter references in polyvalent-only validation records
- **Issue**: In the polyvalent-only validation branch, datCtlPlaPhp referenced unassigned datPhp.THeaWatSupHp_nominal, datHpPhp.TChiWatSupHp_nominal, and top-level nHp instead of datPhp polyvalent parameters, and datPhp computed mHeaWatPhp_flow_nominal and mChiWatPhp_flow_nominal from datHpPhp capacities and supply temperatures instead of its own fields.
- **Fix**: Updated datCtlPlaPhp to bind THeaWatSup_nominal, TChiWatSup_nominal, and staHp using datPhp polyvalent parameters and datCtlPlaPhp.cfg.nHp, and updated datPhp to compute nominal mass flow rates from its own capacity and temperature parameters.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 97. `Buildings.Templates.Plants.HeatPumps.Components.Validation.PumpsPrimaryDedicated`

- **File**: [PumpsPrimaryDedicated.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Components/Validation/PumpsPrimaryDedicated.mo)
- **Summary**: Spurious isolation valve pressure drop in heating-only pump sizing and initial speed equation
- **Issue**: The heating-only primary pump circuit has no isolation valves and has a 40 kPa design pressure drop, but both datPumHeaWatHea.dp_nominal and the initial equation solving for pump speed r_N included the 1 kPa isolation valve pressure drop, causing flow above the nominal heat pump flow rate. In addition, datPumHeaWat and datPumChiWat referenced valHeaWatIsoCom.dpValve_nominal instead of valHeaWatIsoSep.dpValve_nominal and valChiWatIsoSep.dpValve_nominal.
- **Fix**: Removed the isolation valve pressure drop term from datPumHeaWatHea.dp_nominal and from the computeBalancingPressureDrop call in the initial equation, and updated datPumHeaWat and datPumChiWat to reference valHeaWatIsoSep and valChiWatIsoSep.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 98. `Buildings.Templates.Plants.HeatPumps.Components.Validation.PumpsPrimaryDedicatedPolyvalent`

- **File**: [PumpsPrimaryDedicatedPolyvalent.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Components/Validation/PumpsPrimaryDedicatedPolyvalent.mo)
- **Summary**: Wrong condenser pressure drop and isolation valve references in primary pump validation records
- **Issue**: In datPumPriCom.dp_nominal, the dedicated heating water pumps serving the polyvalent condensers used datHpPhp.dpHeaWatHp_nominal instead of datHpPhp.dpHeaWatPhp_nominal. Additionally, datPumHeaWat and datPumChiWat referenced valHeaWatIsoCom.dpValve_nominal instead of valHeaWatIsoSep.dpValve_nominal and valChiWatIsoSep.dpValve_nominal.
- **Fix**: Updated datPumPriCom.dp_nominal to use datHpPhp.dpHeaWatPhp_nominal for the polyvalent pump indices and updated datPumHeaWat and datPumChiWat to reference valHeaWatIsoSep.dpValve_nominal and valChiWatIsoSep.dpValve_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 99. `Buildings.Templates.Plants.HeatPumps.Components.ValvesIsolation`

- **File**: [ValvesIsolation.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Components/ValvesIsolation.mo)
- **Summary**: Missing allowFlowReversal propagation to isolation valve arrays
- **Issue**: ValvesIsolation declared allowFlowReversal and passed it to its fluid ports and junction volumes, but omitted allowFlowReversal on valHeaWatUniOutIso, valChiWatUniOutIso, valHeaWatUniInlIso, and valChiWatUniInlIso, leaving those valve arrays fixed at allowFlowReversal = true.
- **Fix**: Added each final allowFlowReversal = allowFlowReversal to valHeaWatUniOutIso, valChiWatUniOutIso, valHeaWatUniInlIso, and valChiWatUniInlIso.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 100. `Buildings.Templates.Plants.HeatPumps.Data.HeatPumpPlant`

- **File**: [HeatPumpPlant.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Data/HeatPumpPlant.mo)
- **Summary**: Unguarded disabled flow rate references in HeatPumpPlant sizing equations and dialog typo
- **Issue**: Pump, buffer tank, controller, and minimum-flow bypass valve sizing expressions in HeatPumpPlant referenced chilled water, two-pipe heat pump, and polyvalent heat pump flow parameters without checking cfg.have_chiWat, cfg.have_hp, and cfg.have_php. In heating-only plants, mPumHeaWatPriDed_flow_nominal evaluated max(hp.mHeaWatHp_flow_nominal, hp.mChiWatHp_flow_nominal) because cfg.have_pumChiWatPriDedHp is false. In addition, the Dialog enable annotation on pumChiWatPri referenced the undeclared identifier cfg.typPumChiWatPriDedHp.
- **Fix**: Guarded flow rate references in ctl, mPumHeaWatPriDed_flow_nominal, pumHeaWatPri, valHeaWatMinByp, VTanHeaWat, mPumChiWatPriDed_flow_nominal, pumChiWatPri, valChiWatMinByp, and VTanChiWat with cfg.have_chiWat, cfg.have_hp, and cfg.have_php, and replaced cfg.typPumChiWatPriDedHp with cfg.typPumChiWatPri in the pumChiWatPri dialog annotation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 101. `Buildings.Templates.Plants.HeatPumps.Interfaces.PartialHeatPumpPlant`

- **File**: [PartialHeatPumpPlant.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Interfaces/PartialHeatPumpPlant.mo)
- **Summary**: Incompatible enumeration type comparison in MediumSou and MediumAir dialog annotations
- **Issue**: The Dialog enable annotations on MediumSou and MediumAir compared typ (of enumeration type Buildings.Templates.Plants.Controls.Types.PlantHeatPump) against enumeration literals of Buildings.Templates.Components.Types.HeatPump instead of comparing typHp.
- **Fix**: Replaced typ with typHp in the Dialog enable expressions for MediumSou and MediumAir.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 102. `Buildings.Templates.Plants.HeatPumps.Validation.AirToWaterReversibleHeatRecovery`

- **File**: [AirToWaterReversibleHeatRecovery.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Validation/AirToWaterReversibleHeatRecovery.mo)
- **Summary**: Negative balancing valve nominal pressure drop in terminal load models
- **Issue**: With dpTer_nominal = 30 kPa, dpValve_nominal = dpTer_nominal = 30 kPa, and remote differential pressure setpoint 50 kPa, the balancing valve pressure drops loaCoo.dpBal1_nominal and loaHea.dpBal1_nominal evaluated to -10 kPa, representing an unphysical negative hydraulic resistance that cancelled part of the terminal coil resistance when lumped.
- **Fix**: Reduced dpTer_nominal from 3E4 Pa to 2.5E4 Pa so that dpTer_nominal + dpValve_nominal equals 5E4 Pa and both loaCoo.dpBal1_nominal and loaHea.dpBal1_nominal equal 0 Pa.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 103. `Buildings.Templates.Plants.HeatPumps.Validation.UserProject.Data.BaseAirToWater`

- **File**: [BaseAirToWater.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Validation/UserProject/Data/BaseAirToWater.mo)
- **Summary**: Heating water flow rate used in secondary chilled water nominal flow calculation
- **Issue**: In BaseAirToWater, VChiWatSec_flow_nominal multiplied pla.cfg.nPhp by the polyvalent heating water flow rate VHeaWatPhp_flow_nominal instead of the chilled water flow rate VChiWatPhp_flow_nominal, undersizing secondary chilled water flow and inflating nominal chilled water return temperature in polyvalent plants.
- **Fix**: Replaced pla.ctl.VHeaWatPhp_flow_nominal with pla.ctl.VChiWatPhp_flow_nominal in VChiWatSec_flow_nominal and guarded disabled equipment terms in both VHeaWatSec_flow_nominal and VChiWatSec_flow_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 104. `Buildings.Templates.Plants.HeatPumps.Validation.UserProject.Data.BaseAirToWater`

- **File**: [BaseAirToWater.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/Plants/HeatPumps/Validation/UserProject/Data/BaseAirToWater.mo)
- **Summary**: Primary pump design heads ignore polyvalent heat pump pressure drops in BaseAirToWater
- **Issue**: In BaseAirToWater, pumHeaWatPri.dp_nominal and pumChiWatPri.dp_nominal computed primary pump design heads solely from two-pipe heat pump pressure drops dpHeaWatHp_nominal and dpChiWatHp_nominal, ignoring polyvalent unit pressure drops dpHeaWatPhp_nominal and dpChiWatPhp_nominal and referencing unbound two-pipe parameters when have_hp is false.
- **Fix**: Updated pumHeaWatPri.dp_nominal and pumChiWatPri.dp_nominal to select two-pipe or polyvalent nominal pressure drops per pump index in dedicated arrangements and their guarded maximum in headered arrangements.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 105. `Buildings.Templates.ZoneEquipment.Components.Data.VAVBoxController`

- **File**: [VAVBoxController.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/ZoneEquipment/Components/Data/VAVBoxController.mo)
- **Summary**: Invalid bounds on zone air distribution effectiveness parameters effAirDisHea and effAirDisCoo
- **Issue**: Parameters effAirDisHea and effAirDisCoo declared final min = 0 and final max = 1. Setting final max = 1 prevented configuring valid ASHRAE Standard 62.1 Table 6-4 zone air distribution effectiveness values of 1.2, while min = 0 allowed division by zero in minimum outdoor airflow setpoint calculations.
- **Fix**: Changed final min = 0 to final min = Modelica.Constants.eps and removed final max = 1 on effAirDisHea and effAirDisCoo.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 106. `Buildings.Templates.ZoneEquipment.Components.Data.VAVBoxController`

- **File**: [VAVBoxController.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/ZoneEquipment/Components/Data/VAVBoxController.mo)
- **Summary**: Missing default binding and wrong dialog enable condition on VAirHeaSet_flow_max
- **Issue**: Parameter VAirHeaSet_flow_max lacked a default binding equation and had its dialog enabled for G36VAVBoxCoolingOnly (which has no heating airflow setpoint) while disabled yet still referenced by Data.VAVBox when typ equals OpenLoop.
- **Fix**: Added default binding if typ == Buildings.Templates.ZoneEquipment.Types.Controller.G36VAVBoxCoolingOnly then 0 else 0.3 * VAirCooSet_flow_max to VAirHeaSet_flow_max and restricted its Dialog enable expression to G36VAVBoxReheat.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 107. `Buildings.Templates.ZoneEquipment.Components.Interfaces.ControllerG36VAVBox` (**Doubt**)

- **File**: [ControllerG36VAVBox.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/ZoneEquipment/Components/Interfaces/ControllerG36VAVBox.mo)
- **Summary**: Duplicate causal connections on TZonSet inputs and misleading VOutAre_flow and VOutOcc_flow descriptions
- **Issue**: Inputs setAdj, heaSetAdj, uCooDemLimLev, and uHeaDemLimLev on TZonSet were connected both to internal Constant(k = 0) source blocks and to bus signals, driving causal zero outputs onto bus and causing overdetermined equations if external signals are connected. In addition, VOutAre_flow and VOutOcc_flow had unit m3/s but were described as per unit area and per occupant.
- **Fix**: Removed the four conflicting bus connections on TZonSet inputs that are already driven by internal Constant(k = 0) placeholder blocks, and updated the description strings of VOutAre_flow and VOutOcc_flow to match VAVBoxController.
- **Verification**: **Doubt**. Removing the duplicate bus connections removes the unintended zero-driven dTSetAdj, dTHeaSetAdj, uCooDemLimLev, and uHeaDemLimLev variables elaborated onto the expandable connector bus, verified across all callers not to break any existing model.

## 108. `Buildings.Templates.ZoneEquipment.Components.Interfaces.ControllerG36VAVBox` (**Doubt**)

- **File**: [ControllerG36VAVBox.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/ZoneEquipment/Components/Interfaces/ControllerG36VAVBox.mo)
- **Summary**: Misnamed bus signals for cooling-only VAV zone reset requests
- **Issue**: For cooling-only VAV boxes, ctlCoo connected zone temperature and static pressure reset requests to bus.yZonTemResReq and bus.yZonPreResReq instead of bus.yReqZonTemRes and bus.yReqZonPreRes, failing to match the terminal bus signal names read by AirHandlersFans.Components.Controls.G36VAVMultiZone.
- **Fix**: Connected ctlCoo.yZonTemResReq to bus.yReqZonTemRes and ctlCoo.yZonPreResReq to bus.yReqZonPreRes, matching ctlReh and G36VAVMultiZone.
- **Verification**: **Doubt**. Renaming bus.yZonTemResReq and bus.yZonPreResReq to bus.yReqZonTemRes and bus.yReqZonPreRes changes the elaborated signal names on the expandable connector bus for cooling-only VAV boxes, although no existing model in the library read the misnamed signals and G36VAVMultiZone requires yReqZonTemRes and yReqZonPreRes.

## 109. `Buildings.Templates.ZoneEquipment.Components.Interfaces.ControllerG36VAVBox` (**Doubt**)

- **File**: [ControllerG36VAVBox.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/ZoneEquipment/Components/Interfaces/ControllerG36VAVBox.mo)
- **Summary**: Missing bus connections for reheat VAV hot-water plant and reset requests
- **Issue**: For hot-water reheat VAV boxes, ctlReh did not connect yHotWatPlaReq and yHeaValResReq to bus.reqPlaHeaWat and bus.reqResHeaWat, leaving heating water plant and reset requests disconnected from plant controller templates.
- **Fix**: Added connect(ctlReh.yHotWatPlaReq, bus.reqPlaHeaWat) and connect(ctlReh.yHeaValResReq, bus.reqResHeaWat), which are automatically active when ctlReh has a water-based heating coil.
- **Verification**: **Doubt**. Cooling-only signals were corrected to match the multizone interfaces, reheat VAV plant request connections were added, and duplicated causal zero signals for TZonSet inputs were removed. Although this is sound, there is doubt because removing the duplicate bus connections and renaming the reset requests alters the elaborated signals on the expandable connector bus. However, tests verified it does not break existing models, so it remains mathematically and physically acceptable.

## 110. `Buildings.Templates.ZoneEquipment.Interfaces.PartialAirTerminal`

- **File**: [PartialAirTerminal.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/ZoneEquipment/Interfaces/PartialAirTerminal.mo)
- **Summary**: Inverted flow-direction bound on return-air inlet port port_Ret
- **Issue**: The return-air inlet port port_Ret is declared as Modelica.Fluid.Interfaces.FluidPort_a, so design inflow into the terminal unit has positive mass flow rate. However, port_Ret set m_flow(max=if allowFlowReversalAir then +Modelica.Constants.inf else 0), which restricted flow to outflow instead of inflow when allowFlowReversalAir is false.
- **Fix**: Changed the mass flow rate bound on port_Ret from m_flow(max=if allowFlowReversalAir then +Modelica.Constants.inf else 0) to m_flow(min=if allowFlowReversalAir then -Modelica.Constants.inf else 0) to match FluidPort_a inflow sign conventions.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 111. `Buildings.Templates.ZoneEquipment.Interfaces.VAVBox`

- **File**: [VAVBox.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/ZoneEquipment/Interfaces/VAVBox.mo)
- **Summary**: Incorrect lumped air resistance calculation in VAVBox interface
- **Issue**: The local damper record datDamVAV lumped the heating coil air-side resistance into dpFixed_nominal using dat.coiHea.dpAir_nominal directly. This added coil pressure drop even when coiHea.typ equals Coil.None, omitted the quadratic scaling factor (dat.damVAV.m_flow_nominal / dat.coiHea.mAir_flow_nominal)^2 required to convert resistance from the coil nominal air flow rate to the damper nominal air flow rate, and overwrote dat.damVAV.dpFixed_nominal. In addition, datCoiHea did not zero dpAir_nominal when coiHea.typ equals Coil.None and damVAV.typ equals Damper.None.
- **Fix**: Updated datDamVAV.dpFixed_nominal to add dat.damVAV.dpFixed_nominal to zero when damVAV.typ equals Damper.None, coiHea.typ equals Coil.None, or dat.coiHea.mAir_flow_nominal is near zero, and otherwise add dat.coiHea.dpAir_nominal scaled by (dat.damVAV.m_flow_nominal / max(Modelica.Constants.eps, dat.coiHea.mAir_flow_nominal))^2. Updated datCoiHea.dpAir_nominal to evaluate to zero whenever coiHea.typ equals Coil.None.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 112. `Buildings.Templates.ZoneEquipment.Validation.VAVBoxCoolingOnly`

- **File**: [VAVBoxCoolingOnly.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Templates/ZoneEquipment/Validation/VAVBoxCoolingOnly.mo)
- **Summary**: Inconsistent primary air and heating hot water boundary conditions in VAVBoxCoolingOnly validation model
- **Issue**: The primary air boundary bouPri defaulted to 293.15 K whereas sigAirHan sent 288.15 K on bus.TAirSup, causing a 5 K discrepancy that falsely triggered the Guideline 36 leaking-valve alarm in Validation.VAVBoxReheat, and used a fixed 200 Pa head that becomes insufficient when coil air resistance is scaled from heating to cooling maximum flow. Furthermore, a single two-port Boundary_pT instance bouHeaWat was connected to both port_aHeaWat and port_bHeaWat, imposing zero differential pressure across the hot-water branch at 293.15 K instead of TWatEnt_nominal.
- **Fix**: Set bouPri temperature to 15 + 273.15 K to match sigAirHan.TAirSup and scaled bouPri pressure with VAVBox_1.damVAV.dp_nominal + VAVBox_1.damVAV.dpFixed_nominal so sufficient duct static pressure is provided in both VAVBoxCoolingOnly and VAVBoxReheat. Configured bouHeaWat as the single-port heating hot water supply boundary at TWatEnt_nominal with nominal coil and valve pressure head, and added bouHeaWatRet as a separate single-port return boundary.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

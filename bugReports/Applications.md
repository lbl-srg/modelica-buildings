# Physics and Mathematics Bug Report for `Buildings.Applications`

This report documents 33 physics, mathematics, dimensional, and control issues identified and corrected across 30 Modelica files in `Buildings.Applications`. Independent verification was performed using separate LLM models (`pro` and `flash`) alongside OpenModelica `checkModel` validation.

## 1. `Buildings.Applications.BaseClasses.Controls.VariableSpeedPumpStage`

- **File**: [VariableSpeedPumpStage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/BaseClasses/Controls/VariableSpeedPumpStage.mo)
- **Summary**: Missing plant enable check in stage-up transition and delayed plant shutdown in VariableSpeedPumpStage
- **Issue**: Transition con2 omits the plant enable signal on, which allows staging from one pump to two pumps while on is false. In addition, VariableSpeedPumpStage routes on == false only through timed transitions con3 and con4, which keeps pumps enabled for up to 2*tWai after plant shutdown.
- **Fix**: Added on == true to con2.condition and gated addInt.y with a protected integer switch intSwi controlled by on so that y becomes zero immediately when on is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 2. `Buildings.Applications.BaseClasses.Equipment.FlowMachine_m`

- **File**: [FlowMachine_m.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/BaseClasses/Equipment/FlowMachine_m.mo)
- **Summary**: Continuous flow control input discarded by binary valve switch connection in FlowMachine_m
- **Issue**: FlowMachine_m connects the binary isolation valve switch output swi.y directly to gaiM_flow.u. Because swi.y outputs 1.0 whenever hys.y is true, the continuous normalized flow input u is discarded and every enabled pump is forced to 100 percent nominal mass flow rate.
- **Fix**: Added a protected Multiply block mul that multiplies swi.y with the continuous input u and connected mul.y to gaiM_flow.u.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 3. `Buildings.Applications.BaseClasses.Equipment.FlowMachine_y`

- **File**: [FlowMachine_y.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/BaseClasses/Equipment/FlowMachine_y.mo)
- **Summary**: Continuous speed control input discarded by binary valve switch connection in FlowMachine_y
- **Issue**: FlowMachine_y connects the binary isolation valve switch output swi.y directly to pum.y. Because swi.y outputs 1.0 whenever hys.y is true, the continuous speed input u is discarded and every enabled variable-speed pump is forced to full speed.
- **Fix**: Added a protected Multiply block mul that multiplies swi.y with the continuous input u and connected mul.y to pum.y.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 4. `Buildings.Applications.BaseClasses.Equipment.Validation.ElectricChillerParallel`

- **File**: [ElectricChillerParallel.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/BaseClasses/Equipment/Validation/ElectricChillerParallel.mo)
- **Summary**: Swapped condenser and evaporator nominal mass flow rates in ElectricChillerParallel validation model
- **Issue**: In ElectricChillerParallel, side 1 is the condenser loop and side 2 is the evaporator loop. Component chiPar assigns m1_flow_nominal = mEva_flow_nominal and m2_flow_nominal = mCon_flow_nominal, which swaps condenser and evaporator nominal mass flow rates.
- **Fix**: Assigned m1_flow_nominal = mCon_flow_nominal and m2_flow_nominal = mEva_flow_nominal in chiPar.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 5. `Buildings.Applications.BaseClasses.Equipment.Validation.PumpParallel`

- **File**: [PumpParallel.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/BaseClasses/Equipment/Validation/PumpParallel.mo)
- **Summary**: Out-of-bounds and dimensionally inconsistent hysteresis thresholds in PumpParallel validation model
- **Issue**: Parameters thr1 = 1E-4 and thr2 = thr1*m_flow_nominal violate the minimum bound threshold(min=0.01) of PartialPumpParallel. In addition, thr2 multiplies a dimensionless hysteresis threshold by m_flow_nominal even though FlowMachine_m.u is dimensionless.
- **Fix**: Set thr1 = 0.05 and thr2 = thr1 so both hysteresis thresholds are dimensionless and satisfy the minimum bound.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 6. `Buildings.Applications.DataCenters.ChillerCooled.Controls.ChillerStage`

- **File**: [ChillerStage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Controls/ChillerStage.mo)
- **Summary**: Simultaneous stage-up and stage-down conditions and missing mode exit check in ChillerStage
- **Issue**: Transition con3 uses logical or instead of logical and between the low-load and low-temperature conditions, which makes stage-up con2 and stage-down con3 simultaneously true at high load when two chillers maintain TCHWSup at setpoint. Transition con3 also omits a cooling mode check to stage chillers down when leaving FullMechanical mode.
- **Fix**: Changed con3.condition to require both low cooling load and low chilled water supply temperature or a cooling mode other than FullMechanical, and updated con4.condition to cooMod <= FreeCooling.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 7. `Buildings.Applications.DataCenters.ChillerCooled.Controls.ConstantSpeedPumpStage`

- **File**: [ConstantSpeedPumpStage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Controls/ConstantSpeedPumpStage.mo)
- **Summary**: Unreachable off state and missing plant-off transitions in ConstantSpeedPumpStage
- **Issue**: Transition con4 checks cooMod == FreeCooling while higher-priority transition con2 checks cooMod == FreeCooling or PartialMechanical or FullMechanical with numOnChi > 1. As a result, con4 is unreachable and the state graph never returns to off when the plant turns off or when zero chillers run in FullMechanical mode.
- **Fix**: Updated con1, con2, con3, and con4 conditions to require on for staging up and to transition down to oneOn and off when not on, when cooMod < FreeCooling, or when FullMechanical mode has fewer running chillers.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 8. `Buildings.Applications.DataCenters.ChillerCooled.Controls.CoolingMode`

- **File**: [CoolingMode.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Controls/CoolingMode.mo)
- **Summary**: Swapped deadband terms deaBan1 and deaBan3 in CoolingMode documentation equations
- **Issue**: The documentation equations in CoolingMode use deaBan1 for enabling the waterside economizer and deaBan3 for enabling the chiller, which is swapped relative to transitions con1 and con3 and the parameter descriptions.
- **Fix**: Swapped deaBan1 and deaBan3 in the waterside economizer enable and chiller enable inequalities in the documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 9. `Buildings.Applications.DataCenters.ChillerCooled.Controls.CoolingModeNonIntegrated`

- **File**: [CoolingModeNonIntegrated.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Controls/CoolingModeNonIntegrated.mo)
- **Summary**: Overly restrictive chiller count check in CoolingModeNonIntegrated transition to free cooling
- **Issue**: Transition con2 checks numOnChi == 1 instead of numOnChi < 2, which blocks switching from FullMechanical to FreeCooling when zero chillers are running and contradicts the documentation. The documentation inequalities also omit the deadband deaBan.
- **Fix**: Changed numOnChi == 1 to numOnChi < 2 in con2.condition and updated the documentation inequalities to include deaBan.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 10. `Buildings.Applications.DataCenters.ChillerCooled.Controls.Reheat`

- **File**: [Reheat.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Controls/Reheat.mo)
- **Summary**: Wrong quantity attribute ThermodynamicTemperature on temperature difference input dT in Reheat
- **Issue**: Input connector dT represents a temperature difference in Kelvin and is compared against TemperatureDifference parameters dTSwi and dTDeaBan, but declares final quantity = ThermodynamicTemperature instead of TemperatureDifference.
- **Fix**: Changed the quantity attribute of RealInput dT from ThermodynamicTemperature to TemperatureDifference.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 11. `Buildings.Applications.DataCenters.ChillerCooled.Controls.Validation.Reheat`

- **File**: [Reheat.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Controls/Validation/Reheat.mo)
- **Summary**: Double-subtracted threshold and negative valve position input in Reheat validation model
- **Issue**: The validation model subtracts set1 = 0.2 from sig1 before connecting to heaCon.yVal(min=0, max=1), even though heaCon already compares yVal against yValSwi = 0.2. This subtracts the threshold twice and drives heaCon.yVal down to -0.2.
- **Fix**: Removed set1 and add1 and connected sig1.y directly to heaCon.yVal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 12. `Buildings.Applications.DataCenters.ChillerCooled.Equipment.BaseClasses.PartialChillerWSE`

- **File**: [PartialChillerWSE.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Equipment/BaseClasses/PartialChillerWSE.mo)
- **Summary**: Missing propagation of dpThrWayVal_nominal to waterside economizer in PartialChillerWSE
- **Issue**: PartialChillerWSE extends ThreeWayValveParameters and propagates all three-way valve parameters to component wse except dpThrWayVal_nominal, leaving wse.dpThrWayVal_nominal fixed at its default value.
- **Fix**: Added final dpThrWayVal_nominal = dpThrWayVal_nominal to component wse in PartialChillerWSE.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 13. `Buildings.Applications.DataCenters.ChillerCooled.Equipment.BaseClasses.PartialControllerInterface`

- **File**: [PartialControllerInterface.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Equipment/BaseClasses/PartialControllerInterface.mo)
- **Summary**: Dimensionally inconsistent unit attribute on temperature controller gain k in PartialControllerInterface
- **Issue**: Controller gain k in PartialControllerInterface maps a temperature control error in Kelvin to a dimensionless valve position in 0..1, so declaring unit = 1 on k is dimensionally inconsistent and differs from Buildings.Controls.Continuous.LimPID.
- **Fix**: Removed unit = 1 from parameter k in PartialControllerInterface to match Buildings.Controls.Continuous.LimPID.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 14. `Buildings.Applications.DataCenters.ChillerCooled.Equipment.BaseClasses.PartialCoolingCoilHumidifyingHeating`

- **File**: [PartialCoolingCoilHumidifyingHeating.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Equipment/BaseClasses/PartialCoolingCoilHumidifyingHeating.mo)
- **Summary**: Wrong conditional expression on continuous fan input uFan in PartialCoolingCoilHumidifyingHeating
- **Issue**: Conditional input uFan uses the condition not inputType == InputType.Stages, which remains active when inputType == InputType.Constant even though fan.y in SpeedControlled_y is only active when inputType == InputType.Continuous. This leaves uFan unconnected when inputType == InputType.Constant.
- **Fix**: Changed the conditional declaration of uFan to if inputType == Buildings.Fluid.Types.InputType.Continuous.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 15. `Buildings.Applications.DataCenters.ChillerCooled.Equipment.BaseClasses.PartialHeatExchanger`

- **File**: [PartialHeatExchanger.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Equipment/BaseClasses/PartialHeatExchanger.mo)
- **Summary**: Three-way valve nominal pressure drop parameter dpThrWayVal_nominal ignored in PartialHeatExchanger
- **Issue**: The model inherits parameter dpThrWayVal_nominal from ThreeWayValveParameters, yet it declared dpValve_nominal with a hardcoded default of 6000 Pa and passed dpValve_nominal to thrWayVal. As a result, setting dpThrWayVal_nominal on PartialHeatExchanger, HeatExchanger_TSet, or WatersideEconomizer had no effect on the three-way valve flow coefficient.
- **Fix**: Set the default value of dpValve_nominal to dpThrWayVal_nominal in PartialHeatExchanger so that dpThrWayVal_nominal propagates to thrWayVal while preserving the public parameter interface.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 16. `Buildings.Applications.DataCenters.ChillerCooled.Equipment.BaseClasses.PartialParallelElectricEIR`

- **File**: [PartialParallelElectricEIR.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Equipment/BaseClasses/PartialParallelElectricEIR.mo)
- **Summary**: Chiller flow exponents n1 and n2 ignored in PartialParallelElectricEIR
- **Issue**: Flow exponents n1 and n2 were passed to chi, where dp1_nominal and dp2_nominal were set to zero, while the nominal chiller pressure drops were assigned to dpFixed_nominal on isolation valves val1 and val2. Because PartialTwoWayValve hardcodes a quadratic resistance law with exponent 2, setting n1 or n2 different from 2 had no effect on the chiller pressure drop.
- **Fix**: Assigned dp1_nominal and dp2_nominal to chi instead of val1 and val2 whenever n1 or n2 differs from 2, while retaining dpFixed_nominal on val1 and val2 for the default turbulent case n1=2 and n2=2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 17. `Buildings.Applications.DataCenters.ChillerCooled.Equipment.CoolingCoilHumidifyingHeating`

- **File**: [CoolingCoilHumidifyingHeating.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Equipment/CoolingCoilHumidifyingHeating.mo)
- **Summary**: Reheater inlet temperature computed at AHU outlet port_b2 instead of upstream of eleHea
- **Issue**: Reheater inlet temperature T_inflow_hea was computed at AHU discharge port port_b2 downstream of both eleHea and fan rather than at the reheater inlet. Once eleHea turned on and heated the air stream, the elevated outlet temperature caused heaCon to switch eleHea off repeatedly in a limit cycle.
- **Fix**: Inserted protected steady-state temperature sensor senTemHea between hum.port_b and eleHea.port_a and assigned T_inflow_hea to senTemHea.T.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 18. `Buildings.Applications.DataCenters.ChillerCooled.Equipment.ElectricHeater`

- **File**: [ElectricHeater.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Equipment/ElectricHeater.mo)
- **Summary**: Missing propagation of flow exponent n to Heater_T in ElectricHeater
- **Issue**: ElectricHeater extends TwoPortFlowResistanceParameters and exposes flow exponent n, but omitted final n=n on subcomponent hea, causing n to be ignored when dp_nominal is positive and n differs from 2.
- **Fix**: Added final n=n to subcomponent hea in ElectricHeater while retaining the documented 273.15 K off-state setpoint to avoid spurious heating during downward inlet temperature transients.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 19. `Buildings.Applications.DataCenters.ChillerCooled.Equipment.IntegratedPrimaryLoadSide`

- **File**: [IntegratedPrimaryLoadSide.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Equipment/IntegratedPrimaryLoadSide.mo)
- **Summary**: Waterside economizer valve nominal flow rate m_flow_nominal[4] set to chiller flow rate in IntegratedPrimaryLoadSide
- **Issue**: Element 4 of ValvesParameters.m_flow_nominal sizes the waterside economizer chilled-water isolation valve wse.val2, which has nominal flow rate m2_flow_wse_nominal, but was set to m2_flow_chi_nominal.
- **Fix**: Changed m_flow_nominal[4] from m2_flow_chi_nominal to m2_flow_wse_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 20. `Buildings.Applications.DataCenters.ChillerCooled.Equipment.IntegratedPrimaryPlantSide`

- **File**: [IntegratedPrimaryPlantSide.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Equipment/IntegratedPrimaryPlantSide.mo)
- **Summary**: Wrong valve nominal flow rates in m_flow_nominal and missing Medium2 initialization propagation on jun3 in IntegratedPrimaryPlantSide
- **Issue**: Elements 3, 4, and 6 of ValvesParameters.m_flow_nominal correspond to wse.val1, wse.val2, and val6, but were set to chiller flow rates m1_flow_chi_nominal and m2_flow_chi_nominal instead of m1_flow_wse_nominal and m2_flow_wse_nominal. In addition, junction jun3 hardcoded FixedInitial dynamics without propagating Medium2 start values or respecting SteadyState energyDynamics.
- **Fix**: Set m_flow_nominal[3], m_flow_nominal[4], and m_flow_nominal[6] to m1_flow_wse_nominal, m2_flow_wse_nominal, and m2_flow_wse_nominal, and propagated Medium2 start values and SteadyState energyDynamics handling to jun3.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 21. `Buildings.Applications.DataCenters.ChillerCooled.Equipment.IntegratedPrimarySecondary`

- **File**: [IntegratedPrimarySecondary.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Equipment/IntegratedPrimarySecondary.mo)
- **Summary**: Missing use_strokeTime propagation to primary pumps and wrong m_flow_nominal[3] in IntegratedPrimarySecondary
- **Issue**: Subcomponent pum omitted final use_strokeTime=use_strokeTime, leaving pump isolation valves filtered from closed initial state yValPum_start=0 even when use_strokeTime=false and causing FlowControlled_m_flow pumps to force flow against closed valves. In addition, m_flow_nominal[3] used m1_flow_chi_nominal instead of m1_flow_wse_nominal for wse.val1.
- **Fix**: Added final use_strokeTime=use_strokeTime to pum and changed m_flow_nominal[3] from m1_flow_chi_nominal to m1_flow_wse_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 22. `Buildings.Applications.DataCenters.ChillerCooled.Equipment.Validation.BaseClasses.PartialAirHandlerMassFlow`

- **File**: [PartialAirHandlerMassFlow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Equipment/Validation/BaseClasses/PartialAirHandlerMassFlow.mo)
- **Summary**: Water temperature sensors use air nominal flow rate in PartialAirHandlerMassFlow
- **Issue**: Water-side temperature sensors temSenWat1 and temSenWat2 on Medium1 used air-side nominal mass flow rate m2_flow_nominal instead of water-side nominal mass flow rate m1_flow_nominal.
- **Fix**: Changed m_flow_nominal on temSenWat1 and temSenWat2 from m2_flow_nominal to m1_flow_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 23. `Buildings.Applications.DataCenters.ChillerCooled.Equipment.Validation.WatersideEconomizer`

- **File**: [WatersideEconomizer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Equipment/Validation/WatersideEconomizer.mo)
- **Summary**: Mass flow sources deadhead against closed WSE shutoff valves and TSet is unreachable in WatersideEconomizer validation
- **Issue**: Ideal mass flow sources sou1 and sou2 forced constant nominal flow rates through closed WSE isolation valves after t=7200 s, producing unphysical pressure drops near 6e11 Pa and continued heat transfer while off. Furthermore, TSet.k equal to 13.56 degC was below the minimum achievable leaving temperature of 15.28 degC, saturating the PI controller throughout.
- **Fix**: Replaced MassFlowSource_T components sou1 and sou2 with pressure boundary conditions Boundary_pT sized for the nominal branch pressure drops, and increased TSet.k to 273.15 + 16.56 K within the controllable range.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 24. `Buildings.Applications.DataCenters.ChillerCooled.Equipment.WatersideEconomizer`

- **File**: [WatersideEconomizer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Equipment/WatersideEconomizer.mo)
- **Summary**: Heat exchanger pressure drop placed in series with bypass leg and dpThrWayVal_nominal not propagated to heaExc.dpValve_nominal in WatersideEconomizer
- **Issue**: When use_controller=true, placing dp2_nominal on val2.dpFixed_nominal downstream of heaExc instead of on heaExc.dp2_nominal put the heat exchanger pressure drop in series with the three-way valve bypass leg and distorted three-way valve authority. In addition, heaExc omitted final dpValve_nominal=dpThrWayVal_nominal.
- **Fix**: Assigned dp2_nominal to heaExc.dp2_nominal when use_controller is true and to val2.dpFixed_nominal when use_controller is false, and passed final dpValve_nominal=dpThrWayVal_nominal to heaExc.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 25. `Buildings.Applications.DataCenters.ChillerCooled.Examples.BaseClasses.PartialDataCenter`

- **File**: [PartialDataCenter.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Examples/BaseClasses/PartialDataCenter.mo)
- **Summary**: Negative outlet port flow in mPum_flow and swapped air temperatures in lmtd in PartialDataCenter
- **Issue**: Expression mPum_flow used outlet port flow chiWSE.port_b2.m_flow, which is negative in forward flow and upstream of the primary-secondary decoupler, preventing the second variable-speed pump from staging on in VariableSpeedPumpStage. In addition, UA_nominal called lmtd(6.67, 11.56, 12, 25) with air inlet and outlet temperatures swapped, computing parallel-flow LMTD instead of counter-flow LMTD.
- **Fix**: Changed mPum_flow to use positive forward flow ahu.port_a1.m_flow and swapped the third and fourth arguments of lmtd to lmtd(6.67, 11.56, 25, 12).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 26. `Buildings.Applications.DataCenters.ChillerCooled.Examples.IntegratedPrimaryLoadSideEconomizer`

- **File**: [IntegratedPrimaryLoadSideEconomizer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Examples/IntegratedPrimaryLoadSideEconomizer.mo)
- **Summary**: Chiller load calculation reads isolated WSE sensor in FullMechanical mode in IntegratedPrimaryLoadSideEconomizer
- **Issue**: Chiller cooling load expression cooLoaChi used chiWSE.TCHWSupWSE even in FullMechanical mode when the waterside economizer is isolated behind closed shutoff valves and bypassed through val5 at temperature TCHWRet.T.
- **Fix**: Updated cooLoaChi to use TCHWRet.T when cooModCon.y equals FullMechanical and chiWSE.TCHWSupWSE otherwise.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 27. `Buildings.Applications.DataCenters.ChillerCooled.Examples.IntegratedPrimarySecondaryEconomizer`

- **File**: [IntegratedPrimarySecondaryEconomizer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/ChillerCooled/Examples/IntegratedPrimarySecondaryEconomizer.mo)
- **Summary**: Chiller load calculation reads isolated WSE sensor in FullMechanical mode in IntegratedPrimarySecondaryEconomizer
- **Issue**: Chiller cooling load expression cooLoaChi used chiWSE.TCHWSupWSE even in FullMechanical mode when the waterside economizer is isolated behind closed shutoff valves and bypassed through val5 at temperature TCHWRet.T.
- **Fix**: Updated cooLoaChi to use TCHWRet.T when cooModCon.y equals FullMechanical and chiWSE.TCHWSupWSE otherwise.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 28. `Buildings.Applications.DataCenters.DXCooled.Controls.CoolingMode`

- **File**: [CoolingMode.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/DXCooled/Controls/CoolingMode.mo)
- **Summary**: Inverted inequality for disabling the DX coil in CoolingMode documentation
- **Issue**: The documentation stated that the DX coil is disabled when T_out > T_sup,set. In the Modelica transition con4, the DX coil is disabled when TOutDryBul < TSupSet - dT.
- **Fix**: Changed the inequality in Documentation(info=...) for disabling the DX coil from &gt; to &lt; so that it reads T_out < T_sup,set.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 29. `Buildings.Applications.DataCenters.LiquidCooled.Examples.ChillerWSE` (**Doubt**)

- **File**: [ChillerWSE.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/LiquidCooled/Examples/ChillerWSE.mo)
- **Summary**: Missing propagation of COPc_nominal to chiller chi in ChillerWSE
- **Issue**: The parameter COPc_nominal was used to compute QCon_flow_nominal for condenser flow sizing, but it was not propagated to the Carnot chiller instance chi. As a result, chi retained use_eta_Carnot_nominal = true and etaCarnot_nominal = 0.3, so changing COPc_nominal had no effect on chiller electrical power or PUE.
- **Fix**: Set use_eta_Carnot_nominal = false, COP_nominal = COPc_nominal, TEva_nominal = TPlaSup_nominal, and TCon_nominal = max(TTowSup_nominal, TPlaRet_nominal + TLifMin.p - dTTow_nominal) on chi so that chiller COP and condenser heat rejection match COPc_nominal at the minimum-lift design operating condition.
- **Verification**: **Doubt**. Because conPIDCon maintains a minimum lift TLifMin.p between evaporator inlet and condenser inlet via valByp, TCon_nominal is set to max(TTowSup_nominal, TPlaRet_nominal + TLifMin.p - dTTow_nominal) rather than TTowSup_nominal so that nominal Carnot effectiveness matches design chiller operation.

## 30. `Buildings.Applications.DataCenters.LiquidCooled.Examples.ChillerWSE` (**Doubt**)

- **File**: [ChillerWSE.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/LiquidCooled/Examples/ChillerWSE.mo)
- **Summary**: Missing propagation of dPRac_nominal to datRac in ChillerWSE
- **Issue**: The parameter dPRac_nominal = 60000 was declared for the rack design pressure drop, but it was not passed to datRac.dp_nominal. Consequently, datRac used its record default of 50000 Pa in both rac and datCDU.dpPumpExt_nominal.
- **Fix**: Passed dp_nominal = dPRac_nominal to the rack data record datRac.
- **Verification**: **Doubt**. Three of the four fixes in ChillerWSE.mo are 100% confirmed: (1) yFanTow.y is now connected to yTowFan.u2 so cooTow.y = max(conTow.y, yFanTow.y); (2) datRac.dp_nominal is now set to dPRac_nominal (60000 Pa); (3) main cooling tower loop components (pumTow, pipTowIn, pipTowOut, senTTow_a, senTTow_b, senTWSEMix, jun1, jun6, jun7, jun8) are sized with mWSETow_flow_nominal + mCon_flow_nominal and pumTow.dp_nominal uses datCooTow.dp_nominal. For the fourth fix (propagating COPc_nominal to chi with use_eta_Carnot_nominal=false, TEva_nominal=TPlaSup_nominal, and TCon_nominal=max(TTowSup_nominal, TPlaRet_nominal + TLifMin.p - dTTow_nominal)), the equations, units, and signs are valid in Carnot_TEva/Carnot, but setting TCon_nominal using TPlaRet_nominal + TLifMin.p - dTTow_nominal (62 degC, assuming evaporator inlet at TPlaRet_nominal rather than post-WSE senTEvaIn.T or TTowSup_nominal) reflects a modeling interpretation of the chiller's nominal rating condition, so genuine doubt remains as to which rating temperature was intended.

## 31. `Buildings.Applications.DataCenters.LiquidCooled.Examples.ChillerWSE` (**Doubt**)

- **File**: [ChillerWSE.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/LiquidCooled/Examples/ChillerWSE.mo)
- **Summary**: Unconnected economizer fan control signal yFanTow.y at yTowFan.u2
- **Issue**: The controller output conTow.y was connected to both inputs u1 and u2 of the maximum block yTowFan, leaving yFanTow.y unconnected. Consequently, the economizer leaving-temperature fan control signal yFanTow had no effect on the dry cooler fan command cooTow.y.
- **Fix**: Connected yFanTow.y instead of conTow.y to yTowFan.u2 so that cooTow.y receives max(conTow.y, yFanTow.y).
- **Verification**: **Doubt**. Three of the four fixes in ChillerWSE.mo are 100% confirmed: (1) yFanTow.y is now connected to yTowFan.u2 so cooTow.y = max(conTow.y, yFanTow.y); (2) datRac.dp_nominal is now set to dPRac_nominal (60000 Pa); (3) main cooling tower loop components (pumTow, pipTowIn, pipTowOut, senTTow_a, senTTow_b, senTWSEMix, jun1, jun6, jun7, jun8) are sized with mWSETow_flow_nominal + mCon_flow_nominal and pumTow.dp_nominal uses datCooTow.dp_nominal. For the fourth fix (propagating COPc_nominal to chi with use_eta_Carnot_nominal=false, TEva_nominal=TPlaSup_nominal, and TCon_nominal=max(TTowSup_nominal, TPlaRet_nominal + TLifMin.p - dTTow_nominal)), the equations, units, and signs are valid in Carnot_TEva/Carnot, but setting TCon_nominal using TPlaRet_nominal + TLifMin.p - dTTow_nominal (62 degC, assuming evaporator inlet at TPlaRet_nominal rather than post-WSE senTEvaIn.T or TTowSup_nominal) reflects a modeling interpretation of the chiller's nominal rating condition, so genuine doubt remains as to which rating temperature was intended.

## 32. `Buildings.Applications.DataCenters.LiquidCooled.Examples.ChillerWSE` (**Doubt**)

- **File**: [ChillerWSE.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/LiquidCooled/Examples/ChillerWSE.mo)
- **Summary**: Undersized nominal mass flow rate on shared cooling tower loop components in ChillerWSE
- **Issue**: The main cooling tower loop components pumTow, pipTowIn, pipTowOut, senTTow_a, senTTow_b, senTWSEMix, jun1, jun6, jun7, and jun8 were sized with mWSETow_flow_nominal, which accounts only for the economizer fraction fraWSE rather than the combined economizer and condenser tower loop flow. In addition, pumTow.dp_nominal referenced dpHexChi_nominal instead of datCooTow.dp_nominal.
- **Fix**: Sized pumTow, pipTowIn, pipTowOut, senTTow_a, senTTow_b, senTWSEMix, jun1, jun6, jun7, and jun8 with mWSETow_flow_nominal + mCon_flow_nominal, and used datCooTow.dp_nominal in pumTow.dp_nominal.
- **Verification**: **Doubt**. Three of the four fixes in ChillerWSE.mo are 100% confirmed: (1) yFanTow.y is now connected to yTowFan.u2 so cooTow.y = max(conTow.y, yFanTow.y); (2) datRac.dp_nominal is now set to dPRac_nominal (60000 Pa); (3) main cooling tower loop components (pumTow, pipTowIn, pipTowOut, senTTow_a, senTTow_b, senTWSEMix, jun1, jun6, jun7, jun8) are sized with mWSETow_flow_nominal + mCon_flow_nominal and pumTow.dp_nominal uses datCooTow.dp_nominal. For the fourth fix (propagating COPc_nominal to chi with use_eta_Carnot_nominal=false, TEva_nominal=TPlaSup_nominal, and TCon_nominal=max(TTowSup_nominal, TPlaRet_nominal + TLifMin.p - dTTow_nominal)), the equations, units, and signs are valid in Carnot_TEva/Carnot, but setting TCon_nominal using TPlaRet_nominal + TLifMin.p - dTTow_nominal (62 degC, assuming evaporator inlet at TPlaRet_nominal rather than post-WSE senTEvaIn.T or TTowSup_nominal) reflects a modeling interpretation of the chiller's nominal rating condition, so genuine doubt remains as to which rating temperature was intended.

## 33. `Buildings.Applications.DataCenters.LiquidCooled.Examples.ChillerWSEDynamicPipes`

- **File**: [ChillerWSEDynamicPipes.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Applications/DataCenters/LiquidCooled/Examples/ChillerWSEDynamicPipes.mo)
- **Summary**: Steel pipe wall density off by a factor of ten in ChillerWSEDynamicPipes
- **Issue**: In MyPlugFlowPipe, the pipe wall specific heat was set to steel (cPip = 500 J/(kg.K)), whereas the pipe wall density was set to rhoPip = 800 kg/m3 instead of the steel value of 8000 kg/m3. This underestimated the pipe wall thermal capacity CPip and equivalent mixing volume VEqu by a factor of ten.
- **Fix**: Updated rhoPip from 800 to 8000 kg/m3 in MyPlugFlowPipe to match steel properties.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

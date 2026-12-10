# Physics and Mathematics Bug Report for `Buildings.DHC`

This report documents 116 physics, mathematics, dimensional, and control issues identified and corrected across 92 Modelica files in `Buildings.DHC`. Independent verification was performed using separate LLM models (`pro` and `flash`) alongside OpenModelica `checkModel` validation.

## 1. `Buildings.DHC.BaseClasses.Steam.PartialSaturatedControlVolume`

- **File**: [PartialSaturatedControlVolume.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/BaseClasses/Steam/PartialSaturatedControlVolume.mo)
- **Summary**: Missing liquid specific enthalpy in documented internal energy equation
- **Issue**: The documented internal energy equation in Documentation omitted the specific enthalpy of saturated liquid water h_w in the liquid energy term, resulting in inconsistent dimensions and contradicting the Modelica equation U = rhoSte*VSte*hSte + rhoWat*VWat*hWat - p*V.
- **Fix**: Added the liquid specific enthalpy factor h_w to the internal energy equation in Documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 2. `Buildings.DHC.BaseClasses.Steam.PartialSaturatedControlVolume` (**Doubt**)

- **File**: [PartialSaturatedControlVolume.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/BaseClasses/Steam/PartialSaturatedControlVolume.mo)
- **Summary**: Overdetermined SteadyStateInitial equations and differential equations in SteadyState mode
- **Issue**: In PartialSaturatedControlVolume, temperature T is an algebraic function of pressure p at two-phase saturation equilibrium. Selecting SteadyStateInitial added both der(T) = 0 and der(p) = 0 alongside VWat(fixed = true), producing three initial equations with two linearly dependent conditions for two states. Selecting SteadyState retained differential equations der(U) = 0 and der(VWat) = VWat_flow instead of algebraic steady-state balances.
- **Fix**: Replaced the duplicate SteadyStateInitial initial equations with a single der(p) = 0 condition when energyDynamics or massDynamics equals SteadyStateInitial. Set VWat(fixed = not (massDynamics == Modelica.Fluid.Types.Dynamics.SteadyState)), replaced der(U) = 0 and der(VWat) = VWat_flow in SteadyState with algebraic equations VWat = VWat_start and VWat_flow = 0, and enforced symmetric SteadyState selection between energyDynamics and massDynamics.
- **Verification**: **Doubt**. The fix retains VWat(fixed = true) for DynamicFreeInitial and SteadyStateInitial to preserve compatibility with SingleBoiler and ControlVolumeCondensation, where initial mass and energy rates do not depend algebraically on VWat.

## 3. `Buildings.DHC.ETS.BaseClasses.PartialIndirect`

- **File**: [PartialIndirect.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/BaseClasses/PartialIndirect.mo)
- **Summary**: Building return temperature connected instead of district return temperature in heat meter
- **Issue**: The district side temperature difference block dTDis connected the building return temperature sensor senTBuiRet.T instead of the district return temperature sensor senTDisRet.T to dTDis.u1. This caused the primary heat flow rate Q_flow and integrated energy Q to overestimate heat transfer across the heat exchanger by the inverse of effectiveness when the district stream had the minimum heat capacity rate.
- **Fix**: Connected senTDisRet.T instead of senTBuiRet.T to dTDis.u1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 4. `Buildings.DHC.ETS.BaseClasses.PartialIndirect`

- **File**: [PartialIndirect.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/BaseClasses/PartialIndirect.mo)
- **Summary**: Unpropagated heat exchanger sizing parameters use_Q_flow_nominal and eta
- **Issue**: Public parameters use_Q_flow_nominal and eta declared on PartialIndirect were not propagated to the plate heat exchanger hex, leaving hex.use_Q_flow_nominal fixed at true and ignoring eta when use_Q_flow_nominal was set to false.
- **Fix**: Propagated use_Q_flow_nominal to hex, added defaults for T_a1_nominal and T_a2_nominal, set fixed = false on hex sizing parameters, assigned Q_flow_nominal, T_a1_nominal, T_a2_nominal, or eps_nominal = eta in an initial equation according to use_Q_flow_nominal, and updated the description string of eta.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 5. `Buildings.DHC.ETS.Combined.BaseClasses.PartialHeatPumpHeatExchanger`

- **File**: [PartialHeatPumpHeatExchanger.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/BaseClasses/PartialHeatPumpHeatExchanger.mo)
- **Summary**: Missing short-cycling hold on uCoo and dangling blocks when have_varFloCon is false
- **Issue**: Cooling enable input uCoo was wired directly to conTChiWat.uEna without the documented 15 minute TrueFalseHold block used on uHea and uSHW. In addition, capFloHHW and loaHHW were instantiated when have_varFloEva was true and have_varFloCon was false, leaving unconnected blocks while evaporator flow remained constant.
- **Fix**: Inserted a 15 minute TrueFalseHold block enaCoo between uCoo and conTChiWat.uEna, and conditioned capFloHHW, loaHHW, and ratFloMin enablement on have_varFloCon while retaining public parameter have_varFloEva for interface compatibility.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 6. `Buildings.DHC.ETS.Combined.BaseClasses.PartialHeatPumpHeatExchanger`

- **File**: [PartialHeatPumpHeatExchanger.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/BaseClasses/PartialHeatPumpHeatExchanger.mo)
- **Summary**: Wrong medium package call in cpSer_default and wrong nominal chilled water flow rates
- **Issue**: Parameter cpSer_default called MediumBui.specificHeatCapacityCp on a MediumSer thermodynamic state record instead of MediumSer.specificHeatCapacityCp. In addition, m2HexChi_flow_nominal used cpSer_default and heating water nominal temperatures instead of mChiWat_flow_nominal, and volChiWat.m_flow_nominal used m1HexChi_flow_nominal instead of mChiWat_flow_nominal.
- **Fix**: Changed cpSer_default to call MediumSer.specificHeatCapacityCp, and set both m2HexChi_flow_nominal and volChiWat.m_flow_nominal to mChiWat_flow_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 7. `Buildings.DHC.ETS.Combined.Controls.HeatPumpModular`

- **File**: [HeatPumpModular.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/Controls/HeatPumpModular.mo)
- **Summary**: Compressor control signal forced to zero after dominant mode disables
- **Issue**: Switch swi selected between heating and cooling PID outputs using only the 600 s moving average comparison heaDom.y without checking whether both modes remained enabled. When one mode turned off while the other remained active, swi continued selecting the disabled zero signal until the moving averages crossed, shutting down the compressor for several minutes.
- **Fix**: Added logical blocks notCoo, heaDomOrNoCoo, and selHea so swi.u2 evaluates hea.y and (not uCoo or heaDom.y), using heaDom.y only when both heating and cooling requests are active.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 8. `Buildings.DHC.ETS.Combined.Data.GenericHeatPump`

- **File**: [GenericHeatPump.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/Data/GenericHeatPump.mo)
- **Summary**: Mismatch between entering and leaving temperatures in 2D heat pump table evaluation and unscaled nominal flows
- **Issue**: GenericHeatPump evaluated the 2D performance tables in datHea at leaving temperatures THeaConLvg_nominal, THeaEvaLvg_nominal, TCooConLvg_nominal, and TCooEvaLvg_nominal without accounting for datHea.use_TConOutForTab and datHea.use_TEvaOutForTab. For EN 14511 records such as WAMAK_220kW where use_TEvaOutForTab is false, this evaluated evaporator entering temperature tables at leaving temperatures, miscomputing scaFac, QCooAct_flow_nominal, COPHea_nominal, and COPCoo_nominal. In addition, datHeaSca left mEva_flow_nominal and mCon_flow_nominal unscaled.
- **Fix**: Evaluated tableID_QCon_flow and tableID_PEle at entering or leaving condenser and evaporator temperatures according to datHea.use_TConOutForTab and datHea.use_TEvaOutForTab, and scaled datHeaSca.mEva_flow_nominal and datHeaSca.mCon_flow_nominal by scaFac.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 9. `Buildings.DHC.ETS.Combined.Examples.HeatRecoveryHeatPump`

- **File**: [HeatRecoveryHeatPump.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/Examples/HeatRecoveryHeatPump.mo)
- **Summary**: Extraneous temperature difference factor in buffer and DHW tank volume calculations
- **Issue**: Tank volume assignments VTanHeaWat, VTanChiWat, and datDhw.VTan multiplied m_flow * t / rho by dTHeaWat_nominal or dTChiWat_nominal, introducing an extraneous temperature factor of 10 K or 5 K with inconsistent units.
- **Fix**: Removed the extraneous dTHeaWat_nominal and dTChiWat_nominal factors from VTanHeaWat, VTanChiWat, and datDhw.VTan.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 10. `Buildings.DHC.ETS.Combined.HeatPumpHeatExchanger`

- **File**: [HeatPumpHeatExchanger.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/HeatPumpHeatExchanger.mo)
- **Summary**: Wrong nominal condenser temperature lift in tankless DHW heat pump proHotWat
- **Issue**: Tankless domestic hot water heat pump proHotWat used the default dTCon_nominal = dT_nominal = 5 K instead of the nominal single-pass temperature lift THotWatSup_nominal - TColWat_nominal, oversizing condenser nominal flow and volume and underpredicting condenser pressure drop and pump power. In addition, the documented load equation wrote THotWatSup_nominal instead of input THotWatSupSet.
- **Fix**: Set proHotWat.heaPum.dTCon_nominal to THotWatSup_nominal - TColWat_nominal and updated THotWatSup_nominal to THotWatSupSet in the documented equation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 11. `Buildings.DHC.ETS.Combined.HeatPumpHeatExchangerDHWTank`

- **File**: [HeatPumpHeatExchangerDHWTank.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/HeatPumpHeatExchangerDHWTank.mo)
- **Summary**: Missing conditional declaration if have_hotWat on splitter junction dcwSpl
- **Issue**: Domestic cold water splitter junction dcwSpl was instantiated unconditionally without if have_hotWat, leaving an isolated fluid volume with singular pressure whenever have_hotWat was false.
- **Fix**: Added if have_hotWat to dcwSpl and added Dialog(enable=have_hotWat) to datWatHea.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 12. `Buildings.DHC.ETS.Combined.HeatPumpHeatExchangerDHWTank`

- **File**: [HeatPumpHeatExchangerDHWTank.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/HeatPumpHeatExchangerDHWTank.mo)
- **Summary**: Mixing valve flow command uses fixed nominal temperatures instead of THotWatSupSet and TColWat
- **Issue**: Thermostatic mixing valve command theMixVal.yMixSet was computed as QReqHotWat_flow / QHotWat_flow_nominal using fixed nominal temperatures instead of actual inputs THotWatSupSet and TColWat, delivering incorrect domestic hot water thermal power whenever TColWat or THotWatSupSet differed from nominal values.
- **Fix**: Computed theMixVal.yMixSet from QReqHotWat_flow divided by cpBui_default * theMixVal.mMix_flow_nominal * max(0.1, THotWatSupSet - TColWat) using CDL blocks delT, dTSma, maxDelT, gai, and div1, and updated THotWatSup_nominal to THotWatSupSet in Documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 13. `Buildings.DHC.ETS.Combined.HeatRecoveryHeatPump`

- **File**: [HeatRecoveryHeatPump.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/HeatRecoveryHeatPump.mo)
- **Summary**: Direct chilled water connection short-circuits waterside economizer when have_WSE is true
- **Issue**: An unconditional connection between tanChiWat.port_loaTop and dHFloChiWat.port_b2 bypassed and short-circuited the secondary side of the waterside economizer WSE when have_WSE was true, forcing zero chilled water flow through WSE.
- **Fix**: Guarded connect(tanChiWat.port_loaTop, dHFloChiWat.port_b2) with if not have_WSE.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 14. `Buildings.DHC.ETS.Combined.HeatRecoveryHeatPump`

- **File**: [HeatRecoveryHeatPump.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/HeatRecoveryHeatPump.mo)
- **Summary**: District heat exchanger runs at full flow when all tanks are satisfied
- **Issue**: Controller opeEtsHex enabled district heat exchanger hex whenever the sum of isolation valve openings exceeded 0.3 without checking whether any tank requested charging. When all tanks were satisfied, both isolation valves opened to 1 and hex pumps operated at full nominal flow during idle periods.
- **Fix**: Added CDL blocks anyTanCha and enaHex so hex.on is enabled only when opeEtsHex.on is true and either twoTanCoo.y or tanChiWat.charge is true.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 15. `Buildings.DHC.ETS.Combined.HeatRecoveryHeatPump`

- **File**: [HeatRecoveryHeatPump.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/HeatRecoveryHeatPump.mo)
- **Summary**: Unpropagated tank setpoint offsets dTOffSetHea and dTOffSetCoo and wrong nominal flow in junChiWat
- **Issue**: Setpoint offsets dTOffSetHea and dTOffSetCoo were propagated to heaPum but not to buffer tanks tanHeaWat and tanChiWat, and chilled water junction junChiWat used condenser flow datHeaPum.mCon_flow_nominal instead of evaporator flow datHeaPum.mEva_flow_nominal.
- **Fix**: Propagated final dTOffSet = dTOffSetHea to tanHeaWat and final dTOffSet = dTOffSetCoo to tanChiWat, set junChiWat.m_flow_nominal to datHeaPum.mEva_flow_nominal*{1,-1,-1}, and retained unused public parameters for backward compatibility.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 16. `Buildings.DHC.ETS.Combined.HeatRecoveryHeatPump`

- **File**: [HeatRecoveryHeatPump.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/HeatRecoveryHeatPump.mo)
- **Summary**: Waterside economizer pump power WSE.PPum omitted from totPPum
- **Issue**: Waterside economizer pump electrical power WSE.PPum was left unconnected and omitted from total pump power totPPum when have_WSE was true and conCon used a primary pump.
- **Fix**: Incremented totPPum.nin when have_WSE and not have_val1Hex is true and connected WSE.PPum to totPPum.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 17. `Buildings.DHC.ETS.Combined.Subsystems.BaseClasses.PartialHeatPump`

- **File**: [PartialHeatPump.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/Subsystems/BaseClasses/PartialHeatPump.mo)
- **Summary**: Wrong flow reversal parameter propagated to evaporator sensors senTEvaRet and senTDisSup
- **Issue**: Evaporator-side temperature sensors senTEvaRet and senTDisSup on Medium2 propagated condenser-side allowFlowReversal1 instead of allowFlowReversal2.
- **Fix**: Propagated allowFlowReversal2 instead of allowFlowReversal1 to senTEvaRet and senTDisSup.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 18. `Buildings.DHC.ETS.Combined.Subsystems.DHWConsumption`

- **File**: [DHWConsumption.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/Subsystems/DHWConsumption.mo)
- **Summary**: Incorrect scaling of thermostatic mixing valve flow command yMixSet in DHWConsumption
- **Issue**: Thermostatic mixing valve flow command theMixVal.yMixSet was set to QReqHotWat_flow / QHotWat_flow_nominal while theMixVal.mMix_flow_nominal equaled 1.2 * dat.mDom_flow_nominal, scaling the extracted domestic hot water thermal load by 1.2 * (dat.QHex_flow_nominal / QHotWat_flow_nominal) * (THotWatSupSet - TColWat) / (dat.TDom_nominal - dat.TCol_nominal) instead of matching QReqHotWat_flow. In addition, dcwSpl and dHFlow used condenser-side m_flow_nominal.
- **Fix**: Computed theMixVal.yMixSet as QReqHotWat_flow divided by cp_default * theMixVal.mMix_flow_nominal * max(0.1, THotWatSupSet - TColWat) using CDL blocks delT, dTSma, maxDelT, gai, and div1, and set nominal mass flow rates on dcwSpl and dHFlow to domestic water values.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 19. `Buildings.DHC.ETS.Combined.Subsystems.HeatExchanger`

- **File**: [HeatExchanger.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/Subsystems/HeatExchanger.mo)
- **Summary**: Zero building-side nominal pressure drop hex.dp2_nominal omits dp2Hex_nominal
- **Issue**: Plate heat exchanger hex hardcoded building-side nominal pressure drop dp2_nominal to 0 with no secondary valve in series, omitting dp2Hex_nominal from the secondary loop and causing secondary pump power in PPum to collapse toward zero.
- **Fix**: Set hex.dp2_nominal to dp2Hex_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 20. `Buildings.DHC.ETS.Combined.Subsystems.HeatPumpDHWTank`

- **File**: [HeatPumpDHWTank.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/Subsystems/HeatPumpDHWTank.mo)
- **Summary**: Incompatible Medium2 redeclaration on condenser loop components heaPumTan and preRef
- **Issue**: Storage tank heating side heaPumTan.MediumHea and pressure reference preRef.Medium were redeclared to evaporator medium Medium2 instead of condenser medium Medium1, connecting incompatible media across pumCon, senTemHeaPumRet, and heaPum.port_b1 whenever Medium1 and Medium2 differed.
- **Fix**: Redeclared heaPumTan.MediumHea and preRef.Medium to Medium1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 21. `Buildings.DHC.ETS.Combined.Subsystems.HeatPumpModular`

- **File**: [HeatPumpModular.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/Subsystems/HeatPumpModular.mo)
- **Summary**: Wrong nominal evaporator flow on senTChiWatRet and table axis temperature mismatch on heaPum
- **Issue**: Modular heat pump instance heaPum passed leaving temperatures dat.THeaConLvg_nominal and dat.THeaEvaLvg_nominal as TConHea_nominal and TEvaHea_nominal regardless of dat.datHea.use_TConOutForTab and dat.datHea.use_TEvaOutForTab, and chilled water return sensor senTChiWatRet used condenser nominal flow dat.mCon_flow_nominal with hardcoded allowFlowReversal = true on both return sensors.
- **Fix**: Aligned heaPum.TConHea_nominal and heaPum.TEvaHea_nominal with dat.datHea.use_TConOutForTab and dat.datHea.use_TEvaOutForTab to match GenericHeatPump, set senTChiWatRet.m_flow_nominal to dat.mEva_flow_nominal, and propagated allowFlowReversal to senTHeaWatRet and senTChiWatRet.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 22. `Buildings.DHC.ETS.Combined.Subsystems.StorageTankWithExternalHeatExchanger`

- **File**: [StorageTankWithExternalHeatExchanger.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/Subsystems/StorageTankWithExternalHeatExchanger.mo)
- **Summary**: Swapped domestic and heating nominal pressure drops on external heat exchanger hex
- **Issue**: Heat exchanger hex assigned dp1_nominal = dat.dpHexHea_nominal on the domestic water stream and dp2_nominal = dat.dpHexDom_nominal on the tank heating circulation stream, swapping the two nominal pressure drops and underpredicting circulation loop resistance.
- **Fix**: Set hex.dp1_nominal to dat.dpHexDom_nominal and hex.dp2_nominal to dat.dpHexHea_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 23. `Buildings.DHC.ETS.Combined.Subsystems.StorageTankWithExternalHeatExchanger`

- **File**: [StorageTankWithExternalHeatExchanger.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/Subsystems/StorageTankWithExternalHeatExchanger.mo)
- **Summary**: Unpropagated PI controller parameters k and Ti on conPum
- **Issue**: Public PI controller parameters k and Ti declared on StorageTankWithExternalHeatExchanger were not propagated to circulation pump controller conPum.
- **Fix**: Propagated final k = k and final Ti = Ti to conPum.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 24. `Buildings.DHC.ETS.Combined.Subsystems.Validation.HeatPumpDHWTank`

- **File**: [HeatPumpDHWTank.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Combined/Subsystems/Validation/HeatPumpDHWTank.mo)
- **Summary**: Wrong nominal mass flow rate in domestic cold water splitter dcwSpl
- **Issue**: In Validation.HeatPumpDHWTank, the domestic cold water splitter dcwSpl sets m_flow_nominal to 6000*{1,-1,-1} kg/s instead of datWatHea.mDom_flow_nominal*{1,-1,-1}. This confuses the 6000 Pa nominal pressure drop with the 0.00653 kg/s nominal domestic water mass flow rate and misscales port mass flow nominal attributes by six orders of magnitude.
- **Fix**: Set m_flow_nominal on dcwSpl to datWatHea.mDom_flow_nominal*{1,-1,-1}.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 25. `Buildings.DHC.ETS.Cooling.Examples.Direct`

- **File**: [Direct.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Cooling/Examples/Direct.mo)
- **Summary**: Oversized cooling load table and inconsistent nominal temperature difference in Direct cooling ETS example
- **Issue**: In Cooling.Examples.Direct, QCoo.table specifies cooling loads from -20 kW to -150 kW, which is ten times larger than the -18 kW nominal load Q_flow_nominal and drives more than ten times the nominal mass flow rate through cooETS, pum, and loa. In addition, mBui_flow_nominal uses a temperature difference of 18 - 7 K whereas TSetDisRet_min and gai use 16 - 7 K.
- **Fix**: Scaled QCoo.table by 0.1 to range from -2 kW to -15 kW and updated mBui_flow_nominal to use the 16 - 7 K design temperature difference.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 26. `Buildings.DHC.ETS.Cooling.Indirect`

- **File**: [Indirect.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Cooling/Indirect.mo)
- **Summary**: Sign error in QChiWat_flow_nominal binding in Indirect cooling ETS
- **Issue**: Cooling.Indirect assigns QChiWat_flow_nominal = -Q_flow_nominal while declaring Q_flow_nominal with max = 0 for cooling heat transfer in PartialIndirect.hex. Negating a negative Q_flow_nominal produces a positive QChiWat_flow_nominal, which violates max = 0 and triggers the initialization assertion QChiWat_flow_nominal < -Modelica.Constants.eps in PartialETS unless manually overridden.
- **Fix**: Changed the modifier in Cooling.Indirect from QChiWat_flow_nominal = -Q_flow_nominal to QChiWat_flow_nominal = Q_flow_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 27. `Buildings.DHC.ETS.Heating.Examples.Direct`

- **File**: [Direct.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/ETS/Heating/Examples/Direct.mo)
- **Summary**: Oversized heating load table in Direct heating ETS example
- **Issue**: In Heating.Examples.Direct, QHea.table prescribes heating loads from 20 kW to 150 kW, which is ten times larger than the nominal capacity Q_flow_nominal = 18 kW used to size heaETS, pum, and loa. This drives 8.33 times the nominal mass flow rate and saturates the control valve.
- **Fix**: Scaled QHea.table by 0.1 to [0, 10E3; 6, 8E3; 6, 5E3; 12, 2E3; 18, 15E3; 24, 10E3] to match Q_flow_nominal = 18 kW.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 28. `Buildings.DHC.Examples.Combined.BaseClasses.Borefield`

- **File**: [Borefield.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Examples/Combined/BaseClasses/Borefield.mo)
- **Summary**: Inverted sign on borefield heat extraction output Q_flow
- **Issue**: Borefield declares output Q_flow as the rate at which heat is extracted from soil, but connects Q_flow directly to gaiQ_flow.y from PartialBorefield. In PartialBorefield, gaiQ_flow.y equals groTemRes.QBor_flow, which is positive when heat flows from the fluid into the soil and negative when heat is extracted from the soil.
- **Fix**: Inserted a protected MultiplyByParameter block gaiExt with k = -1 between gaiQ_flow.y and Q_flow so positive Q_flow values represent heat extraction from the soil without altering groTemRes.QBor_flow.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 29. `Buildings.DHC.Examples.Combined.BaseClasses.PartialSeries`

- **File**: [PartialSeries.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Examples/Combined/BaseClasses/PartialSeries.mo)
- **Summary**: Missing propagation of datDes.dp_length_nominal to conPla and conSto in PartialSeries
- **Issue**: In PartialSeries, the plant and borefield main-loop connections conPla and conSto omit dp_length_nominal = datDes.dp_length_nominal and remain at 250 Pa/m even when subclasses such as SeriesConstantFlow and SeriesVariableFlow specify datDes.dp_length_nominal = 69.3 Pa/m. Consequently, the autosized hydraulic diameters dhPla and dhSto are solved for the wrong pressure drop per unit length.
- **Fix**: Propagated final dp_length_nominal = datDes.dp_length_nominal to conPla and conSto while retaining existing public parameters for backward compatibility.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 30. `Buildings.DHC.Examples.Combined.ETSHeatRecoveryHeatPump_BuildingTimeSeries.BaseClasses.BuildingETS`

- **File**: [BuildingETS.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Examples/Combined/ETSHeatRecoveryHeatPump_BuildingTimeSeries/BaseClasses/BuildingETS.mo)
- **Summary**: Dimensional error multiplying tank volume expressions by nominal temperature difference in BuildingETS
- **Issue**: BuildingETS computes the five-minute tank volumes VTanHeaWat, VTanChiWat, and datDhw.VTan by multiplying mass flow rate, 300 s, and 1/1000 m3/kg by the nominal temperature difference dTHeaWat_nominal or dTChiWat_nominal. That extra temperature factor gives physical dimensions of m3.K instead of m3 and oversizes the heating and domestic hot water tanks by a factor of 10 and the chilled water tank by a factor of 5.
- **Fix**: Removed the datBuiSet.dTHeaWat_nominal and datBuiSet.dTChiWat_nominal factors from VTanHeaWat, VTanChiWat, and datDhw.VTan.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 31. `Buildings.DHC.Examples.Combined.ETSHeatRecoveryHeatPump_BuildingTimeSeries.WithoutDHW`

- **File**: [WithoutDHW.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Examples/Combined/ETSHeatRecoveryHeatPump_BuildingTimeSeries/WithoutDHW.mo)
- **Summary**: Erroneous if bui.have_hotWat condition on district heat exchanger enthalpy integrator dHFlo
- **Issue**: WithoutDHW declares the enthalpy flow sensor senHFlo unconditionally across the ambient service line ports of bui, but guards its integrator dHFlo with if bui.have_hotWat. When bui.have_hotWat is false in WithoutDHW, dHFlo is conditionally removed and cumulative enthalpy across the district heat exchanger is not integrated.
- **Fix**: Removed the if bui.have_hotWat condition on integrator dHFlo so cumulative enthalpy difference across the ETS heat exchanger is integrated in both WithoutDHW and WithDHW.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 32. `Buildings.DHC.Examples.Combined.SeriesVariableFlowAgentControl`

- **File**: [SeriesVariableFlowAgentControl.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Examples/Combined/SeriesVariableFlowAgentControl.mo)
- **Summary**: Mismatched ground-coupling pipe lengths and external pipe radius in SeriesVariableFlowAgentControl
- **Issue**: In SeriesVariableFlowAgentControl, pipeGroundCouplingMulti[nBui + 3] assigns each lPip = lDisPip (200 m), even though elements 1:(nBui + 1) connect to dis.heatPorts where actual pipe lengths are datDes.lDis (100 m each) and datDes.lEnd (100 m), doubling ground thermal conductance and soil heat capacity for those four pipes. In addition, rPip = diameter/2 omits the pipe wall thickness and insulation thickness at PlugFlowPipe.heatPort, and lDisPip uses type Height instead of Length.
- **Fix**: Assigned per-segment pipe lengths lPip = cat(1, datDes.lDis, {datDes.lEnd, lDisPip, lDisPip}) on pipeGroundCouplingMulti, included dis.thickness + dis.dIns in rPip, and changed the type of lDisPip to Modelica.Units.SI.Length.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 33. `Buildings.DHC.Examples.Steam.SingleBoiler`

- **File**: [SingleBoiler.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Examples/Steam/SingleBoiler.mo)
- **Summary**: Steam vapor enthalpy assigned to h_default of liquid water medium MediumWat in SingleBoiler
- **Issue**: In Examples.Steam.SingleBoiler, the liquid condensate medium MediumWat (TemperatureDependentDensity at T_default = 373.15 K) sets h_default = 2738100 J/kg, which is the saturated steam vapor enthalpy copied from MediumSte rather than liquid water enthalpy 418400 J/kg at 100 degC. In TemperatureDependentDensity, h_default = 2738100 J/kg corresponds to 654.4 degC liquid water.
- **Fix**: Removed the erroneous h_default = 2738100 modifier from MediumWat so TemperatureDependentDensity computes the consistent liquid enthalpy at T_default.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 34. `Buildings.DHC.Loads.BaseClasses.BuildingRCZ1Valve`

- **File**: [BuildingRCZ1Valve.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/BuildingRCZ1Valve.mo)
- **Summary**: Missing outdoor radiative heat transfer coefficient in window conductance hConWin in BuildingRCZ1Valve
- **Issue**: BuildingRCZ1Valve configures eqAirTemp (VDI6007WithWindow) with withLongwave = true, hConWinOut = 20.0 W/(m2.K), and hRad = 5.0 W/(m2.K), where delTEqLWWin divides longwave sky exchange by hConWinOut + hRad = 25 W/(m2.K). However, the exterior window conductance block hConWin sets k = 20*14 instead of 25*14, omitting the linearized outdoor radiative heat transfer coefficient hRad.
- **Fix**: Updated hConWin.k from 20*14 to 25*14 to include both convective and radiative outdoor heat transfer coefficients, consistent with hConWall and eqAirTemp.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 35. `Buildings.DHC.Loads.BaseClasses.BuildingRCZ6`

- **File**: [BuildingRCZ6.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/BuildingRCZ6.mo)
- **Summary**: Unpropagated mLoa_flow_nominal and hardcoded 5 kg/s terminal unit air flow in BuildingRCZ6
- **Issue**: BuildingRCZ6 declares the public parameter mLoa_flow_nominal[nZon] = fill(1, nZon) for the nominal air mass flow rate of a single terminal unit, but never propagates it to terUni, which instead hardcodes mLoaHea_flow_nominal = 5 and mLoaCoo_flow_nominal = 5 kg/s per unit. Hardcoding 5 kg/s per 667 W terminal unit ignores mLoa_flow_nominal and causes excessive fan power and fan heat addition in FanCoil4PipeHeatPorts.
- **Fix**: Replaced the hardcoded mLoaHea_flow_nominal = 5 and mLoaCoo_flow_nominal = 5 modifiers on terUni with final mLoaHea_flow_nominal = mLoa_flow_nominal and final mLoaCoo_flow_nominal = mLoa_flow_nominal, retaining mLoa_flow_nominal = fill(1, nZon) per single terminal unit so WetCoilUARated remains thermodynamically valid in all zones.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 36. `Buildings.DHC.Loads.BaseClasses.BuildingSpawnZ6`

- **File**: [BuildingSpawnZ6.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/BuildingSpawnZ6.mo)
- **Summary**: Unscaled terminal unit nominal air mass flow rate in BuildingSpawnZ6
- **Issue**: In BuildingSpawnZ6, QHea_flow_nominal and QCoo_flow_nominal are divided by facMulTerUni to represent a single terminal unit, whereas mLoa_flow_nominal omits division by facMulTerUni. Each FanCoil4Pipe therefore receives 1 kg/s of air at full cooling demand and adds 680 W of fan heat, which exceeds the 400 W cooling coil capacity and produces net zone heating.
- **Fix**: Divided mLoa_flow_nominal element-wise by facMulTerUni so the single-unit air mass flow rate scales consistently with QHea_flow_nominal and QCoo_flow_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 37. `Buildings.DHC.Loads.BaseClasses.BuildingTimeSeries`

- **File**: [BuildingTimeSeries.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/BuildingTimeSeries.mo)
- **Summary**: Unclamped saturation humidity in facMulCoo dry-coil enthalpy potential
- **Issue**: In BuildingTimeSeries, facMulCoo evaluates the limiting coil-surface air enthalpy hSat_nominal at saturation even when T_aChiWat_nominal exceeds the entering air dew-point temperature. Under dry-coil conditions, hSat_nominal crosses h_aLoaCoo_nominal at the entering air wet-bulb temperature, causing division by zero near 17.92 degC, inflating facMulCoo by a factor of 53 at 18 degC, and violating the Second Law of Thermodynamics above 21 degC.
- **Fix**: Clamped the coil-surface water mass fractions X1Lim_nominal and X1Lim_nominal_ref to at most the entering air water mass fractions when evaluating hSat_nominal and hSat_nominal_ref. Added initial assertions verifying positive nominal coil temperature differences when have_chiWat or have_heaWat is true.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 38. `Buildings.DHC.Loads.BaseClasses.BuildingTimeSeries`

- **File**: [BuildingTimeSeries.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/BuildingTimeSeries.mo)
- **Summary**: Wrong conditional declaration on mulQReqHot_flow in BuildingTimeSeries
- **Issue**: In BuildingTimeSeries, the domestic hot water load scaling block mulQReqHot_flow uses the condition if have_heaLoa instead of if have_hotWat. When have_hotWat is true and have_heaWat and have_eleHea are false, QReqHotWat_flow remains unconnected and causes a structural singularity.
- **Fix**: Changed the conditional declaration on mulQReqHot_flow from if have_heaLoa to if have_hotWat.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 39. `Buildings.DHC.Loads.BaseClasses.ConstraintViolation`

- **File**: [ConstraintViolation.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/ConstraintViolation.mo)
- **Summary**: Overdetermined initialization from fixed=true on algebraic output y in ConstraintViolation
- **Issue**: In ConstraintViolation, the algebraic output y is declared with fixed=true in addition to the fixed state t, the initial equation for t0, and the algebraic relation y = t / (time - t0). This fifth initial equation overdetermines the four-variable initialization system.
- **Fix**: Removed fixed=true from the declaration of RealOutput y while retaining start=0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 40. `Buildings.DHC.Loads.BaseClasses.Controls.MixingValveControl`

- **File**: [MixingValveControl.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/Controls/MixingValveControl.mo)
- **Summary**: Integrator windup at closed valve position in MixingValveControl
- **Issue**: In MixingValveControl, conTSup and resConTSup use controller output limits yMin=-1 and yMax=1 and clamp the output externally at zero. When the mixing valve closes at yVal=0, controller anti-windup does not engage and the integrator winds up to -1 in heating mode or +1 in cooling mode, delaying valve reopening and causing supply temperature overshoot or undershoot.
- **Fix**: Restricted conTSup output limits to [0, 1] for HeatingWater and [-1, 0] for ChilledWater so anti-windup engages at yVal=0. Configured resConTSup with yMin=0 and yMax=1 for ChangeOver mode and added protected Switch blocks swiSet and swiMes to negate the control error in cooling mode while preserving all public subcomponents.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 41. `Buildings.DHC.Loads.BaseClasses.FanCoil4PipeHeatPorts` (**Doubt**)

- **File**: [FanCoil4PipeHeatPorts.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/FanCoil4PipeHeatPorts.mo)
- **Summary**: Inconsistent fan heat dissipation in FanCoil4PipeHeatPorts
- **Issue**: In FanCoil4PipeHeatPorts, the inherited fan has addPowerToMedium=true and preheats retAir upstream of the coils, while fan.P is discharged into sinAir instead of heaPorCon. Consequently, coil inlet air is warmer than senT.T and hydronic heat transfer does not match the heat flow rate injected into heaPorCon.
- **Fix**: Set addPowerToMedium=false on fan in FanCoil4PipeHeatPorts so coil inlet air temperature matches senT.T and hydronic heat transfer equals the room convective heat port injection. Updated the class documentation to clarify fan heat omission and wet-coil moisture condensation.
- **Verification**: **Doubt**. Set fan(addPowerToMedium=false) instead of injecting fan.P into heaPorCon because caller BuildingRCZ6 sets have_fan=false with mLoa_flow_nominal=5 kg/s, where internal fan.P is 3.4 kW per 667 W unit and would cause thermal runaway if added to heaPorCon.

## 42. `Buildings.DHC.Loads.BaseClasses.FlowDistribution`

- **File**: [FlowDistribution.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/FlowDistribution.mo)
- **Summary**: Inverted flow-limiting ratio and zero-crossing denominator in FlowDistribution when have_pum=false
- **Issue**: In FlowDistribution, when have_pum=false, mAct_flow divides mReq_flow .* senMasFlo.m_flow by smoothLimit(mReqTot_flow, m_flow_small, senMasFlo.m_flow, m_flow_small). That denominator evaluates to min(mReqTot_flow, senMasFlo.m_flow) instead of max(mReqTot_flow, senMasFlo.m_flow) for large flows, crosses zero at senMasFlo.m_flow = m_flow_small, and becomes negative for smaller positive flows.
- **Fix**: Replaced smoothLimit in the denominator of mAct_flow with nested smoothMax calls computing a smooth maximum of mReqTot_flow, senMasFlo.m_flow, and m_flow_small.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 43. `Buildings.DHC.Loads.BaseClasses.FlowDistribution`

- **File**: [FlowDistribution.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/FlowDistribution.mo)
- **Summary**: Missing dpMin subtraction in LinearHead pump head slope in FlowDistribution
- **Issue**: In FlowDistribution, the LinearHead pump head equation computes dpMin + mPum_flow/m_flow_nominal*dp_nominal instead of interpolating from dpMin to dp_nominal. This yields dpMin + dp_nominal at nominal flow and contradicts the documented linear head law. In addition, the Dialog enable annotation on dpMin omits Type_ctr.LinearHead.
- **Fix**: Changed the LinearHead branch of dpPum to dpMin + mPum_flow/m_flow_nominal*(dp_nominal - dpMin) and enabled dpMin in the parameter dialog when typCtr == Type_ctr.LinearHead.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 44. `Buildings.DHC.Loads.BaseClasses.FlowDistribution`

- **File**: [FlowDistribution.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/FlowDistribution.mo)
- **Summary**: Unit inconsistency between Q_flowSum.y and heaCoo.u in FlowDistribution
- **Issue**: In FlowDistribution, Q_flowSum.y is connected directly to heaCoo.u and linked to QActTot_flow, which has unit W, whereas HeaterCooler_u.u has unit 1 with Q_flow_nominal=1 W. This creates a unit inconsistency between W and 1 in strict Modelica unit checking.
- **Fix**: Inserted a protected unit conversion gain uniConHeaCoo with gain kUniConHeaCoo=1 of unit 1/W between Q_flowSum.y and heaCoo.u.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 45. `Buildings.DHC.Loads.BaseClasses.PartialFanCoil4Pipe`

- **File**: [PartialFanCoil4Pipe.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/PartialFanCoil4Pipe.mo)
- **Summary**: Mode-independent fan air mass flow scaling in PartialFanCoil4Pipe
- **Issue**: In PartialFanCoil4Pipe, fan air mass flow rate scales smoothMax(conHea.y, conCoo.y, 1E-2) by max(mLoaHea_flow_nominal, mLoaCoo_flow_nominal) instead of scaling each mode by its own nominal air mass flow rate. When mLoaHea_flow_nominal differs from mLoaCoo_flow_nominal, the lower-airflow mode runs at the higher nominal air flow rate and can exceed coil capacity and fan.dpMax.
- **Fix**: Added protected gain blocks gaiAirHea and gaiAirCoo to normalize conHea.y and conCoo.y by mLoaHea_flow_nominal/mLoaMax_flow_nominal and mLoaCoo_flow_nominal/mLoaMax_flow_nominal upstream of smoothMax. Scaled hexHea.dp2_nominal and hexWetNtu.dp2_nominal quadratically by the same ratios so series air-side pressure drop remains bounded by fan.dp_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 46. `Buildings.DHC.Loads.BaseClasses.Validation.BaseClasses.FanCoil2PipeCooling`

- **File**: [FanCoil2PipeCooling.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/Validation/BaseClasses/FanCoil2PipeCooling.mo)
- **Summary**: Return air humidity mismatch between retAir and hexWetNtu in FanCoil2PipeCooling
- **Issue**: In FanCoil2PipeCooling, hexWetNtu sizes UA_nominal at humidity ratio w_aLoaCoo_nominal, whereas the return air boundary retAir omits X and defaults to Medium2.X_default. This mismatch alters entering air enthalpy and latent condensation relative to the rated cooling coil condition.
- **Fix**: Set mass fraction X on retAir from w_aLoaCoo_nominal to match the nominal entering air humidity ratio of hexWetNtu.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 47. `Buildings.DHC.Loads.BaseClasses.Validation.FlowDistributionPumpControl`

- **File**: [FlowDistributionPumpControl.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/Validation/FlowDistributionPumpControl.mo)
- **Summary**: Hardcoded port count 5 on disCstSpe in FlowDistributionPumpControl
- **Issue**: In FlowDistributionPumpControl, component disCstSpe hardcodes nPorts_a1=5 and nPorts_b1=5 and connects port slices [1:5], whereas all connected terminal unit and flow arrays are dimensioned by parameter nLoa. Any value of nLoa other than 5 causes array dimension mismatches.
- **Fix**: Replaced hardcoded port counts 5 and port slices [1:5] on disCstSpe with parameter nLoa and full array port connections.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 48. `Buildings.DHC.Loads.BaseClasses.getPeakLoad`

- **File**: [getPeakLoad.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/BaseClasses/getPeakLoad.mo)
- **Summary**: Missing match offset index in scanDelimiter startIndex in getPeakLoad
- **Issue**: In getPeakLoad, scanDelimiter starts at Modelica.Utilities.Strings.length(string) + 1 instead of adding the 1-based match position index returned by find. Whenever string starts after column 1, scanDelimiter scans inside string and fails with an assertion error.
- **Fix**: Changed startIndex in scanDelimiter to index + Modelica.Utilities.Strings.length(string).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 49. `Buildings.DHC.Loads.Combined.BaseClasses.PartialBuildingWithETS`

- **File**: [PartialBuildingWithETS.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/Combined/BaseClasses/PartialBuildingWithETS.mo)
- **Summary**: Wrong conditional guard on mulPPumETS and PPumETS in Combined.BaseClasses.PartialBuildingWithETS
- **Issue**: In Combined.BaseClasses.PartialBuildingWithETS, mulPPumETS and PPumETS use condition if have_pum, where have_pum equals bui.have_pum or ets.have_pum, while connecting to ets.PPum which requires ets.have_pum. When bui.have_pum is true and ets.have_pum is false, mulPPumETS.u is left unconnected.
- **Fix**: Changed the conditional guard on mulPPumETS and PPumETS from if have_pum to if ets.have_pum.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 50. `Buildings.DHC.Loads.Cooling.BuildingTimeSeriesWithETS` (**Doubt**)

- **File**: [BuildingTimeSeriesWithETS.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/Cooling/BuildingTimeSeriesWithETS.mo)
- **Summary**: Unpropagated pump dynamics parameters in Cooling.BuildingTimeSeriesWithETS
- **Issue**: In Cooling.BuildingTimeSeriesWithETS, public parameters energyDynamics and use_riseTime are declared for the secondary chilled water pumps as documented in the revision history, but neither parameter is propagated to the pump models in bui.disFloCoo.
- **Fix**: Propagated energyDynamics and use_riseTime to pumFlo and pumSpe inside bui.disFloCoo.
- **Verification**: **Doubt**. Propagated energyDynamics only to pumFlo and pumSpe (matching the January 2, 2023 revision note and pump default SteadyState) rather than to ets and disFloCoo.heaCoo, because energyDynamics defaults to SteadyState and removing fluid thermal capacitance from ets.jun, ets.spl, and heaCoo makes the closed recirculation loop singular or divergent at zero district flow.

## 51. `Buildings.DHC.Loads.Heating.BuildingTimeSeriesWithETS` (**Doubt**)

- **File**: [BuildingTimeSeriesWithETS.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/Heating/BuildingTimeSeriesWithETS.mo)
- **Summary**: Unpropagated pump dynamics parameters in Heating.BuildingTimeSeriesWithETS
- **Issue**: In Heating.BuildingTimeSeriesWithETS, public parameters energyDynamics and use_riseTime are declared for the secondary heating water pumps as documented in the revision history, but neither parameter is propagated to the pump models in bui.disFloHea.
- **Fix**: Propagated energyDynamics and use_riseTime to pumFlo and pumSpe inside bui.disFloHea.
- **Verification**: **Doubt**. Propagated energyDynamics only to pumFlo and pumSpe (matching the January 2, 2023 revision note and pump default SteadyState) rather than to ets and disFloHea.heaCoo, because energyDynamics defaults to SteadyState and removing fluid thermal capacitance from ets.jun, ets.spl, and heaCoo makes the closed recirculation loop singular or divergent at zero district flow.

## 52. `Buildings.DHC.Loads.HotWater.BaseClasses.HeatExchangerPumpController`

- **File**: [HeatExchangerPumpController.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/HotWater/BaseClasses/HeatExchangerPumpController.mo)
- **Summary**: Unpropagated minimum output parameter yMin in HeatExchangerPumpController
- **Issue**: The public parameter yMin defaulted to 0.3 while conPI hardcoded yMin=0.03, which caused user overrides of yMin to be ignored. In addition, the documentation stated yMin=0.3 for a 10% design flow rate, whereas fractional pump head 0.03 in the regularized laminar region with deltaM=0.3 corresponds to about 10% of the design mass flow rate.
- **Fix**: Set the default of parameter yMin to 0.03, propagated yMin=yMin to conPI, and updated yMin=0.03 in the documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 53. `Buildings.DHC.Loads.HotWater.BaseClasses.TankValveController`

- **File**: [TankValveController.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/HotWater/BaseClasses/TankValveController.mo)
- **Summary**: Missing negative ramp rate realFalse=-1 in TankValveController
- **Issue**: The BooleanToReal block booToRea left realFalse at its default value of 0.0 before feeding the LimIntegrator block ram. Consequently, when TRet fell below TSwi - 1, der(ram.y) became 0 instead of -1/120, latching the diversion valve position permanently at 1 and routing cold return water into the middle of the tank.
- **Fix**: Set realFalse=-1 on booToRea so that ram.y ramps down at rate -1/120 s^-1 to outMin=0 when cha.y is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 54. `Buildings.DHC.Loads.HotWater.Examples.HeaterAndFixtureDirectHeatExchangerWithElectricHeat`

- **File**: [HeaterAndFixtureDirectHeatExchangerWithElectricHeat.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/HotWater/Examples/HeaterAndFixtureDirectHeatExchangerWithElectricHeat.mo)
- **Summary**: Domestic cold water inlet connected to district sink in HeaterAndFixtureDirectHeatExchangerWithElectricHeat
- **Issue**: The domestic cold water inlet genNoEle.port_aDom was connected to the district network return sink sinDis.ports[3] at 20 degC instead of the domestic cold water source souCol at 10 degC. This cross-connected the district return sink with the potable water loop and biased the heat exchanger outlet temperature upward.
- **Fix**: Changed souCol to nPorts=4 and sinDis to nPorts=2, and connected genNoEle.port_aDom to souCol.ports[4].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 55. `Buildings.DHC.Loads.HotWater.Examples.StorageTankWithExternalHeatExchanger`

- **File**: [StorageTankWithExternalHeatExchanger.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/HotWater/Examples/StorageTankWithExternalHeatExchanger.mo)
- **Summary**: Unpropagated cold water supply temperature TCol in StorageTankWithExternalHeatExchanger example
- **Issue**: The example declared parameter TCol for the domestic cold water supply temperature, but souCol hardcoded T=283.15 instead of using TCol.
- **Fix**: Assigned T(displayUnit="degC") = TCol in souCol.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 56. `Buildings.DHC.Loads.HotWater.StorageTankWithExternalHeatExchanger`

- **File**: [StorageTankWithExternalHeatExchanger.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/HotWater/StorageTankWithExternalHeatExchanger.mo)
- **Summary**: Swapped heat exchanger nominal pressure drops and wrong flow reversal flags in StorageTankWithExternalHeatExchanger
- **Issue**: In hex, stream 1 is domestic water and stream 2 is heating tank water, but dp1_nominal was assigned dat.dpHexHea_nominal and dp2_nominal was assigned dat.dpHexDom_nominal. This gave the pumped heating loop 36 times too little nominal pressure drop under default sizing and caused pumHex to over-drive heating flow even at minimum controller output. Furthermore, senTemRet on the heating loop used allowFlowReversalDom instead of allowFlowReversalHea, and hex omitted allowFlowReversal2=allowFlowReversalHea.
- **Fix**: Set dp1_nominal=dat.dpHexDom_nominal, dp2_nominal=dat.dpHexHea_nominal, and final allowFlowReversal2=allowFlowReversalHea in hex, and set final allowFlowReversal=allowFlowReversalHea in senTemRet.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 57. `Buildings.DHC.Loads.HotWater.StorageTankWithExternalHeatExchanger`

- **File**: [StorageTankWithExternalHeatExchanger.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/HotWater/StorageTankWithExternalHeatExchanger.mo)
- **Summary**: Unpropagated PI controller parameters k and Ti in StorageTankWithExternalHeatExchanger
- **Issue**: Public PI controller tuning parameters k and Ti were declared on StorageTankWithExternalHeatExchanger but were omitted in the instantiation of conPum.
- **Fix**: Propagated final k=k and final Ti=Ti to conPum.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 58. `Buildings.DHC.Loads.Steam.BaseClasses.SteamTrap`

- **File**: [SteamTrap.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/Steam/BaseClasses/SteamTrap.mo)
- **Summary**: Unconditional heating of subcooled condensate and wrong reverse-flow stream enthalpy in SteamTrap
- **Issue**: The discharge enthalpy port_b.h_outflow was unconditionally set to saturation enthalpy at atmospheric pressure, which unphysically heated subcooled incoming condensate up to TSat with positive QLos_flow. In addition, port_a.h_outflow was set to inStream(port_a.h_outflow) instead of inStream(port_b.h_outflow) when reverse flow is enabled.
- **Fix**: Capped port_b.h_outflow at the atmospheric saturation enthalpy using smoothMin(x1=inStream(port_a.h_outflow), x2=..., deltaX=100), and set port_a.h_outflow = if allowFlowReversal then inStream(port_b.h_outflow) else Medium.h_default.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 59. `Buildings.DHC.Loads.Steam.BuildingTimeSeriesAtETS`

- **File**: [BuildingTimeSeriesAtETS.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Loads/Steam/BuildingTimeSeriesAtETS.mo)
- **Summary**: Superheated steam temperature used for leaving liquid condensate enthalpy in BuildingTimeSeriesAtETS
- **Issue**: When have_prv is true, steam throttled across prv becomes superheated at TLow_nominal, whereas ControlVolumeCondensation vol discharges saturated liquid condensate at MediumSte.saturationTemperature(pLow_nominal). Evaluating MediumWat.specificEnthalpy at TLow_nominal in dh_nominal overestimated the leaving condensate enthalpy and biased dh_nominal and m_flow_nominal.
- **Fix**: Evaluated the leaving liquid condensate state in dh_nominal at MediumSte.saturationTemperature(if have_prv then pLow_nominal else pSte_nominal).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 60. `Buildings.DHC.Networks.BaseClasses.DifferenceEnthalpyFlowRate`

- **File**: [DifferenceEnthalpyFlowRate.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Networks/BaseClasses/DifferenceEnthalpyFlowRate.mo)
- **Summary**: Unpropagated regularization parameter m_flow_small in DifferenceEnthalpyFlowRate
- **Issue**: The zero-flow regularization parameter m_flow_small was passed only to PartialFourPortInterface, where it is unused, and was omitted from the enthalpy flow sensors senEntFlo1 and senEntFlo2.
- **Fix**: Propagated final m_flow_small=m_flow_small to senEntFlo1 and senEntFlo2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 61. `Buildings.DHC.Networks.BaseClasses.PartialDistribution2Medium`

- **File**: [PartialDistribution2Medium.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Networks/BaseClasses/PartialDistribution2Medium.mo)
- **Summary**: Return medium default enthalpy used on supply port port_bDisSup in PartialDistribution2Medium
- **Issue**: The supply outlet port port_bDisSup uses MediumSup, but its h_outflow start and nominal attributes were set to MediumRet.h_default instead of MediumSup.h_default. In steam-water networks this assigned liquid-water enthalpy scaling and initialization to a pure-vapor steam port.
- **Fix**: Changed start and nominal of port_bDisSup.h_outflow to MediumSup.h_default.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 62. `Buildings.DHC.Networks.BaseClasses.PartialDistribution2Pipe`

- **File**: [PartialDistribution2Pipe.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Networks/BaseClasses/PartialDistribution2Pipe.mo)
- **Summary**: Zero default mEnd_flow_nominal singularity and missing flow sum assertion in PartialDistribution2Pipe
- **Issue**: In radial two-pipe networks where mDis_flow_nominal equals sum(mCon_flow_nominal), the default mEnd_flow_nominal = mDis_flow_nominal - sum(mCon_flow_nominal) evaluated to zero, causing division by zero and assertion failures in PipeAutosize and PlugFlowPipe for pipEnd. The model also lacked an assertion ensuring mDis_flow_nominal is at least sum(mCon_flow_nominal).
- **Fix**: Updated the default binding of mEnd_flow_nominal to fall back to mCon_flow_nominal[nCon] when mDis_flow_nominal does not exceed sum(mCon_flow_nominal), and added an initial assertion verifying mDis_flow_nominal >= sum(mCon_flow_nominal) within numerical tolerance.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 63. `Buildings.DHC.Networks.BaseClasses.PartialDistribution2Pipe2Medium`

- **File**: [PartialDistribution2Pipe2Medium.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Networks/BaseClasses/PartialDistribution2Pipe2Medium.mo)
- **Summary**: Unimplemented parameter show_heaFlo in PartialDistribution2Pipe2Medium
- **Issue**: The public parameter show_heaFlo was declared and documented on PartialDistribution2Pipe2Medium, yet no enthalpy flow rate sensors or output connector were instantiated when show_heaFlo was set to true. The documentation also referenced a non-existent parameter iConDpSen.
- **Fix**: Added conditional output dH_flow[nCon] and protected DifferenceEnthalpyFlowRate array senDifEntFlo[nCon] enabled by show_heaFlo, wired them across the connection supply and return ports, and removed the unused iConDpSen paragraph from the documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 64. `Buildings.DHC.Networks.Controls.MainPump1Pipe`

- **File**: [MainPump1Pipe.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Networks/Controls/MainPump1Pipe.mo)
- **Summary**: Inverted Boolean switch logic for use_constantHeaTemShift and unguarded delta in MainPump1Pipe
- **Issue**: Because greThr.y is true during cooling and swi2 selected u3=offTMax when and2.y was false, setting use_constantHeaTemShift=false forced and2.y to false at all times and permanently applied offTMax even during cooling instead of disabling it. In addition, delta lacked a non-negativity guard when TMax - TMin < 3*dTSlo.
- **Fix**: Added protected Logical.Not block notCoo between greThr.y and and2.u1, swapped swi2.u1 and swi2.u3 so offTMax is applied only when notCoo.y and use_constantHeaTemShift are both true, and guarded delta with max(0, TMax - TMin - 3*dTSlo).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 65. `Buildings.DHC.Networks.Distribution1Pipe_R`

- **File**: [Distribution1Pipe_R.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Networks/Distribution1Pipe_R.mo)
- **Summary**: Inconsistent pipe roughness on pipEnd in Distribution1Pipe_R
- **Issue**: In Distribution1Pipe_R, Model_pipDis redeclared PipeAutosize for pipEnd without setting roughness=7e-6, leaving pipEnd at the steel pipe default of 2.5e-5 m while con[1:nCon] used 7e-6 m for PE100 pipe.
- **Fix**: Set roughness=7e-6 in the redeclare clause of Model_pipDis.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 66. `Buildings.DHC.Networks.Examples.Distribution1PipeExample`

- **File**: [Distribution1PipeExample.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Networks/Examples/Distribution1PipeExample.mo)
- **Summary**: Air-side nominal flow sizing, scalar valve replication, and wrong main-loop dp_nominal in Distribution1PipeExample
- **Issue**: The water connection pumps pumConAutoSize and pumConPlugFlow and their prescribed flow expressions used the single-unit air-side nominal flow rate mLoaHea_flow_nominal instead of the scaled water-side nominal flow rate mCon_flow_nominal, under-supplying peak water flow by a factor of 8. The flow expressions also replicated unit 1's linear valve position across all nLoa series loads, and main-loop dp_nominal erroneously included secondary branch dpSou_nominal while omitting pipEnd.dp_nominal.
- **Fix**: Sized pumConAutoSize and pumConPlugFlow with m_flow_nominal=mCon_flow_nominal and dp_nominal from each terminal unit's dpSou_nominal, vectorized mFlowConAutosize and mFlowConPlugFlow using each unit's equal-percentage valve flow fraction phi times mCon_flow_nominal, and set main-loop dp_nominal to sum(disAutoSize.con.pipDis.dp_nominal) + disAutoSize.pipEnd.dp_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 67. `Buildings.DHC.Networks.Steam.Examples.ConnectionCondensatePipe`

- **File**: [ConnectionCondensatePipe.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Networks/Steam/Examples/ConnectionCondensatePipe.mo)
- **Summary**: Subcooled steam source temperature and unscaled ramp height in ConnectionCondensatePipe example
- **Issue**: The steam mass flow source souSte omitted T=TSat, defaulting to 100 degC subcooled state at 150 kPa in a pure-vapor Steam medium where TSat is 111.4 degC. In addition, ram omitted height=m_flow_nominal, ramping mass flow to 1.0 kg/s instead of 0.0898 kg/s and overloading the condensate return pressure to 4.73 bar.
- **Fix**: Set T=TSat in souSte and height=m_flow_nominal in ram.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 68. `Buildings.DHC.Plants.BaseClasses.PartialPlant`

- **File**: [PartialPlant.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/BaseClasses/PartialPlant.mo)
- **Summary**: Swapped supply and return descriptions on plant service fluid ports
- **Issue**: In PartialPlant, the FluidPort_a connectors port_aSerAmb, port_aSerHea, and port_aSerCoo represent district return inlets to the plant, while the FluidPort_b connectors port_bSerAmb, port_bSerHea, and port_bSerCoo represent district supply outlets leaving the plant. All six connector description strings inverted supply and return, contradicting the port flow bounds, MediumHea_b, and the class documentation.
- **Fix**: Changed the description strings of port_aSerAmb, port_aSerHea, and port_aSerCoo to refer to the service return line and those of port_bSerAmb, port_bSerHea, and port_bSerCoo to refer to the service supply line.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 69. `Buildings.DHC.Plants.Combined.AllElectricCWStorage`

- **File**: [AllElectricCWStorage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/AllElectricCWStorage.mo)
- **Summary**: Invalid nominal inlet temperature on hexCoo for unequal capacity flow rates
- **Issue**: Counterflow heat exchanger hexCoo set T_a2_nominal = TConWatCooRet_nominal + dTHexCoo_nominal, assuming equal heat capacity flow rates on both sides. When the cooling tower circuit capacity flow rate exceeded the plant condenser water capacity flow rate, the implied cold-end outlet temperature fell below T_a1_nominal, yielding effectiveness greater than or equal to unity and failing initialization.
- **Fix**: Updated hexCoo.T_a2_nominal to apply the nominal approach dTHexCoo_nominal above max(TConWatCooRet_nominal, TConWatCooSup_nominal + abs(QHexCoo_flow_nominal) / mConWatCon_flow_nominal / cp_default) while keeping TCasCooEnt_nominal independent of fixed=false chiller initialization parameters.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 70. `Buildings.DHC.Plants.Combined.AllElectricCWStorage`

- **File**: [AllElectricCWStorage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/AllElectricCWStorage.mo)
- **Summary**: Missing atmospheric pressure in condenser water tank pressure boundary
- **Issue**: Pressure boundary bouConWat assigned only the gauge hydrostatic head hTan * rho_default * Modelica.Constants.g_n to the absolute pressure parameter p and omitted atmospheric pressure Modelica.Constants.p_atm. This placed the condenser water loop under sub-atmospheric pressure and triggered an assertion failure in Boundary_pT for small tank heights.
- **Fix**: Added Modelica.Constants.p_atm to bouConWat.p so that p equals atmospheric pressure plus the hydrostatic head of the tank.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 71. `Buildings.DHC.Plants.Combined.AllElectricCWStorage`

- **File**: [AllElectricCWStorage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/AllElectricCWStorage.mo)
- **Summary**: Reversed bypass valve connections and blocked internal condenser water flow reversal
- **Issue**: Bypass valve valConWatByp was connected backwards from pumConWatCon.port_b to valConWatByp.port_b and from valConWatByp.port_a to TConWatConChiLvg.port_a. In addition, propagating the service-line parameter allowFlowReversal (false by default) to internal condenser water storage, heat exchanger, and heat-pump common-pipe components blocked physical flow reversal during Tank Discharge, Charge Assist recirculation, and Heat Rejection exit.
- **Fix**: Connected pumConWatCon.port_b to valConWatByp.port_a and valConWatByp.port_b to TConWatConChiLvg.port_a, and enabled bidirectional flow unconditionally on junConWatTanEnt, junConWatHeaPumEnt, junConWatHeaPumLvg, junConWatTanLvg, hexCoo side 2, mConWatOutTan_flow, TConWatHexCooEnt, TConWatHexCooLvg, and mConWatHexCoo_flow.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 72. `Buildings.DHC.Plants.Combined.AllElectricCWStorage`

- **File**: [AllElectricCWStorage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/AllElectricCWStorage.mo)
- **Summary**: Unpropagated cooling tower circuit medium MediumConWatCoo
- **Issue**: AllElectricCWStorage declares MediumConWatCoo as the replaceable medium for the cooling tower circuit, which is hydraulically separated from the plant condenser water loop by hexCoo. Components coo, bouConWatCoo, and pumConWatCoo hardcoded Medium instead of MediumConWatCoo, causing fluid port medium mismatches whenever MediumConWatCoo was redeclared. In addition, the choices annotation on MediumConWatCoo redeclared Medium instead of MediumConWatCoo.
- **Fix**: Propagated MediumConWatCoo to coo, bouConWatCoo, and pumConWatCoo, and updated the choices annotation on MediumConWatCoo to redeclare MediumConWatCoo.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 73. `Buildings.DHC.Plants.Combined.AllElectricCWStorage`

- **File**: [AllElectricCWStorage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/AllElectricCWStorage.mo)
- **Summary**: Unpropagated dynamics parameters on tank, three-way valves, and cooling tower pumps
- **Issue**: AllElectricCWStorage omitted propagating energyDynamics to tan, use_strokeTime to valBypTan and valConWatEvaMix, and use_riseTime to pumConWatCoo. Consequently, those components retained default dynamic states even when steady-state or non-dynamic actuator settings were selected.
- **Fix**: Propagated energyDynamics to tan, use_strokeTime to valBypTan and valConWatEvaMix, and use_riseTime to pumConWatCoo.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 74. `Buildings.DHC.Plants.Combined.Controls.BaseClasses.CoolingTowerLoop`

- **File**: [CoolingTowerLoop.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/BaseClasses/CoolingTowerLoop.mo)
- **Summary**: Contradictory lag pump threshold and speed mapping values in CoolingTowerLoop documentation
- **Issue**: The CoolingTowerLoop documentation stated that the lag pump disables below 80 % speed and that pump speed mapping starts at 80 % loop output. In the equations, staPum uses yDow = 0.4 (40 %) and xPum maps loop output onto pump speed over {0, 1} (0 % to 100 %).
- **Fix**: Updated the documentation to state 40 % for the lag pump disable threshold and 0 % to 100 % for the pump speed loop mapping.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 75. `Buildings.DHC.Plants.Combined.Controls.BaseClasses.DirectHeatRecovery`

- **File**: [DirectHeatRecovery.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/BaseClasses/DirectHeatRecovery.mo)
- **Summary**: Inactive direct heat recovery controllers clamping active evaporator flow setpoint
- **Issue**: Disabled direct heat recovery controllers output y_neutral = 0.5, which chiHeaFloRes mapped to the midpoint between 1.2 * mChiWatChiHea_flow_nominal and 1.2 * mChiWatChiHea_flow_min. Feeding disabled units into MultiMin block min1 clamped mEvaChiHeaSet_flow below nominal flow whenever nChiHea >= 2 and at least one unit was not in direct heat recovery mode, and the documentation inverted the 33 % to 67 % reset endpoints.
- **Fix**: Inserted Switch array swiFlo1 controlled by heaCooAndOn.y so inactive units pass 1.2 * mChiWatChiHea_flow_nominal to min1, and corrected the reset direction in the documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 76. `Buildings.DHC.Plants.Combined.Controls.BaseClasses.ModeCondenserLoop`

- **File**: [ModeCondenserLoop.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/BaseClasses/ModeCondenserLoop.mo)
- **Summary**: Negative hysteresis and hardcoded specific heat in ModeCondenserLoop.criRatHeaRec
- **Issue**: Block criRatHeaRec computed threshold t and hysteresis h from a difference of nominal tank and heat pump capacities using a hardcoded specific heat of 4184 J/(kg.K). Whenever QHeaPum_flow_nominal exceeded the nominal tank charging heat rate, h became negative and triggered an initialization assertion failure in GreaterThreshold.
- **Fix**: Scaled criRatHeaRec.t and criRatHeaRec.h with max(mConWatHexCoo_flow_nominal*abs(TTanSet[1, 2] - TTanSet[1, 1])*cp_default, abs(QHeaPum_flow_nominal)) and documented the heat recovery rate disable criterion.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 77. `Buildings.DHC.Plants.Combined.Controls.BaseClasses.StageIndex`

- **File**: [StageIndex.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/BaseClasses/StageIndex.mo)
- **Summary**: Dropped rising edge of enable signal during stage 0 minimum runtime in StageIndex
- **Issue**: Transition enaLea from stage 0 to stage 1 gated the unlatched rising-edge detector edg with tim0.passed. Whenever u1 was true at initialization or rose before tim0 reached tSta, the instantaneous edge event was lost and StageIndex remained stuck in stage 0 after tSta elapsed.
- **Fix**: Latched edg.y with CDL.Logical.Latch block latEdg cleared when u1 is false or stage 0 is inactive, and connected latEdg.y to or2.u1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 78. `Buildings.DHC.Plants.Combined.Controls.BaseClasses.StagingPlant`

- **File**: [StagingPlant.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/BaseClasses/StagingPlant.mo)
- **Summary**: Mismatched heat recovery chiller On/Off indexing for cascading cooling stages
- **Issue**: StagingPlant generated y1ChiHea by enabling contiguous low-index units 1..hol.y[4], whereas ModeHeatRecoveryChiller assigns cascading cooling from the highest index nChiHea downward. Whenever at least one unit operated in cascading cooling and fewer than nChiHea units were active, y1ChiHea left high-index cascading-cooling units off and turned on low-index units in heating mode.
- **Fix**: Subtracted hol.y[2] from hol.y[4] to enable low-index heating and direct heat recovery units 1..(hol.y[4] - hol.y[2]) and combined that signal via logical Or with modHeaCoo.y1Coo to enable high-index cascading-cooling units.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 79. `Buildings.DHC.Plants.Combined.Controls.BaseClasses.StagingPlant`

- **File**: [StagingPlant.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/BaseClasses/StagingPlant.mo)
- **Summary**: Ungated stage-0 failsafes and unscaled OPLR hysteresis in StagingPlant
- **Issue**: Failsafe gates and1, and2, and3, and and4 checked u1Coo and u1Hea rather than active stage >= 1, allowing zero differential pressure when pumps are off in stage 0 to force stage-up at zero load. In addition, cooling OPLR hysteresis lacked abs(...) and heating OPLR hysteresis used an unscaled constant of 0.1 W.
- **Fix**: Gated cooling and heating failsafe conditions with staCoo.preIdxSta >= 1 and staHea.preIdxSta >= 1, wrapped cooling OPLR hysteresis in abs(...), and scaled heating OPLR hysteresis with 1E-4*abs(QHeaWat_flow_nominal)/2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 80. `Buildings.DHC.Plants.Combined.Controls.BaseClasses.StagingPump`

- **File**: [StagingPump.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/BaseClasses/StagingPump.mo)
- **Summary**: Inverted lag pump flow disable inequality in StagingPump documentation
- **Issue**: The StagingPump documentation stated that the lag pump is disabled when ratFlo is higher than (n - 1) / nPum - 0.03 for 10 min, contradicting the physical staging logic and CDL.Reals.Less block cmp3.
- **Fix**: Changed higher than to lower than in the lag pump disable condition in Documentation(info=...).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 81. `Buildings.DHC.Plants.Combined.Controls.BaseClasses.StagingPump`

- **File**: [StagingPump.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/BaseClasses/StagingPump.mo)
- **Summary**: Simultaneous lead and lag pump startup in StagingPump
- **Issue**: Connecting lead-pump enable y1Ena directly to staLag.u1 triggered the stage 0 to stage 1 rising-edge transition in StageIndex whenever the lead pump started, starting both the lead pump and the first lag pump simultaneously. Disabling y1Ena also left lag pumps enabled until the 30 s stage timer expired.
- **Fix**: Drove staLag.u1 with y1Ena and (up.y or staLag.preIdxSta >= 1) and reset the lag pump count to zero via swiLag whenever y1Ena is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 82. `Buildings.DHC.Plants.Combined.Controls.BaseClasses.TankCycle`

- **File**: [TankCycle.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/BaseClasses/TankCycle.mo)
- **Summary**: Disconnected initial equation forcing TankCycle to start in cycle 1
- **Issue**: The initial equation pre(idxCycTan) = idxIni.y in TankCycle was unused because hol.u[1] was driven at initialization by pre1.y with pre_u_start = false, forcing idxCycTan = 1 for the 30 min hold duration regardless of initial tank temperatures or flow.
- **Fix**: Removed the unused initial equation and routed idxIni.y into hol.u[1] at initialization using CDL blocks timIni and swiIni before switching to the feedback loop.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 83. `Buildings.DHC.Plants.Combined.Controls.BaseClasses.TankCycle`

- **File**: [TankCycle.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/BaseClasses/TankCycle.mo)
- **Summary**: Zero tank flow treated as tank discharge in TankCycle.criFlo2
- **Issue**: Block criFlo2 in TankCycle negated the positive charging flow threshold criFlo1 instead of testing for negative tank flow, causing zero or small positive tank flows to satisfy the discharging flow criterion for cycle 2.
- **Fix**: Replaced CDL.Logical.Not block criFlo2 with CDL.Reals.LessThreshold(t=-1E-3*mConWatHexCoo_flow_nominal, h=1E-3*mConWatHexCoo_flow_nominal/2) connected to mConWatOutTan_flow.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 84. `Buildings.DHC.Plants.Combined.Controls.BaseClasses.Validation.StagingPlant`

- **File**: [StagingPlant.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/BaseClasses/Validation/StagingPlant.mo)
- **Summary**: Wrong units on nominal mass flow parameters and unpropagated PLRStaTra in Validation.StagingPlant
- **Issue**: In Validation.StagingPlant, design mass flow rate parameters mChiWat_flow_nominal and mHeaWat_flow_nominal were declared with unit="W" and quantity="HeatFlowRate", and parameter PLRStaTra was not propagated to staChi.
- **Fix**: Changed unit and quantity on mChiWat_flow_nominal and mHeaWat_flow_nominal to "kg/s" and "MassFlowRate", and propagated PLRStaTra to staChi.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 85. `Buildings.DHC.Plants.Combined.Controls.BaseClasses.Validation.StagingPump`

- **File**: [StagingPump.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/BaseClasses/Validation/StagingPump.mo)
- **Summary**: Inconsistent array units on TimeTable output in Validation.StagingPump
- **Issue**: In Validation.StagingPump, TimeTable block floSpe combined mass flow rate column entries scaled by m_flow_nominal (kg/s) with dimensionless pump speed entries (1) in a single RealOutput vector y, causing a unit inconsistency on floSpe.y[2] = staDet.y.
- **Fix**: Normalized column 2 of floSpe.table to dimensionless flow ratios and scaled floSpe.y[1] with MultiplyByParameter block sca(k=m_flow_nominal) before staDet.m_flow.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 86. `Buildings.DHC.Plants.Combined.Controls.BaseClasses.ValveCondenserEvaporator`

- **File**: [ValveCondenserEvaporator.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/BaseClasses/ValveCondenserEvaporator.mo)
- **Summary**: Charge Assist deadlock from missing minimum opening floor on condenser bypass valve
- **Issue**: During Charge Assist with all chiller condenser valves closed, ctlTConWatConRet.y was connected directly to yValConWatByp without a minimum opening floor. When TConWatConRet fell below setpoint, ctlTConWatConRet.y integrated down to 0, turning off isOpe4, shutting down the condenser water pumps and air-source heat pumps, and deadlocking Charge Assist.
- **Fix**: Mapped ctlTConWatConRet.y from [0, 1] onto [yMin, 1] via CDL.Reals.Line block linValConWatByp before enaCtlValConWatByp.u1, set isOpe4 thresholds relative to yMin, and updated Documentation(info=...).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 87. `Buildings.DHC.Plants.Combined.Controls.BaseClasses.ValveCondenserEvaporator`

- **File**: [ValveCondenserEvaporator.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/BaseClasses/ValveCondenserEvaporator.mo)
- **Summary**: Unbounded flow-balancing valve openings yBalEvaChi and yBalEvaChiHea exceeding unity
- **Issue**: Parameters yBalEvaChi and yBalEvaChiHea checked only whether dpEva_other + dpVal_other - dpEva_this <= 0 before evaluating sqrt(dpVal_this / (dpEva_other + dpVal_other - dpEva_this)). Whenever the positive denominator was smaller than dpVal_this, the computed valve opening exceeded 1.
- **Fix**: Updated the guard conditions on yBalEvaChi and yBalEvaChiHea to compare total branch nominal pressure drops dpEva_other + dpVal_other <= dpEva_this + dpVal_this so both openings remain bounded at 1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 88. `Buildings.DHC.Plants.Combined.Controls.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Controls/Controller.mo)
- **Summary**: Unpropagated staging threshold parameter PLRStaTra in Controller
- **Issue**: Controller inherits parameter PLRStaTra from PartialController but omitted propagating PLRStaTra to subcomponent staPla, causing user modifications of PLRStaTra on Controller to have no effect.
- **Fix**: Added final PLRStaTra=PLRStaTra to component staPla in Controller.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 89. `Buildings.DHC.Plants.Combined.Examples.AllElectricCWStorage`

- **File**: [AllElectricCWStorage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Examples/AllElectricCWStorage.mo)
- **Summary**: Undersized two-pipe network differential pressure setpoints in Examples.AllElectricCWStorage
- **Issue**: In Examples.AllElectricCWStorage, dpChiWatSet_max and dpHeaWatSet_max were set to (sum(lDis) + lEnd) * dp_length_nominal, omitting the return main pressure drop in the two-pipe network, including the unconnected dead-end pipe lEnd, and omitting the consumer ETS control valve pressure drop.
- **Fix**: Updated dpChiWatSet_max and dpHeaWatSet_max on pla to 2*sum(lDis)*dp_length_nominal + max(loa.ets.dpConVal_nominal) for both the cooling and heating loops.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 90. `Buildings.DHC.Plants.Combined.Subsystems.BaseClasses.MultipleValves`

- **File**: [MultipleValves.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Subsystems/BaseClasses/MultipleValves.mo)
- **Summary**: Unpropagated start and nominal fluid state parameters in MultipleValves
- **Issue**: MultipleValves extends LumpedVolumeDeclarations and propagates energyDynamics to dynamic fluid junctions junInl and junOut, but omitted propagating p_start, T_start, X_start, C_start, and C_nominal.
- **Fix**: Propagated p_start, T_start, X_start, C_start, and C_nominal to junInl and junOut.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 91. `Buildings.DHC.Plants.Combined.Subsystems.BaseClasses.PartialMultiplePumps`

- **File**: [PartialMultiplePumps.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Subsystems/BaseClasses/PartialMultiplePumps.mo)
- **Summary**: Replicated pump status signal reports off pumps as running
- **Issue**: The pump status vector y1_actual[nPum] replicated the operating status of the single representative mover pum to all nPum elements. When nPum > 1 and only a subset of parallel pumps was commanded on, y1_actual falsely reported off pumps as running.
- **Fix**: Added Logical.And array andSta[nPum] to combine each unit start command preY1.y with rep.y before driving y1_actual.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 92. `Buildings.DHC.Plants.Combined.Subsystems.BaseClasses.PartialMultiplePumps`

- **File**: [PartialMultiplePumps.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Subsystems/BaseClasses/PartialMultiplePumps.mo)
- **Summary**: Unpropagated volume initialization parameters on parallel pump mover
- **Issue**: PartialMultiplePumps extends LumpedVolumeDeclarations and exposes p_start, T_start, X_start, C_start, and C_nominal, but did not propagate these initialization parameters to the internal pump component pum.
- **Fix**: Propagated p_start, T_start, X_start, C_start, and C_nominal in the constrainedby clause of pum.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 93. `Buildings.DHC.Plants.Combined.Subsystems.ChillerHeatRecoveryGroup`

- **File**: [ChillerHeatRecoveryGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Subsystems/ChillerHeatRecoveryGroup.mo)
- **Summary**: Condenser mass flow rate used instead of evaporator mass flow rate in TCasHeaLvg_nominal
- **Issue**: In the initial equation section, TCasHeaLvg_nominal divided the evaporator heat flow rate QEvaCasHeaUni_flow_nominal by the condenser design mass flow rate mConWatUni_flow_nominal instead of the evaporator design mass flow rate mChiWatUni_flow_nominal.
- **Fix**: Replaced mConWatUni_flow_nominal with mChiWatUni_flow_nominal in the initial equation for TCasHeaLvg_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 94. `Buildings.DHC.Plants.Combined.Subsystems.ChillerHeatRecoveryGroup`

- **File**: [ChillerHeatRecoveryGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Subsystems/ChillerHeatRecoveryGroup.mo)
- **Summary**: Wrong evaporator temperature argument in cascading heating nominal COP equation
- **Issue**: In the initial equation section, COPCasHea_nominal evaluated the chiller EIRFunT curve at the cascading cooling condenser temperature TCasCooLvg_nominal instead of the cascading heating evaporator leaving temperature TCasHeaLvg_nominal.
- **Fix**: Replaced TCasCooLvg_nominal with TCasHeaLvg_nominal in the x1 argument of dat.EIRFunT for COPCasHea_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 95. `Buildings.DHC.Plants.Combined.Subsystems.CoolingTowerGroup`

- **File**: [CoolingTowerGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Subsystems/CoolingTowerGroup.mo)
- **Summary**: Forced-draft cooling tower heat rejection applied to unpowered cells during partial staging
- **Issue**: When 1 <= com.nUniOn < nUni, the single Merkel instance coo operated at forced-convection fan speed y and mulOut multiplied that forced-draft heat rejection across all nUni cells while mulP scaled fan power by com.nUniOn. Unpowered cells with water flow did not switch to free-convection heat transfer.
- **Fix**: Added a protected zero-fan-speed Merkel thermal block perOff and steady-state heat adjustment heaOff when nUni > 1 so that leaving water enthalpy and TConWatSup weight com.nUniOn forced-convection cells and nUni - com.nUniOn free-convection cells.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 96. `Buildings.DHC.Plants.Combined.Subsystems.CoolingTowerGroup`

- **File**: [CoolingTowerGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Subsystems/CoolingTowerGroup.mo)
- **Summary**: Hardcoded specific heat capacity in CoolingTowerGroup nominal heat flow rate
- **Issue**: CoolingTowerGroup computed Q_flow_nominal with a hardcoded specific heat capacity of 4200 J/(kg.K), whereas the Merkel cooling tower back-calculates nominal water flow, air flow, and UA using Medium.specificHeatCapacityCp at the nominal entering water state.
- **Fix**: Computed cp_nominal from Medium.specificHeatCapacityCp at TConWatRet_nominal and used cp_nominal in Q_flow_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 97. `Buildings.DHC.Plants.Combined.Subsystems.HeatPumpGroup`

- **File**: [HeatPumpGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Subsystems/HeatPumpGroup.mo)
- **Summary**: Unpropagated actuator initial position y_start on heat pump condenser mover
- **Issue**: HeatPumpGroup declared parameter y_start for the filtered condenser pump speed but omitted y_start from the modification of SpeedControlled_y pum, causing pum to use its internal default of 0.
- **Fix**: Propagated final y_start=y_start to pum.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 98. `Buildings.DHC.Plants.Combined.Subsystems.MultiplePumpsFlow`

- **File**: [MultiplePumpsFlow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Subsystems/MultiplePumpsFlow.mo)
- **Summary**: Unconditional Divide block double-drives pump input when have_varSet is false
- **Issue**: The Divide block div1 was declared unconditionally without if have_var. When have_varSet was false, div1.u1 remained unconnected and both cst.y and div1.y drove inp.u1.
- **Fix**: Declared div1 conditionally with if have_var so that cst.y is the sole driver of inp.u1 when have_varSet is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 99. `Buildings.DHC.Plants.Combined.Subsystems.Validation.ValveOpeningFlowBalancing`

- **File**: [ValveOpeningFlowBalancing.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Combined/Subsystems/Validation/ValveOpeningFlowBalancing.mo)
- **Summary**: Wrong upper-bound threshold in flow-balancing valve opening equations
- **Issue**: The flow-balancing valve opening formulas guarded against dpf2 + dpv2 - dpf1 <= 0 and dpf1 + dpv1 - dpf2 <= 0 instead of comparing against dpv1 and dpv2. When open-branch pressure drops differed by less than dpv, the formulas produced openings greater than 1 and swapped branch resistances.
- **Fix**: Changed the threshold guards in y1 and y2 from 0 to dpv1 and dpv2 so that the higher-resistance branch remains at 1 and openings stay within [0, 1].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 100. `Buildings.DHC.Plants.Cooling.BaseClasses.TankBranch`

- **File**: [TankBranch.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Cooling/BaseClasses/TankBranch.mo)
- **Summary**: Tank temperature sensors connected outside tank insulation instead of fluid volumes
- **Issue**: Top and bottom tank temperature sensors senTemTop and senTemBot were connected to tan.heaPorTop and tan.heaPorBot outside the tank insulation instead of the fluid segment heat ports tan.heaPorVol[1] and tan.heaPorVol[nSeg].
- **Fix**: Connected senTemTop.port to tan.heaPorVol[1] and senTemBot.port to tan.heaPorVol[nSeg].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 101. `Buildings.DHC.Plants.Cooling.Controls.ChilledWaterBypass`

- **File**: [ChilledWaterBypass.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Cooling/Controls/ChilledWaterBypass.mo)
- **Summary**: Chilled water bypass valve output remains open when all chillers are off
- **Issue**: ChilledWaterBypass connected bypValCon.y directly to output y without forcing y to 0 when all chillers were off. When numChiOn dropped to 0 and chiller flow dropped to 0, zero control error left the bypass valve open during plant off periods.
- **Fix**: Added CDL Switch swiOut and Constant zer(k=0) gated by intGreThr.y so that y outputs 0 whenever no chillers are operating.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 102. `Buildings.DHC.Plants.Cooling.Controls.ChilledWaterPumpSpeed`

- **File**: [ChilledWaterPumpSpeed.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Cooling/Controls/ChilledWaterPumpSpeed.mo)
- **Summary**: Masked rising-edge reset trigger and zero reset speed in ChilledWaterPumpSpeed
- **Issue**: Controller reset logic formed orRes.y = on or twoPum.y, which remained constantly true whenever on was true and masked the rising edge of twoPum.y when the second pump staged on. In addition, conPID.y_reset defaulted to 0 instead of an operating two-pump speed.
- **Fix**: Converted on and twoPum.y into short pulses before orRes so each rising edge triggers conPID.trigger, and set conPID.y_reset to criPoiSpe.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 103. `Buildings.DHC.Plants.Cooling.Controls.ChillerStage`

- **File**: [ChillerStage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Cooling/Controls/ChillerStage.mo)
- **Summary**: Missing plant enable guard and inverted transition priority in ChillerStage
- **Issue**: Transition oneToTwo lacked an enable guard for on and had higher priority on step oneOn than transition oneToOff. When on became false while cooling load remained above the stage-down threshold, the state graph could stage on a second chiller or cycle indefinitely between oneOn and twoOn.
- **Fix**: Added Logical.And block andOneToTwo so oneToTwo.condition requires on and thrOneToTwo.y, and swapped oneOn.outPort[1] and oneOn.outPort[2] so oneToOff takes priority over oneToTwo.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 104. `Buildings.DHC.Plants.Cooling.Controls.FlowControl`

- **File**: [FlowControl.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Cooling/Controls/FlowControl.mo)
- **Summary**: Dimensional mass flow rate output on normalized valve command yVal in FlowControl
- **Issue**: FlowControl configured BooleanToReal block swiVal with realTrue = mTan_flow_nominal in kg/s on normalized output yVal, which drives a pressure-independent valve already scaled by mTan_flow_nominal. Whenever mTan_flow_nominal differed from 1 kg/s, remote charging flow scaled as mTan_flow_nominal squared and violated valve input bounds for mTan_flow_nominal > 1.
- **Fix**: Set swiVal.realTrue to 1 and added final unit="1" to yVal while keeping parameter mTan_flow_nominal for backward compatibility.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 105. `Buildings.DHC.Plants.Cooling.Controls.SelectMin`

- **File**: [SelectMin.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Cooling/Controls/SelectMin.mo)
- **Summary**: Missing default value on connectorSizing parameter nin in SelectMin
- **Issue**: Parameter nin had annotation Dialog(connectorSizing=true) without a default value of 0, leaving array dimension dpUse[nin] unbound during standalone model checking in OpenModelica.
- **Fix**: Added min=0 and default value 0 to parameter nin in SelectMin.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 106. `Buildings.DHC.Plants.Cooling.Controls.TankStatus`

- **File**: [TankStatus.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Cooling/Controls/TankStatus.mo)
- **Summary**: Inverted initial hysteresis state and overlapping deadband check in TankStatus
- **Issue**: Hysteresis block hysCha used default pre_y_start=false before logical negation not1, initializing tanks with top temperature in [TLow, TLow + dTHys] as charged. In addition, assMes only checked THig > TLow instead of non-overlapping hysteresis thresholds THig - dTHys > TLow + dTHys, and y[1] and y[2] were not mutually guarded under temperature inversion.
- **Fix**: Set hysCha.pre_y_start to true, updated TTanTopChe, TTanBotChe, and assMes to verify THig - dTHys > TLow + dTHys, and guarded y[2] with not hysEmp.y.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 107. `Buildings.DHC.Plants.Cooling.ElectricChillerParallel`

- **File**: [ElectricChillerParallel.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Cooling/ElectricChillerParallel.mo)
- **Summary**: Unscaled total nominal flow rates and unpropagated dynamics in ElectricChillerParallel
- **Issue**: CoolingTowersWithBypass cooTowWitByp expects the total condenser water flow rate across all numChi towers, but ElectricChillerParallel passed single-chiller mCW_flow_nominal, halving per-tower nominal heat rejection capacity and quadrupling tower pressure drop. Plant-level CHW sensors and junctions also used single-chiller mCHW_flow_nominal, and energyDynamics and strokeTime were not propagated to mulChiSys and cooTowWitByp.
- **Fix**: Scaled cooTowWitByp.m_flow_nominal and plant-level CHW sensor and junction nominal flow rates by numChi, and propagated energyDynamics and strokeTime to mulChiSys and cooTowWitByp.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 108. `Buildings.DHC.Plants.Cooling.Subsystems.CoolingTowersParallel`

- **File**: [CoolingTowersParallel.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Cooling/Subsystems/CoolingTowersParallel.mo)
- **Summary**: Unscaled nominal and regularization mass flow rates in parallel cooling tower branches
- **Issue**: The model inherits m_flow_nominal from PartialTwoPortInterface as the total nominal mass flow rate between port_a and port_b. However, it passed m_flow_nominal and m_flow_small unscaled to both the individual parallel tower branches and the combined-flow outlet sensor senTem, creating a factor-of-num mismatch.
- **Fix**: Scaled the per-tower flow parameters in dat, cooTow, and val by 1/num while retaining the total subsystem flow parameters on senTem.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 109. `Buildings.DHC.Plants.Cooling.Subsystems.CoolingTowersWithBypass`

- **File**: [CoolingTowersWithBypass.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Cooling/Subsystems/CoolingTowersWithBypass.mo)
- **Summary**: Missing Td propagation and SimpleController enumeration mismatch in cooling towers with bypass
- **Issue**: The derivative time constant parameter Td was never propagated to the tower speed controller cooTowSpeCon. Furthermore, bypValCon and cooTowSpeCon received Modelica.Blocks.Types.SimpleController values instead of Buildings.Controls.OBC.CDL.Types.SimpleController values.
- **Fix**: Propagated final Td = Td to cooTowSpeCon, set bypValCon.controllerType to Buildings.Controls.OBC.CDL.Types.SimpleController.PI, and mapped controllerType to Buildings.Controls.OBC.CDL.Types.SimpleController on cooTowSpeCon while preserving the public parameter type.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 110. `Buildings.DHC.Plants.Cooling.Subsystems.CoolingTowersWithBypass`

- **File**: [CoolingTowersWithBypass.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Cooling/Subsystems/CoolingTowersWithBypass.mo)
- **Summary**: Wrong m_flow_small regularization and nominal flow propagation in cooling towers with bypass
- **Issue**: The model assigned m_flow_small = m_flow_nominal to both cooTowSys and senTCWSup, which blended reverse-flow enthalpy into the leaving temperature sensor across the entire part-load operating range. In addition, cooTowSys received m_flow_nominal/num instead of the total subsystem flow rate.
- **Fix**: Assigned final m_flow_small = m_flow_small and final m_flow_nominal = m_flow_nominal on cooTowSys and assigned final m_flow_small = m_flow_small on senTCWSup.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 111. `Buildings.DHC.Plants.Cooling.Subsystems.Examples.CoolingTowersParallel`

- **File**: [CoolingTowersParallel.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Cooling/Subsystems/Examples/CoolingTowersParallel.mo)
- **Summary**: Oversized nominal fan power violating PFan_Q_flow_nominal lower bound in parallel cooling tower example
- **Issue**: The example set PFan_nominal = 4800 W on a two-cell subsystem with total nominal water flow of 0.5 kg/s and per-cell cooling capacity of -5816 W. The resulting ratio PFan_Q_flow_nominal = -0.825 violated the lower bound min = -0.1 in BaseCoolingTower.
- **Fix**: Reduced PFan_nominal in tow from 4800 W to 250 W so that PFan_Q_flow_nominal equals -0.043 within the valid range [-0.1, 0].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 112. `Buildings.DHC.Plants.Cooling.Subsystems.Examples.CoolingTowersWithBypass`

- **File**: [CoolingTowersWithBypass.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Cooling/Subsystems/Examples/CoolingTowersWithBypass.mo)
- **Summary**: Oversized nominal fan power violating PFan_Q_flow_nominal lower bound in cooling tower with bypass example
- **Issue**: The example set PFan_nominal = 4800 W on a two-cell subsystem with total nominal water flow of 0.5 kg/s and per-cell cooling capacity of -5816 W. The resulting ratio PFan_Q_flow_nominal = -0.825 violated the lower bound min = -0.1 in BaseCoolingTower.
- **Fix**: Reduced PFan_nominal in tow from 4800 W to 250 W so that PFan_Q_flow_nominal equals -0.043 within the valid range [-0.1, 0].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 113. `Buildings.DHC.Plants.Steam.BaseClasses.BoilerPolynomial`

- **File**: [BoilerPolynomial.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Steam/BaseClasses/BoilerPolynomial.mo)
- **Summary**: QuadraticLinear efficiency curve evaluated at upstream inlet pressure instead of drum saturation temperature
- **Issue**: For the QuadraticLinear efficiency curve, the boiler efficiency evaluated saturationTemperature(port_a.p) upstream of the liquid flow resistance res instead of the actual saturated drum temperature vol.T at port_b.p.
- **Fix**: Replaced MediumSte.saturationTemperature(port_a.p) with vol.T in the QuadraticLinear branch of eta.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 114. `Buildings.DHC.Plants.Steam.BaseClasses.Examples.ControlVolumeEvaporation`

- **File**: [ControlVolumeEvaporation.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Steam/BaseClasses/Examples/ControlVolumeEvaporation.mo)
- **Summary**: Unphysical sub-saturated steam boundary temperature during reverse flow in evaporation volume example
- **Issue**: The steam boundary bou omitted parameter T at p = 1 MPa and MediumSte used its 100 degC default temperature, which is 80 K below saturation. During reverse flow into port_b, bou injected unphysical sub-saturated vapor into the saturated control volumes.
- **Fix**: Set T = MediumSte.saturationTemperature(p_start) on bou and updated T_default and p_default in MediumSte to match the 1 MPa saturated operating point while preserving p_start and the prescribed heat loss.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 115. `Buildings.DHC.Plants.Steam.Examples.SingleBoiler`

- **File**: [SingleBoiler.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Steam/Examples/SingleBoiler.mo)
- **Summary**: Undersized feedwater and condensate return pump curves clipping loop flow below nominal setpoint
- **Issue**: The pump performance curves perPumFW and perPumCNR assumed a water density of 1000 kg/m3 instead of 100 degC condensate density and omitted check-valve, boiler, and expansion-vessel pressure differences. As a result, both pumps saturated and loop mass flow clipped below m_flow_nominal = 1 kg/s.
- **Fix**: Computed volumetric flow rates in perPumFW and perPumCNR using MediumWat default condensate density and added check-valve, boiler, and expansion-vessel pressure margins to the pump head curves.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 116. `Buildings.DHC.Plants.Steam.SingleBoiler`

- **File**: [SingleBoiler.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/DHC/Plants/Steam/SingleBoiler.mo)
- **Summary**: Ignored pBoi_start parameter and invalid steady-state initialization and dynamics handling in SingleBoiler
- **Issue**: The boiler instance boi hardcoded final p_start = pTanFW instead of propagating public parameter pBoi_start. In addition, hardcoded fixed_p_start = true overdetermined steady-state initialization, while steady-state energy or mass balances disconnected the pressure controller input boi.y and left steam pressure uncontrolled.
- **Fix**: Propagated pBoi_start to boi.p_start, disabled boi.fixed_p_start when steady-state initialization or steady-state mass balance is selected, and added an initial assertion disallowing steady-state energy or mass balances.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

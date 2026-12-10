# Physics and Mathematics Bug Report for `Buildings.Air`

This report documents 9 physics, mathematics, dimensional, and control issues identified and corrected across 6 Modelica files in `Buildings.Air`. Independent verification was performed using separate LLM models (`pro` and `flash`) alongside OpenModelica `checkModel` validation.

## 1. `Buildings.Air.Systems.SingleZone.VAV.BaseClasses.ControllerChillerDXHeatingEconomizer`

- **File**: [ControllerChillerDXHeatingEconomizer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Air/Systems/SingleZone/VAV/BaseClasses/ControllerChillerDXHeatingEconomizer.mo)
- **Summary**: Ungated heating coil control signal when supply fan is off
- **Issue**: The supply fan control output yFan is switched to zero by swiFan whenever orFan.y is false, stopping all supply airflow. However, the heating coil control output yHea was connected directly from conSup.yHea without gating on orFan.y. When the fan switches off while the PI controller integral term in conSup.conHeaCoi remains positive, yHea stays positive at zero airflow, drawing unphysical electric heating power and overheating stagnant air in the heating coil.
- **Fix**: Added a protected switch swiHea gated by orFan.y so that yHea outputs zero whenever the supply fan is off and passes conSup.yHea otherwise.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 2. `Buildings.Air.Systems.SingleZone.VAV.ChillerDXHeatingEconomizer`

- **File**: [ChillerDXHeatingEconomizer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Air/Systems/SingleZone/VAV/ChillerDXHeatingEconomizer.mo)
- **Summary**: Constant supply fan speed output y_actual and hardcoded fanSup.dp_nominal
- **Issue**: The output y_actual was connected to fanSup.y_actual on a mass-flow-controlled fan without a pressure curve, for which FlowMachineInterface sets normalized speed r_N and y_out to a constant 1.0 at all flow rates including zero flow. In addition, fanSup hardcoded dp_nominal to 875 Pa instead of propagating the model parameter dp_nominal.
- **Fix**: Propagated max(dp_nominal, Modelica.Constants.small) to fanSup.dp_nominal and added a protected gain norFanFlo with unit-consistent gain 1/mAir_flow_nominal to compute y_actual from fanSup.m_flow_actual.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 3. `Buildings.Air.Systems.SingleZone.VAV.ChillerDXHeatingEconomizer`

- **File**: [ChillerDXHeatingEconomizer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Air/Systems/SingleZone/VAV/ChillerDXHeatingEconomizer.mo)
- **Summary**: Hardcoded nominal entering chilled water temperature in cooling coil cooCoi
- **Issue**: The cooling coil cooCoi hardcoded its nominal entering water temperature T_a1_nominal to 279.15 K instead of propagating the class parameter TSupChi_nominal, mis-sizing the nominal heat transfer conductance UA_nominal whenever TSupChi_nominal differs from 279.15 K.
- **Fix**: Changed cooCoi.T_a1_nominal from 279.15 to TSupChi_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 4. `Buildings.Air.Systems.SingleZone.VAV.ChillerDXHeatingEconomizer`

- **File**: [ChillerDXHeatingEconomizer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Air/Systems/SingleZone/VAV/ChillerDXHeatingEconomizer.mo)
- **Summary**: Ignored hydraulic and motor efficiencies in chilled water pump pumChiWat
- **Issue**: The chilled water pump pumChiWat specifies per.efficiency(eta={1}) and per.motorEfficiency(eta={0.9}) without providing a pressure curve in per.pressure and without setting per.etaHydMet or per.etaMotMet. In Buildings.Fluid.Movers.Data.Generic, when havePressureCurve is false, both efficiency methods default to NotProvided, which ignores the specified efficiencies and hardcodes hydraulic and motor efficiencies to 0.7 and 0.7. Consequently, total pump efficiency evaluated to 0.49 instead of 0.90, overpredicting pump electric power by 83.7 percent.
- **Fix**: Set etaHydMet to HydraulicEfficiencyMethod.Efficiency_VolumeFlowRate and etaMotMet to MotorEfficiencyMethod.Efficiency_VolumeFlowRate in pumChiWat.per so that the specified hydraulic efficiency of 1.0 and motor efficiency of 0.9 are used.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 5. `Buildings.Air.Systems.SingleZone.VAV.ChillerDXHeatingEconomizer`

- **File**: [ChillerDXHeatingEconomizer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Air/Systems/SingleZone/VAV/ChillerDXHeatingEconomizer.mo)
- **Summary**: Outdoor air CO2 concentration specified as mole fraction instead of mass fraction
- **Issue**: The outdoor air source out set trace substance concentration C to 0.0004, which is the 400 ppmv mole fraction rather than the CO2 mass fraction expected by species conservation and Buildings.Fluid.Sensors.PPM, underpredicting outdoor CO2 concentration by 34 percent.
- **Fix**: Updated out.C to 400E-6 * Modelica.Media.IdealGases.Common.SingleGasesData.CO2.MM / Modelica.Media.IdealGases.Common.SingleGasesData.Air.MM so that 400 ppmv outdoor CO2 is expressed as a mass fraction. Kept the public component senTraSub unchanged to preserve backward compatibility of the public interface.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 6. `Buildings.Air.Systems.SingleZone.VAV.Examples.BaseClasses.Room`

- **File**: [Room.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Air/Systems/SingleZone/VAV/Examples/BaseClasses/Room.mo)
- **Summary**: Infiltration CO2 mole-fraction error, hardcoded nC array size, and unpropagated mAir_flow_nominal in Room
- **Issue**: Infiltration boundaries sinInf and souInf set C to fill(0.0004, 1), treating the 400 ppmv CO2 mole fraction as a mass fraction and hardcoding array size 1 even when default MediumA has nC equal to 0. In addition, the required parameter mAir_flow_nominal was never propagated to the thermal zone model roo.
- **Fix**: Propagated mAir_flow_nominal to roo.m_flow_nominal, updated sinInf.C and souInf.C to fill(400E-6 * CO2.MM / Air.MM, MediumA.nC), set roo.use_C_flow to MediumA.nC > 0, and routed occupant CO2 generation through a protected array gaiCO2[MediumA.nC] so the model is valid for both nC equal to 0 and nC equal to 1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 7. `Buildings.Air.Systems.SingleZone.VAV.Examples.Guideline36`

- **File**: [Guideline36.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Air/Systems/SingleZone/VAV/Examples/Guideline36.mo)
- **Summary**: Inconsistent design outdoor airflow rate and maximum fan speed in Guideline36 example
- **Issue**: In Guideline36, occupied heating under ASHRAE 62.1 with default zonDisEff_heat equal to 0.8 requires VMinOA_flow equal to (0.0144 + 0.0075) / 0.8 = 0.027375 m3/s, which exceeded VOutDes_flow equal to 0.025 m3/s, violating VOutMinSet_flow.max and clamping heating outdoor air below the required rate. In addition, maxCooSpe and the maximum-speed damper limits were parameterized for a fan speed of 1.0 while con.supFanSpe_max remained at its default of 0.9.
- **Fix**: Updated con.VOutDes_flow to 0.027375, con.outDamDesFloMinSpe to 0.438, con.outDamDesFloMaxSpe to 0.0438, and con.supFanSpe_max to 1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 8. `Buildings.Air.Systems.SingleZone.VAV.Examples.OptimalStart.BaseClasses.ZoneWithAHUG36`

- **File**: [ZoneWithAHUG36.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Air/Systems/SingleZone/VAV/Examples/OptimalStart/BaseClasses/ZoneWithAHUG36.mo)
- **Summary**: Unscaled outdoor air damper limits and undersized VOutDes_flow and minSpe in ZoneWithAHUG36
- **Issue**: ZoneWithAHUG36 connects con.yOutDam directly to the outdoor air mass flow fraction input hvac.uEco while leaving outDamMinFloMinSpe, outDamMinFloMaxSpe, outDamDesFloMinSpe, and outDamDesFloMaxSpe at their unscaled defaults of 0.4, 0.3, 0.9, and 0.8, supplying up to 5.7 times design outdoor airflow when the economizer is disabled. Moreover, occupied heating requires VMinOA_flow equal to (0.4989 + 0.2075) / 0.8 = 0.883 m3/s, which exceeded both VOutDes_flow equal to 0.71 m3/s and the total supply airflow of 0.506 m3/s at minSpe equal to 0.1, while supFanSpe_max defaulted to 0.9 instead of matching maxCooSpe equal to 1.
- **Fix**: Set minSpe and supFanSpe_min to 0.18, supFanSpe_max to 1, VOutMin_flow to 0.4989, and VOutDes_flow to 0.883, and scaled outDamMinFloMinSpe, outDamMinFloMaxSpe, outDamDesFloMinSpe, and outDamDesFloMaxSpe by the supply volumetric flow rates at minimum and maximum fan speeds.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 9. `Buildings.Air.Systems.SingleZone.VAV.Examples.OptimalStart.ConventionalSpring`

- **File**: [ConventionalSpring.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Air/Systems/SingleZone/VAV/Examples/OptimalStart/ConventionalSpring.mo)
- **Summary**: Unoccupied optimal-start preconditioning forces 40 percent outdoor air intake in ConventionalSpring
- **Issue**: ConventionalSpring connected or2.y (optSta.optOn or occSch.occupied) to zonAHUOpt.uOcc, causing ControllerChillerDXHeatingEconomizer to enable 40 percent minimum outdoor air ventilation throughout unoccupied morning optimal-start preheating and precooling.
- **Fix**: Connected occSch.occupied directly to zonAHUOpt.uOcc so that minimum outdoor air fraction remains zero during unoccupied optimal-start preconditioning while heaOnTRoo and chiOnTRoo enable the supply fan to meet the shifted room temperature setpoints. Kept the public block or2 to preserve backward compatibility of the public interface.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

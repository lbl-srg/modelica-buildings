# Physics and Mathematics Bug Report for `Buildings.Controls`

This report documents 268 physics, mathematics, dimensional, and control issues identified and corrected across 204 Modelica files in `Buildings.Controls`. Independent verification was performed using separate LLM models (`pro` and `flash`) alongside OpenModelica `checkModel` validation.

## 1. `Buildings.Controls.Continuous.LimPID`

- **File**: [LimPID.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/Continuous/LimPID.mo)
- **Summary**: Division by zero in LimPID when controller gain k is zero
- **Issue**: Parameter k has min=0, which permits k = 0. However, gainTrack computes 1/(k*Ni) whenever integral action is active, and intRes computes y_reset_internal/k whenever reset is enabled. Setting k = 0 therefore causes division by zero.
- **Fix**: Guarded the divisions by k in gainTrack and intRes using k > Modelica.Constants.small, returning 0 when k is at or below Modelica.Constants.small.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 2. `Buildings.Controls.DemandResponse.Client`

- **File**: [Client.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/DemandResponse/Client.mo)
- **Summary**: Inverted load-shedding factor in DemandResponse.Client
- **Issue**: Input yShed represents the fraction of baseline load to shed. Multiplying PPreNoShe[1] directly by yShed inverted the shed fraction for all yShed values other than 0.5 and produced negative power predictions for negative yShed values. In addition, the description of ECon stated electrical power instead of electrical energy.
- **Fix**: Added protected Constant one and Subtract remLoad to compute 1 - yShed and connected remLoad.y to she.u2 so predicted power during shedding equals (1 - yShed) * PPreNoShe[1]. Updated the Documentation formula and changed the description of ECon to Consumed electrical energy.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 3. `Buildings.Controls.Discrete.BooleanDelay`

- **File**: [BooleanDelay.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/Discrete/BooleanDelay.mo)
- **Summary**: Premature input sampling at initialization in BooleanDelay
- **Issue**: In BooleanDelay, the when condition {sampleTrigger, initial()} executed ySample := u at initialization even when sampleTrigger was false because the simulation start time differed from startTime. At the first sample instant, the block output u(t_0) instead of false.
- **Fix**: Added start=false to ySample and guarded the assignments inside the when clause with if sampleTrigger so y and ySample initialize to false when sampleTrigger is false at initial().
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 4. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Controller.mo)
- **Summary**: Freeze protection switch zeroes or caps hot-water plant requests in VAV.Controller
- **Issue**: Switch intSwi replaced plaReq.yHotWatPlaReq with frePro.yHotWatPlaReq whenever yFreProSta exceeded zero. During Stage 2 freeze protection after Stage 1 cleared, frePro.yHotWatPlaReq dropped to 0 and overrode active heating plant requests to 0, and during Stages 1 and 3 it capped three-request plant demand down to minHotWatReq.
- **Fix**: Inserted protected CDL.Integers.Max maxHotWatPlaReq taking the maximum of frePro.yHotWatPlaReq and plaReq.yHotWatPlaReq at intSwi.u1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 5. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Controller.mo)
- **Summary**: Relief damper control bypasses freeze protection overrides in VAV.Controller
- **Issue**: Input retFanDpCon.u1MinOutAirDam was connected to ecoCon.yEnaMinOut upstream of freeze protection, keeping the relief damper enabled during Stage 2 freeze protection when all outdoor air dampers are closed. In addition, yRelDam connections bypassed freeze protection and did not close during Stage 3 shutdown.
- **Fix**: Gated retFanDpCon.u1MinOutAirDam with yFreProSta < 2 via protected LessThreshold lesSta2 and And minOutDamOpe, and gated yRelDam to 0 during Stage 3 freeze protection via protected Switch swiRelDam.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 6. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Controller.mo)
- **Summary**: Unconnected AHU two-position relief damper command in VAV.Controller
- **Issue**: When buiPreCon equals PressureControl.ReliefFan and have_ahuRelFan is true, relFanCon.y1RelDam was left unconnected while y1RelDam mirrored y1RelFan through frePro.y1RelDam. This prevented the motorized two-position relief damper from opening for passive pressure relief before the relief fan staged on.
- **Fix**: Connected relFanCon.y1RelDam through a protected Logical.And block gated off during Stage 3 freeze protection to y1RelDam when have_ahuRelFan is true, while preserving the frePro.y1RelDam pass-through when have_ahuRelFan is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 7. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Controller` (**Doubt**)

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Controller.mo)
- **Summary**: Unit mismatch on temperature loop gains kVal and kFrePro in VAV.Controller
- **Issue**: Parameters kVal and kFrePro were declared with unit 1 despite multiplying unnormalized Kelvin temperature errors in SupplySignals (which declares kTSup with final unit 1/K) and FreezeProtection. Subcomponent gains kRelDam and kRetFan also have unnormalized pressure and airflow errors in external SetPoints blocks.
- **Fix**: Changed the unit attribute of kVal and kFrePro in VAV.Controller (and k in SetPoints.FreezeProtection) from 1 to 1/K. Left kRelDam and kRetFan at unit 1 because SetPoints.ReliefDamper and SetPoints.ReturnFanAirflowTracking are outside the allowed edit list and declare unit 1.
- **Verification**: **Doubt**. Parameters kRelDam and kRetFan were left with unit 1 because their target subcomponents SetPoints.ReliefDamper and SetPoints.ReturnFanAirflowTracking lie outside the assigned file list and declare k with unit 1.

## 8. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Economizers.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Economizers/Controller.mo)
- **Summary**: Ignored economizer high-limit disable and fan-off overrides with return fan in Economizers.Controller
- **Issue**: When buiPreCon was ReturnFanMeasuredAir or ReturnFanDp, Economizers.Controller left enaDis.yOutDam_max unconnected and used Modulations.ReturnFan with yOutDam hardcoded to 1, keeping the outdoor air damper fully open when disabled or off and permanently disabling return-damper minimum outdoor air control in sepAFMS and sepDp. It also failed to force yRelDam to 0 when the supply fan was off.
- **Fix**: Added protected Line, Min, and Switch blocks in Economizers.Controller for return-fan configurations so yOutDam modulates between yOutDam_min and enaDis.yOutDam_max, closes to outDamPhy_min when u1SupFan is false, feeds sepAFMS.uOutDam and sepDp.uOutDam, and closes yRelDam to 0 when u1SupFan is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 9. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Economizers.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Economizers/Controller.mo)
- **Summary**: Missing pressure unit attribute on dpAbsMinOutDam in Economizers.Controller
- **Issue**: Public parameter dpAbsMinOutDam lacked unit Pa, making it inconsistent with VAV.Controller.dpAbsMinOutDam and SeparateWithDP.dpAbsMinOutDam.
- **Fix**: Added unit="Pa" to parameter dpAbsMinOutDam.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 10. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Economizers.Subsequences.Enable`

- **File**: [Enable.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Economizers/Subsequences/Enable.mo)
- **Summary**: Inverted temperature and enthalpy cutoff logic in Economizers.Subsequences.Enable
- **Issue**: Hysteresis blocks hysOutTem and hysOutEnt output true when outdoor temperature or enthalpy exceeds the high-limit cutoff, so or2.y represents the economizer disable condition. Connecting or2.y directly to truFalHol.u without negation disabled the economizer below the cutoff and enabled it above the cutoff.
- **Fix**: Inserted protected CDL.Logical.Not notOr2 between or2.y and truFalHol.u so the economizer is enabled when neither outdoor temperature nor enthalpy exceeds its cutoff limit.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 11. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Economizers.Subsequences.Limits.Common`

- **File**: [Common.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Economizers/Subsequences/Limits/Common.mo)
- **Summary**: Economizer free-cooling lockout during unoccupied cooling modes in Limits.Common
- **Issue**: In Limits.Common, yOutDam_max and yRetDam_min were gated by u1SupFan and uOpeMod == occupied rather than u1SupFan alone, forcing yOutDam_max to outDamPhy_min and yRetDam_min to retDamPhy_max during unoccupied coolDown and setUp modes and locking out economizer free cooling.
- **Fix**: Added protected Not notSupFan and Switch blocks outDamMaxFanSwi and retDamMinFanSwi so yOutDam_max equals outDamPhy_max and yRetDam_min equals retDamPhy_min whenever u1SupFan is true, while minimum outdoor air limits remain active only in occupied mode.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 12. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Economizers.Subsequences.Limits.Common`

- **File**: [Common.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Economizers/Subsequences/Limits/Common.mo)
- **Summary**: Missing PI reset on transition into occupied mode in Limits.Common
- **Issue**: Reset input damLimCon.trigger was wired to u1SupFan instead of and3.y (u1SupFan and occupied). When transitioning from warmUp or coolDown into occupied mode with the supply fan already running, damLimCon failed to reset accumulated integrator windup.
- **Fix**: Connected and3.y instead of u1SupFan to damLimCon.trigger so the minimum outdoor air PI controller resets when minimum outdoor air control is enabled.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 13. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Economizers.Subsequences.Limits.SeparateWithAFMS`

- **File**: [SeparateWithAFMS.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Economizers/Subsequences/Limits/SeparateWithAFMS.mo)
- **Summary**: Missing loop disable switch on minimum outdoor air controller in Limits.SeparateWithAFMS
- **Issue**: Minimum outdoor air controller conMinOA fed minOutDamPos and maxRetDamPos directly without a disable switch when enaMinCon.y was false, allowing integrator windup while off or unoccupied to open yMinOutDam to 100% and latch enaDis.
- **Fix**: Inserted protected Switch swiMinOA gated by enaMinCon.y to zero the control signal when disabled, and gated latch set and clear logic with enaMinCon.y and notEnaMinCon.y.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 14. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Economizers.Subsequences.Limits.SeparateWithAFMS`

- **File**: [SeparateWithAFMS.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Economizers/Subsequences/Limits/SeparateWithAFMS.mo)
- **Summary**: Swapped return air damper limit switches in Limits.SeparateWithAFMS
- **Issue**: When return air damper minimum outdoor air control was disabled (enaDis.y == false), retDamPosMaxSwi.u3 was wired to retDamPhyPosMinSig.y (0) and retDamPosMinSwi.u3 was wired to retDamPhyPosMaxSig.y (1), inverting the damper bounds to yRetDam_max = 0 and yRetDam_min = 1.
- **Fix**: Connected retDamPhyPosMaxSig.y to retDamPosMaxSwi.u3 and drove retDamPosMinSwi.u2 with u1SupFan so return air damper limits revert to [retDamPhy_min, retDamPhy_max] whenever u1SupFan is true and return-damper minimum outdoor air control is inactive.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 15. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Economizers.Subsequences.Limits.SeparateWithDP`

- **File**: [SeparateWithDP.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Economizers/Subsequences/Limits/SeparateWithDP.mo)
- **Summary**: Inverted control action and physical limits on maxRetDam in Limits.SeparateWithDP
- **Issue**: Controller maxRetDam used reverseActing=true and connected its [0, 1] output directly to retDamPosMaxSwi.u1, opening yRetDam_max when dpMinOutDam fell below setpoint (positive feedback), resetting yRetDam_max to 0 instead of retDamPhy_max on enable, and ignoring physical damper bounds.
- **Fix**: Mapped maxRetDam.y on [0, 1] linearly to [retDamPhy_max, retDamPhy_min] via protected Constant zerDp and Line maxRetDamPos before feeding retDamPosMaxSwi.u1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 16. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Economizers.Subsequences.Limits.SeparateWithDP`

- **File**: [SeparateWithDP.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Economizers/Subsequences/Limits/SeparateWithDP.mo)
- **Summary**: Non-resetting zero-DP threshold and excessive hysteresis on enaDis in Limits.SeparateWithDP
- **Issue**: Block greThr used threshold t = 0 with hysteresis h = 1 Pa on a non-negative differential pressure setpoint, preventing greThr.y from ever resetting to false at 0 Pa. In addition, gai multiplied moaP.y by 1.1 instead of adding 0.10 and gre used h = 0.05, undercutting the enaDis latch re-enable threshold at high fan speed.
- **Fix**: Set greThr threshold to max(1e-3, 0.01*dpDesMinOutDam) with half-width hysteresis so t - h > 0, replaced MultiplyByParameter gai(k=1.1) with AddParameter gai(p=0.10), and reduced hysteresis h on les and gre to 0.01.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 17. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Economizers.Subsequences.Limits.SeparateWithDP`

- **File**: [SeparateWithDP.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Economizers/Subsequences/Limits/SeparateWithDP.mo)
- **Summary**: Return air damper minimum limit locked to maximum during economizer cooling in Limits.SeparateWithDP
- **Issue**: Switch retDamPosMinSwi was controlled by enaDis.y instead of supply fan status, setting yRetDam_min to retDamPhy_max (1.0) whenever the economizer outdoor air damper opened and locking the return air damper open during free cooling.
- **Fix**: Connected u1SupFan instead of enaDis.y to retDamPosMinSwi.u2 so yRetDam_min remains at retDamPhy_min whenever the supply fan is running.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 18. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Economizers.Subsequences.Modulations.ReturnFan`

- **File**: [ReturnFan.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Economizers/Subsequences/Modulations/ReturnFan.mo)
- **Summary**: Relief damper fails to track complement of return air damper in Modulations.ReturnFan
- **Issue**: In Modulations.ReturnFan, relDamPos mapped uTSup directly to [0, 1] while ignoring uRetDam_min and uRetDam_max, opening yRelDam to 1.0 when the economizer was disabled during cooling and leaving yRelDam at 0.5 when uTSup equaled 0.
- **Fix**: Replaced Line relDamPos and Constant zer with CDL.Reals.Subtract relDamPos computing yRelDam = 1 - retDamPos.y.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 19. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.Economizers.Validation.Controller_Mod_DamLim`

- **File**: [Controller_Mod_DamLim.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/Economizers/Validation/Controller_Mod_DamLim.mo)
- **Summary**: Missing dpDesMinOutDam binding and unnormalized airflows in Validation.Controller_Mod_DamLim
- **Issue**: Validation model Controller_Mod_DamLim omitted dpDesMinOutDam = 300 on eco1 so dpDam2 (120 to 172 Pa) never crossed minDp (10.08 Pa), and passed m3/s airflow parameters directly into dimensionless normalized inputs.
- **Fix**: Set final dpDesMinOutDam=300 on eco1 and normalized the volumetric airflow source parameters by a protected design outdoor airflow parameter VOutDes_flow = 1 m3/s.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 20. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.FreezeProtection`

- **File**: [FreezeProtection.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/FreezeProtection.mo)
- **Summary**: Bypassed freeze protection actuator overrides when freeze-stat is hardwired to equipment
- **Issue**: When freSta equaled FreezeStat.Hardwired_to_equipment, conditional guards removed all actuator override switches and gates and connected raw inputs directly to outputs, disconnecting all Stage 1, Stage 2, and software Stage 3 freeze protection overrides.
- **Fix**: Removed not freSta == Hardwired_to_equipment from all Stage 3 switch and gate declarations, removed redundant pass-through blocks gai through gai7, and restricted pass-through blocks or1, or4, or5, and or6 to not have_frePro.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 21. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.FreezeProtection`

- **File**: [FreezeProtection.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/FreezeProtection.mo)
- **Summary**: DX cooling coil commanded to 100% during Stage 3 freeze shutdown in SetPoints.FreezeProtection
- **Issue**: In Stage 3 freeze protection, cooCoiVal set yCooCoi to 1.0 even when cooCoi equaled CoolingCoil.DXCoil while all fans were shut off, and y1EneCHWPum was energized even when cooCoi was not WaterBased.
- **Fix**: Added protected Constant cooCoiFrePos setting Stage 3 cooling command to 1 for WaterBased and 0 for DXCoil, and gated y1EneCHWPum with cooCoi == WaterBased via protected Constant hasCHWPum and And eneCHWPum.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 22. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.FreezeProtection`

- **File**: [FreezeProtection.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/FreezeProtection.mo)
- **Summary**: Permanent Stage 2 latch deadlock in SetPoints.FreezeProtection
- **Issue**: Stage 2 hold block holSta2 dropped to false at time t0 + 3600 s at the exact instant timer tim5(t=3600) reached its threshold, preventing tim5.passed and endStaTwo from ever firing to clear lat2 and leaving the unit permanently stuck in Stage 2.
- **Fix**: Removed tim5 and lat2, gated holSta2.y with norSta1.y via protected And sta2Act for Stage 2 overrides, and used FallingEdge falEdgSta2 on holSta2.y gated by norSta1.y to trigger Stage 1 re-entry via or2.u2 after 1 hour.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 23. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.FreezeProtection`

- **File**: [FreezeProtection.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/FreezeProtection.mo)
- **Summary**: Stage 1 heating coil override and un-gated exit timer in SetPoints.FreezeProtection
- **Issue**: In Stage 1, Switch heaCoi1 replaced higher normal heating demand uHeaCoi with the 6 degC controller heaCoiCon1.y, cooling supply air down toward 6 degC. In addition, Stage 1 exit timer tim1 ran un-gated during Stage 2 and consumed the rising edge of endStaOne before Stage 2 ended.
- **Fix**: Inserted protected CDL.Reals.Max maxHeaCoi1 taking max(heaCoiCon1.y, uHeaCoi) at heaCoi1.u1, and gated tim1.u with greThr.y and lat.y and not2.y and norSta1.y so the exit timer runs only while in Stage 1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 24. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.OutdoorAirFlow.ASHRAE62_1.AHU`

- **File**: [AHU.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/OutdoorAirFlow/ASHRAE62_1/AHU.mo)
- **Summary**: Division by zero when design outdoor airflow is zero in ASHRAE62_1.AHU
- **Issue**: Blocks norVOutMin and norVOut divided directly by VDesTotOutAir_flow without a positive lower bound, and div1 divided by max(1E-3 * VUncDesOutAir_flow, VSumZonPri_flow), causing division by zero when design outdoor airflow parameters were zero.
- **Fix**: Guarded VDesTotOutAir_flow with max(VDesTotOutAir_flow, 1E-4) via protected Constant minOutAir and Max maxDesOutAir, and floored 1E-3 * VUncDesOutAir_flow with 1E-6 via protected Constant minPriFlo and Max maxUncGai.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 25. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.OutdoorAirFlow.Title24.AHU`

- **File**: [AHU.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/OutdoorAirFlow/Title24/AHU.mo)
- **Summary**: Extrapolation below absolute minimum outdoor airflow in Title 24 AHU setpoint
- **Issue**: Block effOutAir sets limitBelow=false on CDL.Reals.Line, causing the effective minimum outdoor airflow setpoint to extrapolate linearly below VEffAbsOutAir_flow and become negative whenever uCO2Loo_max is below 0.5 and VEffDesOutAir_flow exceeds twice VEffAbsOutAir_flow.
- **Fix**: Changed limitBelow from false to true on effOutAir so the outdoor airflow setpoint remains clamped at VEffAbsOutAir_flow when uCO2Loo_max is below 0.5.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 26. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.OutdoorAirFlow.Title24.SumZone`

- **File**: [SumZone.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/OutdoorAirFlow/Title24/SumZone.mo)
- **Summary**: Unfiltered CO2 loop signal from unoccupied zone groups in Title 24 SumZone
- **Issue**: Output yMaxCO2 takes the maximum of uCO2 across all zones without filtering out zones that belong only to non-occupied zone groups, allowing CO2 signals from unoccupied zone groups to reset the AHU outdoor airflow setpoint.
- **Fix**: Masked uCO2 by the zone-level occupied-group indicator derived from zonGroMat and booToRea using CDL blocks before computing mulMax, and updated the block documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 27. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.ReliefDamper`

- **File**: [ReliefDamper.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/ReliefDamper.mo)
- **Summary**: Missing dpBuiSet normalization in MultiZone VAV ReliefDamper controller
- **Issue**: Parameter k is dimensionless and documented as applied to the building pressure control error normalized by dpBuiSet, whereas conErr feeds the unnormalized pressure difference in Pa directly to conP.u_m, creating a unit mismatch and scaling the proportional gain by dpBuiSet.
- **Fix**: Normalized conErr.y by max(abs(dpBuiSet), 0.1) via CDL blocks before connecting to conP.u_m.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 28. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.ReliefFan`

- **File**: [ReliefFan.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/ReliefFan.mo)
- **Summary**: Active staging timers and open relief damper when supply fan is off in ReliefFan
- **Issue**: When u1SupFan is false, the proportional controller output is not zeroed and staging latches lat and lat1 are not cleared, leaving y1RelDam open when dpBui exceeds dpBuiSet and allowing staging timers to run while the supply fan is off.
- **Fix**: Multiplied conP.y by the converted u1SupFan signal before feeding thresholds, gated close and stage-down timers with u1SupFan, and cleared latches lat and lat1 when u1SupFan is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 29. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.ReliefFan`

- **File**: [ReliefFan.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/ReliefFan.mo)
- **Summary**: Missing minimum speed clamp on yRelFan in MultiZone VAV ReliefFan
- **Issue**: Commanded relief fan speed yRelFan multiplies raw conP.y by the fan status indicator without clamping to relFanSpe_min, commanding speeds below relFanSpe_min during the 5-minute stage-down delay while y1RelFan is true.
- **Fix**: Inserted CDL.Reals.Limiter lim with uMin=relFanSpe_min and uMax=1 upstream of pro1.u1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 30. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.ReliefFanGroup`

- **File**: [ReliefFanGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/ReliefFanGroup.mo)
- **Summary**: Improper disabling, alarm exclusion, and loop gating in ReliefFanGroup
- **Issue**: Running relief fans remain commanded on and un-stageable when their associated supply fan turns off while another supply fan stays on, fans in Level 2 alarm that are off are still staged on against closed dampers, and raw conP.y continues driving staging timers and latches when all supply fans are off.
- **Fix**: Excluded disabled and faulted-off fans from staging, gated commanded fan status with per-fan availability, routed swi.y to mulMin.u, zeroed the pressure loop output when enaRelGro is false, gated timers, and cleared latches lat, lat1, and lat2 when the relief group is disabled.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 31. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.ReliefFanGroup`

- **File**: [ReliefFanGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/ReliefFanGroup.mo)
- **Summary**: Lead fan shut off instead of lag fan during stage-down in ReliefFanGroup
- **Issue**: Stage-down logic applies MultiMin to running fan staging orders, shutting off the lead relief fan with the smallest staging order instead of the lag relief fan with the largest staging order.
- **Fix**: Selected the maximum staging order among running enabled fans via MultiMax while mapping non-operating fans to -1 so lag fans stage off in reverse order of stage-up.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 32. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.ReturnFanDirectPressure`

- **File**: [ReturnFanDirectPressure.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/ReturnFanDirectPressure.mo)
- **Summary**: Inverted PID action in MultiZone VAV ReturnFanDirectPressure
- **Issue**: Controller conP connects setpoint 1 to u_s and normalized building static pressure to u_m while leaving reverseActing at its default true, inverting the control action into positive feedback and resetting dpDisSet even when enaDam is false.
- **Fix**: Set reverseActing=false on conP, gated the loop signal to linRetFanStaPre with enaDam so dpDisSet stays at p_rel_RetFan_min when relief damper control is disabled, and guarded div.u2 against zero.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 33. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.SupplyFan`

- **File**: [SupplyFan.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/SupplyFan.mo)
- **Summary**: Supply fan disabled during freeze protection setback mode in MultiZone VAV SupplyFan
- **Issue**: When have_perZonRehBox is true, SupplyFan enables the supply fan for OperationModes.setBack and OperationModes.warmUp but omits OperationModes.freezeProtection, turning off the AHU supply fan during freeze-protection setback mode.
- **Fix**: Added equality check against OperationModes.freezeProtection when have_perZonRehBox is true so the supply fan runs during freeze-protection setback mode.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 34. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.SupplySignals`

- **File**: [SupplySignals.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/SupplySignals.mo)
- **Summary**: Non-zero coil valve commands when supply fan is off for asymmetric deadbands in SupplySignals
- **Issue**: When u1SupFan is false, swi outputs 0 into conSigHea and conSigCoo and conTSup resets to 0, which opens the heating valve if uHea_max is positive or opens the cooling valve if uCoo_min is negative while the supply fan is off.
- **Fix**: Added switches swiHea and swiCoo to force yHeaCoi and yCooCoi to zero when u1SupFan is false, and set y_reset on conTSup to 0.5*(uHea_max + uCoo_min).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 35. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.MultiZone.VAV.SetPoints.SupplyTemperature`

- **File**: [SupplyTemperature.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/MultiZone/VAV/SetPoints/SupplyTemperature.mo)
- **Summary**: Swapped cool-down and setup modes and missing freeze protection setback in SupplyTemperature
- **Issue**: Hardcoded integer comparisons on uOpeMod swap OperationModes.coolDown (2) and OperationModes.setUp (3) and omit OperationModes.freezeProtection (6) from the warm-up and setback heating supply temperature setpoint.
- **Fix**: Replaced hardcoded integer thresholds with explicit Equal comparisons against OperationModes.occupied, setUp, coolDown, warmUp, setBack, and freezeProtection, and updated the documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 36. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/Controller.mo)
- **Summary**: Missing FixedDryBulbWithDifferentialDryBulb condition on TAirRet in SingleZone VAV Controller
- **Issue**: Input TAirRet in SingleZone.VAV.Controller is enabled only when ecoHigLimCon equals DifferentialDryBulb and omits FixedDryBulbWithDifferentialDryBulb, leaving conEco.ecoHigLim.TRet unconnected and causing translation failure.
- **Fix**: Enabled TAirRet and its icon label when ecoHigLimCon equals DifferentialDryBulb or FixedDryBulbWithDifferentialDryBulb.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 37. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/Controller.mo)
- **Summary**: Missing propagation of have_frePro to frePro in SingleZone VAV Controller
- **Issue**: Parameter have_frePro on SingleZone.VAV.Controller is not propagated to subcomponent frePro, leaving freeze protection active when have_frePro is false, and an erroneous class-level Dialog(enable=have_frePro) annotation is attached to the block.
- **Fix**: Passed final have_frePro=have_frePro to subcomponent frePro and removed the class-level Dialog(enable=have_frePro) annotation while preserving all public connectors for backward compatibility.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 38. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/Controller.mo)
- **Summary**: Subsequences driven by pre-freeze-protection fan status in SingleZone VAV Controller
- **Issue**: Downstream subsequences cooCoiVal, conEco, relDam, retFan, and relFanCon receive pre-freeze-protection switch.y instead of frePro.y1SupFan, keeping exhaust and relief dampers open during Stage 3 freeze-protection fan shutdown.
- **Fix**: Connected frePro.y1SupFan to u1SupFan of cooCoiVal, conEco, relDam, retFan, and relFanCon, and gated relFanCon.yDam to zero when frePro.y1SupFan is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 39. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/Controller.mo)
- **Summary**: Suppression of hot-water plant requests during Stage 2 freeze protection in SingleZone VAV Controller
- **Issue**: Switch intSwi selects frePro.yHotWatPlaReq whenever frePro.yFreProSta exceeds 0, overriding plaReq.yHotWatPlaReq with 0 during Stage 2 freeze protection after the Stage 1 latch clears.
- **Fix**: Added CDL.Integers.Max maxHotWatPlaReq to pass the maximum of frePro.yHotWatPlaReq and plaReq.yHotWatPlaReq to intSwi.u1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 40. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/Controller.mo)
- **Summary**: Unpropagated looHys parameter and restrictive economizer fan speed bound in SingleZone VAV Controller
- **Issue**: Public hysteresis parameter looHys in SingleZone.VAV.Controller is unused and not propagated to zonSta, while conEco.uSupFan_actual enforces max=supFanSpe_max (0.9) below setPoiVAV maximum fan speed (1.0).
- **Fix**: Propagated final uHigh=looHys and final uLow=0.2*looHys to zonSta (preserving default 0.05 and 0.01) and relaxed uSupFan_actual bounds to [0, 1] in SingleZone.VAV.Economizers.Controller without altering public parameter defaults.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 41. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.Economizers.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/Economizers/Controller.mo)
- **Summary**: Missing FixedDryBulbWithDifferentialDryBulb condition on TAirRet in SingleZone VAV Economizers Controller
- **Issue**: Input TAirRet in SingleZone.VAV.Economizers.Controller is enabled only when ecoHigLimCon equals DifferentialDryBulb and omits FixedDryBulbWithDifferentialDryBulb, leaving ecoHigLim.TRet unconnected during translation.
- **Fix**: Enabled TAirRet when ecoHigLimCon equals DifferentialDryBulb or FixedDryBulbWithDifferentialDryBulb, and relaxed VOutMinSet_flow min to 0 and uSupFan_actual bounds to [0, 1].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 42. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.Economizers.Subsequences.Enable`

- **File**: [Enable.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/Economizers/Subsequences/Enable.mo)
- **Summary**: Inverted outdoor air high-limit cutoff logic in SingleZone VAV Economizers Enable
- **Issue**: Hysteresis blocks hysOutTem and hysOutEnt output true when outdoor temperature or enthalpy exceeds the high-limit cutoff, and or2.y feeds truFalHol and and1 without negation, enabling the economizer above the cutoff and disabling it below the cutoff.
- **Fix**: Inserted CDL.Logical.Not notOut between or2.y and truFalHol.u so the economizer is enabled when both outdoor temperature and enthalpy are below cutoff, and corrected the swapped hysteresis parameter names in the documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 43. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.Economizers.Subsequences.Limits`

- **File**: [Limits.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/Economizers/Subsequences/Limits.mo)
- **Summary**: Invalid zero-flow bounds, outDamPhy_min violation, and division by zero in SingleZone VAV Economizers Limits
- **Issue**: Input VOutMinSet_flow sets min=VOutMin_flow despite zero-outdoor-air modes, enaDis2 outputs 0 instead of outDamPhy_min when VOutMinSet_flow is near zero, and minVOutSetCurFanSpePos divides by zero when VOutDes_flow equals VOutMin_flow.
- **Fix**: Relaxed VOutMinSet_flow min to 0, connected outDamPhyPosMinSig.y to enaDis2.u3, and guarded minVOutSetCurFanSpePos.x2 with a positive lower step while selecting yDam_VOutMin_curSpe.y when VOutDes_flow minus VOutMin_flow does not exceed floHys.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 44. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.Economizers.Subsequences.Modulation`

- **File**: [Modulation.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/Economizers/Subsequences/Modulation.mo)
- **Summary**: Zero-span division by zero in economizer modulation Line blocks
- **Issue**: Parameter uMax allowed a value of 1 when have_heaCoi was true, which caused division by zero in Line block HeaCoi where x2 equals 1. Equal values of uMin and uMax also caused division by zero in Line blocks outDamPos and retDamPos.
- **Fix**: Introduced protected regularized limit uMaxLim for retDamMaxLimSig and added CDL assertion assMes to warn when uMin is not less than uMax or when uMax is not less than 1 with have_heaCoi enabled.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 45. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.Economizers.Validation.Controller_Mod_DamLim`

- **File**: [Controller_Mod_DamLim.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/Economizers/Validation/Controller_Mod_DamLim.mo)
- **Summary**: Outdoor air validation inputs exceed economizer high-limit cutoffs
- **Issue**: Validation source TOutBelowCutoff was set to 292.15 K, which exceeded the 291.15 K FixedDryBulb high-limit cutoff of economizer1 in Climate Zone 1A. Parameter hOutCutoff also used 65100 J/kg from the 0 degF enthalpy datum instead of 47000 J/kg on the 0 degC datum.
- **Fix**: Updated TOutBelowCutoff to TOutCutoff - 10 (287.15 K) and hOutCutoff to 47000 J/kg so that both economizer instances remain enabled below their cutoffs.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 46. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.SetPoints.CoolingCoil`

- **File**: [CoolingCoil.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/SetPoints/CoolingCoil.mo)
- **Summary**: Cooling coil PI reset trigger wired to fan status instead of cooling enable
- **Issue**: The reset trigger of cooling coil PI controller conCoi was connected to u1SupFan instead of the cooling-enable signal and2.y. During occupied heating or deadband operation with u1SupFan true, TAirSup exceeding TSupCooSet wound up the integrator so yCooCoi jumped open upon entering cooling mode.
- **Fix**: Connected conCoi.trigger to and2.y instead of u1SupFan so that the cooling coil controller resets whenever the cooling loop transitions to enabled.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 47. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.SetPoints.FreezeProtection`

- **File**: [FreezeProtection.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/SetPoints/FreezeProtection.mo)
- **Summary**: Hardwired_to_equipment freeze-stat option disconnects Stage 1, Stage 2, and low-temperature Stage 3 overrides
- **Issue**: When freSta equaled Hardwired_to_equipment and have_frePro was true, output switches supFan, retFan, relFan, outDam, retDam, cooCoi, and heaCoiPos were disabled and bypassed from raw inputs, leaving Stage 1 and Stage 2 switches disconnected and disabling all Stage 1, Stage 2, and low-temperature Stage 3 BAS overrides.
- **Fix**: Enabled actuator override switches whenever have_frePro is true and restricted pass-through blocks or1, or4, or5, and gai7 to not have_frePro while removing redundant pass-through blocks gai1 through gai6.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 48. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.SetPoints.FreezeProtection`

- **File**: [FreezeProtection.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/SetPoints/FreezeProtection.mo)
- **Summary**: Stage 2 freeze-protection latch fails to clear and Stage 1 exit timer runs during Stage 2
- **Issue**: TrueFalseHold block holSta2 drove both lat2.u and 1-hour timer tim5.u, causing holSta2.y to drop to false at the exact instant tim5 reached 3600 s so tim5.passed never fired and lat2 never cleared. Stage 1 exit timer tim1 also ran during Stage 2 recirculation, prematurely firing endStaOne and trapping the unit in Stage 1 after Stage 2 ended.
- **Fix**: Replaced holSta2 with pre-state feedback preSta2 driving tim5.u so tim5.passed clears lat2 after 3600 s, and gated tim1.u on active Stage 1 outside Stage 2 via preSta1, notSta2, andSta1, and andTim1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 49. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.SetPoints.FreezeProtection`

- **File**: [FreezeProtection.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/SetPoints/FreezeProtection.mo)
- **Summary**: Wrong unit attribute on freeze-protection heating coil controller gain k
- **Issue**: Heating coil PID gain parameter k was declared with unit 1 instead of 1/K despite multiplying a temperature control error in K to produce a dimensionless valve command.
- **Fix**: Changed the unit attribute of parameter k from 1 to 1/K.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 50. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.SetPoints.ReliefDamper`

- **File**: [ReliefDamper.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/SetPoints/ReliefDamper.mo)
- **Summary**: Division by zero in relief damper Line block when uOutDam_min equals 1
- **Issue**: Input uOutDam_min has upper bound 1 and was wired directly to relDam.x1 while relDam.x2 equaled 1, causing division by zero in CDL.Reals.Line relDam when uOutDam_min equaled 1.
- **Fix**: Clamped relDam.x1 to at most 1 - 1e-4 via minX1 and added switch swiMax to output relDam_max when enabled and uOutDam_min reaches 1 - 1e-4.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 51. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.SetPoints.ReliefFan`

- **File**: [ReliefFan.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/SetPoints/ReliefFan.mo)
- **Summary**: Operating relief fan speed not clamped to minimum speed relFanSpe_min
- **Issue**: Operating relief fan speed yRelFan multiplied raw controller output conP.y by fan status without enforcing minimum speed relFanSpe_min, allowing speed commands down to 0 while y1RelFan was true.
- **Fix**: Added protected Constant minSpe and Max block maxSpe upstream of pro1.u1 so that yRelFan is at least relFanSpe_min whenever y1RelFan is true.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 52. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.SetPoints.ReliefFan`

- **File**: [ReliefFan.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/SetPoints/ReliefFan.mo)
- **Summary**: Relief fan pressure loop not zeroed and relief damper remains open when supply fan is off
- **Issue**: When supply fan status u1SupFan was false, conP.y was not zeroed, latches lat and lat1 were not cleared, and relief damper command yDam remained open if lat had previously latched.
- **Fix**: Multiplied conP.y by supply fan status via enaCon upstream of all thresholds, cleared latches lat and lat1 when u1SupFan is false, and gated yDam with u1SupFan via enaDamOut.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 53. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.SetPoints.ReliefFanGroup`

- **File**: [ReliefFanGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/SetPoints/ReliefFanGroup.mo)
- **Summary**: Per-fan disable, group loop disable, and Level 2 alarm sequence errors in ReliefFanGroup
- **Issue**: Relief fans remained commanded on when their associated supply fan turned off while another supply fan stayed on, conP.y was not zeroed upstream of thresholds and latches when all supply fans were off, and Level 2 alarm logic closed dampers in Stage 0 while failing to exclude faulted fans from standby stage-up.
- **Fix**: Gated per-fan commands with greThr1 via enaCmdFan, moved group enable product pro upstream of thresholds and lim while clearing latches when disabled, gated Level 2 alarm damper closure with booRep5 above Stage 0 via andAlaDam, and masked faulted fans from standby stage-up via pro1Ala.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 54. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.SetPoints.ReliefFanGroup`

- **File**: [ReliefFanGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/SetPoints/ReliefFanGroup.mo)
- **Summary**: Stage 0 switch swi3 bypasses zero-filtering and stages on disabled relief fans
- **Issue**: Switch swi3 selected unfiltered vector pro1.y instead of zero-filtered vector swi.y in Stage 0, causing mulMin.y to evaluate to 0 whenever any supply fan was off and staging on disabled relief fans instead of the lead enabled fan.
- **Fix**: Connected swi.y instead of pro1.y to swi3.u1 so disabled and already-running fans are mapped to nRelFan + 1 in all stages.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 55. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.SetPoints.ReliefFanGroup`

- **File**: [ReliefFanGroup.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/SetPoints/ReliefFanGroup.mo)
- **Summary**: Stage-down uses MultiMin instead of MultiMax and shuts off lead fan instead of lag fan
- **Issue**: Stage-down logic used MultiMin block mulMin1 on running fan staging orders, shutting off the lead relief fan with the lowest staging order instead of the lag relief fan with the highest staging order.
- **Fix**: Added MultiMax block mulMax1 with empty-set guard noRunFan and swiLagOrd feeding reaRep1.u, and gated stage-down timer dowTim on at least one running fan via anyFanOn and andDowEna.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 56. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.SetPoints.ReturnFan`

- **File**: [ReturnFan.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/SetPoints/ReturnFan.mo)
- **Summary**: Unclamped return fan speed offset violates [0, 1] output bounds
- **Issue**: Return fan speed command addPar.y equaled uSupFan_actual + speDif without clamping, producing negative speeds or speeds above 1 outside the declared [0, 1] bounds of yRetFan.
- **Fix**: Inserted protected Limiter block lim with uMin equal to 0 and uMax equal to 1 between addPar.y and swi.u1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 57. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.SetPoints.Validation.PlantRequests`

- **File**: [PlantRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/SetPoints/Validation/PlantRequests.mo)
- **Summary**: Swapped cooling and heating supply temperature setpoints in PlantRequests validation model
- **Issue**: Ramp supTemSet1 (20 to 35 degC) was connected to plaReq.TSupCoo while supTem2 (13 to 20 degC) was connected to plaReq.TSupHeaEco, setting cooling setpoint above heating setpoint and preventing TSupHeaEco - TAirSup from crossing the 8 K hot-water reset threshold.
- **Fix**: Connected supTemSet1.y to plaReq.TSupHeaEco and configured supTem2 (21 to 36 degC) connected to plaReq.TSupCoo so that TSupCoo exceeds TSupHeaEco and hot-water reset requests are triggered.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 58. `Buildings.Controls.OBC.ASHRAE.G36.AHUs.SingleZone.VAV.Validation.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/AHUs/SingleZone/VAV/Validation/Controller.mo)
- **Summary**: Inverted window switch control zeroes setpoint adjustments when window is closed
- **Issue**: Inverted window signal not2.y (true when window is closed) controlled switches swi1 and swi2, zeroing local setpoint adjustments when the window was closed instead of when the window was open.
- **Fix**: Connected winSta.y instead of not2.y to swi1.u2 and swi2.u2 while keeping not2.y connected to conVAV.u1Win.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 59. `Buildings.Controls.OBC.ASHRAE.G36.FanCoilUnits.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/FanCoilUnits/Controller.mo)
- **Summary**: Wrong unit on uLow, uHigh, and bouLim and affine displayUnit degC on TemperatureDifference inputs
- **Issue**: Temperature-difference hysteresis parameters uLow and uHigh were declared with unit 1 despite being bound to K parameters in ModeAndSetPoints, bouLim lacked unit K, and TemperatureDifference inputs setAdj, cooSetAdj, and heaSetAdj used affine displayUnit degC.
- **Fix**: Set unit K, displayUnit K, and quantity TemperatureDifference on bouLim, uLow, and uHigh, and changed displayUnit from degC to K on setAdj, cooSetAdj, and heaSetAdj.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 60. `Buildings.Controls.OBC.ASHRAE.G36.FanCoilUnits.Subsequences.PlantRequests`

- **File**: [PlantRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/FanCoilUnits/Subsequences/PlantRequests.mo)
- **Summary**: Fan-speed gating suppresses valid FCU reset requests and allows cross-mode false requests
- **Issue**: Multiplying reset requests by fan-speed hysteresis blocks hysFanCoo and hysFanHea suppressed 1-request signals at part-load fan speeds, failed to distinguish cooling mode from heating mode, and latched permanently if heaSpe_max was at most 2*dFanSpe. Temperature-deviation requests also lacked active-valve gating.
- **Fix**: Connected chiWatRes3.y and hotWatRes3.y directly to yChiWatResReq and yHotWatResReq, gated 2- and 3-request temperature-deviation checks on active coil valves via cooAct and heaAct, regularized hysFanCoo and hysFanHea thresholds, and updated connector names in Documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 61. `Buildings.Controls.OBC.ASHRAE.G36.FanCoilUnits.Subsequences.SupplyAirTemperature`

- **File**: [SupplyAirTemperature.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/FanCoilUnits/Subsequences/SupplyAirTemperature.mo)
- **Summary**: Inconsistent unit 1 instead of 1/K on cooling coil controller gain kCooCoi
- **Issue**: Cooling coil controller gain parameter kCooCoi was declared with unit 1 instead of 1/K, causing a Modelica unit inconsistency when bound to FanCoilUnits.Controller.kCooCoi with unit 1/K and multiplying a Kelvin control error in CDL.Reals.PID.
- **Fix**: Changed the unit attribute of parameter kCooCoi from 1 to 1/K.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 62. `Buildings.Controls.OBC.ASHRAE.G36.FanCoilUnits.Subsequences.SupplyAirTemperature`

- **File**: [SupplyAirTemperature.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/FanCoilUnits/Subsequences/SupplyAirTemperature.mo)
- **Summary**: Inconsistent unit 1 instead of 1/K on heating coil controller gain kHeaCoi
- **Issue**: Heating coil controller gain parameter kHeaCoi was declared with unit 1 instead of 1/K, causing a Modelica unit inconsistency when bound to FanCoilUnits.Controller.kHeaCoi with unit 1/K and multiplying a Kelvin control error in CDL.Reals.PID.
- **Fix**: Changed the unit attribute of parameter kHeaCoi from 1 to 1/K.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 63. `Buildings.Controls.OBC.ASHRAE.G36.FanCoilUnits.Subsequences.Validation.PlantRequests`

- **File**: [PlantRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/FanCoilUnits/Subsequences/Validation/PlantRequests.mo)
- **Summary**: Negative heating error in plaReq2 prevents hot-water reset requests in validation model
- **Issue**: Heating-only validation instance plaReq2 ramped TAirSup above TAirSupSet, producing a negative heating temperature error throughout the simulation so 2 and 3 hot-water reset requests were never triggered.
- **Fix**: Updated supTem3 (12 to 20 degC) and supTemSet2 (20 to 45 degC) so TAirSupSet - TAirSup crosses both the 8 K and 17 K hot-water reset thresholds for more than 300 s.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 64. `Buildings.Controls.OBC.ASHRAE.G36.Generic.AirEconomizerHighLimits`

- **File**: [AirEconomizerHighLimits.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Generic/AirEconomizerHighLimits.mo)
- **Summary**: Fixed-enthalpy economizer cutoff hCut uses 0 degF datum (66 kJ/kg) instead of 0 degC datum (47 kJ/kg)
- **Issue**: Fixed-enthalpy economizer cutoff hCut used 66000 J/kg from a naive conversion of 28 Btu/lb referenced to 0 degF dry air, rather than 47000 J/kg (24 degC at 50% RH) referenced to the 0 degC enthalpy datum of Modelica moist-air media and ASHRAE 90.1 SI.
- **Fix**: Updated the fixed enthalpy cutoff in con4.k, booToRea.realTrue, and Documentation tables from 66000 J/kg to 47000 J/kg referenced to 0 degC.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 65. `Buildings.Controls.OBC.ASHRAE.G36.Generic.AirEconomizerHighLimits`

- **File**: [AirEconomizerHighLimits.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Generic/AirEconomizerHighLimits.mo)
- **Summary**: Missing-climate-zone warning check uses And across standards instead of checking active eneStd
- **Issue**: Missing-climate-zone check noCli combined noAshCli and noTit24Cli with Logical.And regardless of eneStd, suppressing the warning when only the active standard lacked a climate zone and falsely warning for climate-independent enthalpy high-limit devices.
- **Fix**: Updated noAshCli and noTit24Cli to test Not_Specified for the active eneStd when climate-dependent control devices are selected, and changed noCli from Logical.And to Logical.Or.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 66. `Buildings.Controls.OBC.ASHRAE.G36.Generic.TimeSuppression`

- **File**: [TimeSuppression.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Generic/TimeSuppression.mo)
- **Summary**: False startup setpoint-change detection for non-aligned StartTime in TimeSuppression
- **Issue**: Startup suppression masked the setpoint difference for a fixed TrueDelay of one samplePeriod from the simulation start time, whereas UnitDelay aligns its sample grid to integer multiples of samplePeriod and outputs zero until its second sample tick. When the simulation start time was not an integer multiple of samplePeriod, TrueDelay expired before the second sample tick and caused a false setpoint-change detection of roughly 295 K.
- **Fix**: Replaced the continuous TrueDelay startup mask with a clocked UnitDelay uniDelIni and GreaterThreshold greThrIni on the same samplePeriod clock so sub1.y is masked until the second sample instant when uniDel.y first holds a sampled setpoint.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 67. `Buildings.Controls.OBC.ASHRAE.G36.Generic.TimeSuppression`

- **File**: [TimeSuppression.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Generic/TimeSuppression.mo)
- **Summary**: Setpoint changes ignored during active suppression period in TimeSuppression
- **Issue**: The block detected setpoint changes via a hysteretic threshold feeding a latch and triggered the temperature samplers and suppression timer only on the rising edge of that latch. Any subsequent setpoint change occurring while a prior suppression period remained active or across consecutive sample intervals failed to trigger the samplers or restart the suppression timer.
- **Fix**: Removed hysteresis on greThr and combined greThr with a sample-aligned SampleTrigger samTri so every sampled setpoint change triggers triSam and triSam1 and pulses tim.u through notEdg and timEna to restart the suppression timer.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 68. `Buildings.Controls.OBC.ASHRAE.G36.Generic.TrimAndRespond`

- **File**: [TrimAndRespond.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Generic/TrimAndRespond.mo)
- **Summary**: Missed setpoint reinitialization and asynchronous post-delay step in TrimAndRespond
- **Issue**: Connecting swi2.y instead of swi.y to uniDel.u prevented uniDel from resetting to iniSet when uDevSta cycled off and on between sample instants. In addition, gating swi, swi1, and netRes directly with continuous-time TrueDelay tim caused an asynchronous mid-period trim step that was overwritten at the next sample instant whenever the device start time plus delTim was not a multiple of samplePeriod.
- **Fix**: Connected swi.y to uniDel.u so uniDel loads iniSet during device off and startup delay periods, and added a protected Latch act synchronized with samTri and cleared when tim.y is false to align post-delay activation with sample instants.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 69. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Controller.mo)
- **Summary**: Gating wseSta.uChiIsoVal with enaDev.yChiWatIsoVal locks WSE bypass valve open after WSE startup
- **Issue**: Measured chiller chilled water isolation valve positions uChiWatIsoVal were multiplied by a non-clearing latch driven by enaDev.yChiWatIsoVal before feeding wseSta.uChiIsoVal. Whenever the plant initiated in economizer-only mode or above stage 1, enaDev.yChiWatIsoVal remained false and forced wseSta.uChiIsoVal to zero, keeping the economizer-only bypass valve y1WseChiWatBypVal open after chillers staged on.
- **Fix**: Removed the gating blocks lat, booToRea1, reaScaRep, chiIso, con, and gai3, and connected uChiWatIsoVal directly to wseSta.uChiIsoVal. Also updated default parameter yMinFloBypCon to 0 to match MinimumFlowBypass.Controller.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 70. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Controller.mo)
- **Summary**: Half-integer staVec step size shifts pump and tower stage indices when have_WSE is false
- **Issue**: Parameter staVec used 0.5 increments unconditionally even when have_WSE was false and nPlaSta equaled nSta + 1. In plants without a waterside economizer, integer chiller stages matched twice as many entries in staVec and shifted condenser water pump and cooling tower lookup indices by two stages per chiller stage.
- **Fix**: Updated staVec to use a step size of 0.5 when have_WSE is true and 1 when have_WSE is false so plant stage entries match integer chiller stages without a waterside economizer.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 71. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Controller.mo)
- **Summary**: Inverted chiller demand-limit release signal yReaChiDemLim during and after stage-up
- **Issue**: Switch relDem connected upProCon.yStaPro directly to relDem.u1 without negation while chiStaUp remained latched true after stage-up completed. This released the chiller demand limit during active stage-up demand limiting and permanently held yReaChiDemLim false during normal operation after stage-up finished.
- **Fix**: Inserted a protected Not block notUpPro between upProCon.yStaPro and relDem.u1 so yReaChiDemLim is false while stage-up demand limiting is active and true once stage-up completes.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 72. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Controller.mo)
- **Summary**: Stage-up and stage-down blocks wire flow requests to pre(yChi) instead of uChiWatReq and uConWatReq
- **Issue**: The stage-up and stage-down controllers upProCon and dowProCon connected their uChiWatReq and uConWatReq inputs to chiEna.y instead of the plant controller inputs uChiWatReq and uConWatReq. As a result, isolation valves closed immediately when a chiller was commanded off during staging even while the chiller still requested evaporator or condenser water flow.
- **Fix**: Connected uChiWatReq and uConWatReq directly to upProCon.uChiWatReq, dowProCon.uChiWatReq, upProCon.uConWatReq, and dowProCon.uConWatReq.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 73. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Economizers.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Economizers/Controller.mo)
- **Summary**: Initial economizer-only latch lat stays true when plant disables at stage zero or disWse triggers
- **Issue**: The initial economizer-only latch lat cleared only when uIni differed from uChiSta and was not gated by uPla. Disabling the plant from stage 0 left lat.y and economizer output y permanently true while the plant was off, and disWse could not disable the economizer in stage 0.
- **Fix**: Triggered lat.u only when the plant becomes enabled with uIni equal to zero, cleared lat.clr on stage change, disWse, or plant disable, and gated output y with uPla.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 74. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Economizers.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Economizers/Controller.mo)
- **Summary**: Missing state latch in waterside economizer enable and disable sequence
- **Issue**: Feeding enaTWet.y and not disWse.y into TrueFalseHold without a state latch caused the waterside economizer to shut off prematurely whenever the entry prediction enaTWet dropped below its threshold despite favorable measured leaving temperatures. Furthermore, disabling via disWse reset sufEna and allowed TrueFalseHold to re-enable the economizer after holdPeriod while leaving temperatures still violated the disable criterion.
- **Fix**: Replaced TrueFalseHold with a state latch wseLat and minimum off-time TrueDelay sufDis so enaTWet governs enabling only at initialization or after holdPeriod in the disabled state, while disWse or plant shutdown clears and latches the disabled state.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 75. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Economizers.Subsequences.Tuning`

- **File**: [Tuning.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Economizers/Subsequences/Tuning.mo)
- **Summary**: Counter overflow reset wipes out learned waterside economizer tuning parameter y
- **Issue**: When either disable counter reached larInt = 65535, preRes reset both counters to zero and reset IntegratorWithReset intWitRes to constant zero resVal. This wiped out the learned economizer tuning parameter y back to zero instead of retaining its current value.
- **Fix**: Replaced Constant resVal with a TriggeredSampler initialized at initTunPar that samples lim.y on intGreEquThr1.y one event iteration before preRes resets the counters and integrator.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 76. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Generic.PlantEnable.DisableChillers`

- **File**: [DisableChillers.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Generic/PlantEnable/DisableChillers.mo)
- **Summary**: Premature pump and tower shutoff during spin-down and blocked towers during stage-up in DisableChillers
- **Issue**: DisableChillers disabled primary chilled water pumps, condenser water pumps, and cooling towers immediately when uChi became false without waiting for the 3-minute or flow-request spin-down period during which isolation valves remained open. It also held yTowCel false during stage-up from stage 0 when uWSE was false, and failed to gate isolation valve closing per chiller with noChi.
- **Fix**: Added protected per-chiller valve-closing blocks gated by noChi and not chaPro, delayed chilled water and condenser water pump shutdown until all respective chiller isolation valves close and uWSE is false, and set yTowCel to not disPla.y so cooling towers remain enabled during staging from stage 0 and condenser spin-down.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 77. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Generic.PlantEnable.EnableDevices`

- **File**: [EnableDevices.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Generic/PlantEnable/EnableDevices.mo)
- **Summary**: Unclearable plant-enable latch at stage zero and restrictive uIni == 1 chiller-mode check in EnableDevices
- **Issue**: Latch enaPro did not clear when uPla became false if uChiSta still equaled uIni, leaving plant-enable outputs stuck true after shutdown from economizer-only mode. In addition, chiller mode was tested with uIni == 1 instead of uIni > 0, failing to open isolation valves or enable the lead chiller when the lowest available chiller stage exceeded 1.
- **Fix**: Added protected blocks to clear enaPro when uPla is false or uChiSta differs from uIni, and checked uIni > 0 via GreaterThreshold for chiller-mode operation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 78. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Generic.TimerWithReset`

- **File**: [TimerWithReset.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Generic/TimerWithReset.mo)
- **Summary**: Xor reset logic in TimerWithReset enables internal timer and pulses passed when u is false
- **Issue**: TimerWithReset computed the internal timer enable signal as Xor(u, edge(reset)). When u was false, a rising edge on reset evaluated false xor true = true, pulsing tim.u true for one event iteration and pulsing passed true when t = 0.
- **Fix**: Replaced Xor with Not notRes and And and1 so tim.u equals u and not edge(reset).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 79. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.HeadPressure.Subsequences.MappingWithWSE`

- **File**: [MappingWithWSE.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/HeadPressure/Subsequences/MappingWithWSE.mo)
- **Summary**: Documentation and switch descriptions in MappingWithWSE contradict outer uWSE override
- **Issue**: Item 3 of the HTML documentation and the component descriptions of swi, swi1, swi4, and swi5 stated that yMaxTowSpeSet and yConWatPumSpeSet become 0 whenever uHeaPreEna is false, contradicting the outer uWSE override in the equations that holds them at 1 and desConWatPumSpe during waterside economizer operation.
- **Fix**: Updated item 3 of the HTML documentation and swapped the component description strings of swi and swi1 with swi4 and swi5 to match the outer uWSE override when uHeaPreEna is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 80. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.MinimumFlowBypass.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/MinimumFlowBypass/Controller.mo)
- **Summary**: Non-zero default minimum valve position yMin = 0.1 prevents bypass valve closure
- **Issue**: Default parameter yMin = 0.1 clamped the minimum flow bypass valve controller output at or above 10% open, preventing the bypass valve from closing completely when plant chilled water flow exceeded the minimum flow setpoint.
- **Fix**: Changed the default value of parameter yMin from 0.1 to 0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 81. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.MinimumFlowBypass.FlowSetpoint`

- **File**: [FlowSetpoint.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/MinimumFlowBypass/FlowSetpoint.mo)
- **Summary**: Missing post-switch setpoint ramps and yChaSet assertion during on-off chiller staging in FlowSetpoint
- **Issue**: During on-off chiller staging (uOnOff = true), byPasSet2 and byPasSet4 stepped yChiWatMinFloSet instantaneously to the post-switch setpoint instead of ramping linearly over byPasSetTim, yChaSet remained false during the on-off stage-up post-switch transition, and dead blocks byPasSet3, inStaCha, triSam1, and endSta had unconnected outputs.
- **Fix**: Added Timer tim3, TriggeredSampler preSubSet, and Line blocks onOffUpSet and onOffDowSet to ramp yChiWatMinFloSet linearly over byPasSetTim during on-off stage-up and stage-down transitions, computed yChaSet directly from the four active ramp timers, and removed the unused dead blocks.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 82. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.MinimumFlowBypass.FlowSetpoint`

- **File**: [FlowSetpoint.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/MinimumFlowBypass/FlowSetpoint.mo)
- **Summary**: Series-chiller minimum flow setpoint wires maxFlo.y instead of minFlo.y in FlowSetpoint
- **Issue**: For series-chiller plants (have_parChi = false), all four series-chiller branches (swi1.u1, swi5.u1, nexChiMinFlo.u, and swi6.u1) were connected to maximum design chiller flow maxFlo.y instead of minimum chiller flow minFlo.y.
- **Fix**: Connected minFlo.y instead of maxFlo.y to swi1.u1, swi5.u1, nexChiMinFlo.u, and swi6.u1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 83. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.MinimumFlowBypass.Validation.FlowSetpoint`

- **File**: [FlowSetpoint.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/MinimumFlowBypass/Validation/FlowSetpoint.mo)
- **Summary**: Constant chiller status during on-off switch and identical chiller flow limits in Validation.FlowSetpoint
- **Issue**: In Validation.FlowSetpoint, onOffStaUp.uChi remained connected to constant {true, true, false} after uSubCha became true instead of switching to {true, false, true}, and all three chillers used identical minFloSet values that masked chiller-indexing errors.
- **Fix**: Assigned distinct minFloSet = {0.004, 0.005, 0.006} across chillers, switched onOffStaUp.uChi from {true, true, false} to {true, false, true} when uSubCha becomes true, and updated the validation timing and documentation so both on-off ramps complete within the simulation horizon.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 84. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.ChilledWater.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Pumps/ChilledWater/Controller.mo)
- **Summary**: Positive-feedback pump lockup and unguarded lag-pump staging latches in Pumps.ChilledWater.Controller
- **Issue**: OR-ing any proven-on pump status mulOr.y into or2 created a positive-feedback loop on yLea and yChiWatPum that prevented chilled water pumps from ever shutting off once started, while booRep.y instead of proven status uChiWatPum drove the pump speed controllers. In addition, latches enaNexLag and disLasLag lacked pump-count bounds and reliable clear conditions, permanently locking out lag pump stage-down once all pumps ran.
- **Fix**: Removed mulOr and or2 so enaDedLeaPum.yLea and enaHeaLeaPum.yLea drive yLea and booRep.u directly, connected uChiWatPum to pumSpeLocDp.uChiWatPum and pumSpeRemDp.uChiWatPum, and added pump-count bounds and clear conditions on enaNexLag and disLasLag.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 85. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.ChilledWater.Subsequences.EnableLag_primary_dP`

- **File**: [EnableLag_primary_dP.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Pumps/ChilledWater/Subsequences/EnableLag_primary_dP.mo)
- **Summary**: Ignored parameter staCon and missing pump-count bounds in EnableLag_primary_dP
- **Issue**: Public staging offset parameter staCon = -0.03 was ignored in favor of a hardcoded protected constant con2(k = 0.03), and stage-up and stage-down gates enaPum1 and disPum1 lacked upper and lower operating-pump count bounds (numOpePum < nPum and numOpePum > 1).
- **Fix**: Set con2(final k = -staCon), gated enaPum1 with 0 < numOpePum < nPum, and gated disPum1 with numOpePum > 1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 86. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.ChilledWater.Subsequences.EnableLead_dedicated`

- **File**: [EnableLead_dedicated.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Pumps/ChilledWater/Subsequences/EnableLead_dedicated.mo)
- **Summary**: Lead-pump latch fails to re-enable on chiller cycling or disable on plant shutdown in EnableLead_dedicated
- **Issue**: Latch leaPumSta set only on a rising edge of uPla and cleared only on a rising edge of and2.y. Consequently, the lead pump failed to re-enable when uLeaChiEna cycled back on while uPla remained true, and failed to disable when uPla fell to false if the lead chiller had not run.
- **Fix**: Updated the set condition of leaPumSta to trigger when uPla becomes true or when both uPla and uLeaChiEna are true, and updated the clear condition to assert whenever disLeaPum pulses or uPla is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 87. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.ChilledWater.Subsequences.LocalDp_setpoint`

- **File**: [LocalDp_setpoint.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Pumps/ChilledWater/Subsequences/LocalDp_setpoint.mo)
- **Summary**: Unprotected division by zero in remote differential pressure normalization
- **Issue**: Block div[nSen] divides dpChiWat_remote by dpChiWatSet_remote without a positive lower bound on the divisor. When dpChiWatSet_remote reaches zero, div triggers a division-by-zero singularity even when conPID is disabled.
- **Fix**: Bounded the divisor input of div[nSen] away from zero using CDL.Reals.Max with a 1e-3 Pa constant floor minDpSet[nSen].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 88. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.ChilledWater.Subsequences.Speed_primary_localDp`

- **File**: [Speed_primary_localDp.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Pumps/ChilledWater/Subsequences/Speed_primary_localDp.mo)
- **Summary**: Pump speed output min-bound violation when pumps are off and unguarded division by dpChiWatSet_local
- **Issue**: Output yChiWatPumSpe sets final min=minPumSpe, whereas swi outputs zero when all pumps are disabled, violating the declared lower bound. In addition, div divides dpChiWat_local by dpChiWatSet_local without guarding against a zero setpoint.
- **Fix**: Changed the min attribute on yChiWatPumSpe to zero and bounded div.u2 away from zero using CDL.Reals.Max with a 1e-3 Pa constant floor minDpSet.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 89. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.ChilledWater.Subsequences.Speed_primary_remoteDp`

- **File**: [Speed_primary_remoteDp.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Pumps/ChilledWater/Subsequences/Speed_primary_remoteDp.mo)
- **Summary**: Pump speed output min-bound violation when pumps are off and unguarded division by dpChiWatSet_remote
- **Issue**: Output yChiWatPumSpe sets final min=minPumSpe, whereas swi outputs zero when all pumps are disabled, violating the declared lower bound. In addition, div[nSen] divides dpChiWat_remote by dpChiWatSet_remote without guarding against a zero setpoint.
- **Fix**: Changed the min attribute on yChiWatPumSpe to zero and bounded div[nSen].u2 away from zero using CDL.Reals.Max with a 1e-3 Pa constant floor minDpSet[nSen].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 90. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.CondenserWater.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Pumps/CondenserWater/Controller.mo)
- **Summary**: Zero condenser water pump count and zero design speed while lead pump is enabled at chiller stage zero
- **Issue**: When yLeaPum is true while uChiSta is zero and uWSE is false, such as during plant enable or post-shutdown condenser cooldown, pumSpe evaluates stage zero and outputs yConWatPumNum equal to zero and yDesConWatPumSpe equal to zero. Downstream controllers then disable all condenser water pumps while the lead pump is commanded on.
- **Fix**: Selected at least the first active chiller stage for pumSpe.uChiSta when the lead pump is enabled without waterside economizer operation, and enforced a minimum of one operating pump before intSwi.u1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 91. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.CondenserWater.Subsequences.Speed`

- **File**: [Speed.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Pumps/CondenserWater/Subsequences/Speed.mo)
- **Summary**: Waterside economizer stage ignored in condenser water pump count when fixSpe is true
- **Issue**: Block Speed conditions the chiller-only pump count lookup on fixSpe instead of fixSpe and not have_WSE. When fixSpe and have_WSE are both true, uWSE and desConWatPumNum are ignored, commanding zero condenser water pumps during waterside economizer free cooling at chiller stage zero.
- **Fix**: Introduced boolean parameter use_chiNum equal to fixSpe and not have_WSE to select the chiller-count lookup only when fixSpe is true and have_WSE is false, and used the plant-stage lookup otherwise.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 92. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Down`

- **File**: [Down.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/Processes/Down.mo)
- **Summary**: Missing propagation of chiIsoValTyp and premature isolation valve closure in stage-down process
- **Issue**: Block Down omits propagating parameter chiIsoValTyp to subcomponents dowSta and disChiIsoVal and omits connecting u1ChiWatIsoValOpe and u1ChiWatIsoValClo to dowSta, causing assertion failures and unconnected inputs for two-position isolation valves with end switches. In addition, disChiIsoVal.uChi drops to false as soon as the chiller shuts off even while uChiWatReq remains true.
- **Fix**: Propagated chiIsoValTyp to dowSta and disChiIsoVal, connected u1ChiWatIsoValOpe and u1ChiWatIsoValClo to dowSta, and combined logSwi1.y with uChiWatReq via logical OR block chiIsoReq before disChiIsoVal.uChi.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 93. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.CHWIsoVal`

- **File**: [CHWIsoVal.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/Processes/Subsequences/CHWIsoVal.mo)
- **Summary**: Zero-duration division by zero, mismatched end-switch conditionals, and premature valve closure in CHWIsoVal
- **Issue**: Parameter chaChiWatIsoTim defaults to zero while CDL.Reals.Line block lin uses support points zero and chaChiWatIsoTim, causing division by zero when chaChiWatIsoTim is zero. In addition, internal end-switch components omit the valTyp == Actuator.TwoPosition condition, and chiller status transitions prior to uUpsDevSta slam the disabling chiller isolation valve closed before uChiWatReq clears and can reverse the ramp direction.
- **Fix**: Bounded con1 away from zero and bypassed lin to endPos when chaChiWatIsoTim is non-positive, guarded all end-switch blocks with use_endSwi, and latched each valve pre-trigger status in preValOpe so the target valve holds its state until uUpsDevSta triggers.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 94. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.DisableChiller`

- **File**: [DisableChiller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/Processes/Subsequences/DisableChiller.mo)
- **Summary**: Proven-on timer ignores uChi[nexEnaChi] status during stage-down chiller swap
- **Issue**: During a stage-down chiller swap, proven-on timer tim is driven by and2.y without checking uChi[nexEnaChi]. Any chiller startup delay shortens proven-on operation below proOnTim, and if uChi[nexEnaChi] is still false when tim expires, both nexDisChi and nexEnaChi are commanded off.
- **Fix**: Extracted uChi[nexEnaChi] with index clamped to 1..nChi, gated tim.u with and2.y and enaChiSta.y, and combined uChi with and1.y on logSwi1.u3 so nexEnaChi remains commanded on after tim expires.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 95. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.DownStart`

- **File**: [DownStart.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/Processes/Subsequences/DownStart.mo)
- **Summary**: Premature latching of lat2 before stage-down bypasses chiller demand reduction wait
- **Issue**: Block DownStart wires chiDemRed.yChiDemRed directly to lat2.u with clr as the only clear signal. Because chiDemRed.yChiDemRed is true whenever uDemLim is false prior to stage-down, lat2 latches true at initialization and bypasses the demand-reduction wait when stage-down begins.
- **Fix**: Gated chiDemRed.yChiDemRed with uStaDow via logical AND block andDemRed before lat2.u and cleared lat2 whenever clr is true or uStaDow is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 96. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.EnableChiller`

- **File**: [EnableChiller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/Processes/Subsequences/EnableChiller.mo)
- **Summary**: Proven-on timer ignores uChi[nexEnaChi] status during stage-up chiller swap
- **Issue**: During a stage-up chiller swap, proven-on timer tim is driven by and2.y without checking uChi[nexEnaChi]. Any chiller startup delay shortens proven-on operation below proOnTim, and if uChi[nexEnaChi] is still false when tim expires, both nexDisChi and nexEnaChi are commanded off.
- **Fix**: Extracted uChi[nexEnaChi] with index clamped to 1..nChi, gated tim.u with and2.y and enaChiSta.y, and combined uChi with and1.y on logSwi1.u3 so nexEnaChi remains commanded on after tim expires.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 97. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.NextChiller`

- **File**: [NextChiller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/Processes/Subsequences/NextChiller.mo)
- **Summary**: Unguarded stage change at initialization falsely latches yUp and outputs zero chiller index
- **Issue**: Block NextChiller connects cha.up and cha.down directly to latches upPro and dowPro without the initial startup delay truDel applied to edg and falEdg. When uStaSet is positive at initial time, cha.up falsely latches yUp true and outputs out-of-range chiller index zero, and opposing transitions do not clear the opposite latch.
- **Fix**: Gated cha.up and cha.down with truDel[1].y before latching upPro and dowPro, and cross-cleared upPro and dowPro when the opposing stage transition fires.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 98. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.ResetMinBypass`

- **File**: [ResetMinBypass.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/Processes/Subsequences/ResetMinBypass.mo)
- **Summary**: Zero-setpoint division regularization deadlocks ResetMinBypass when flow and setpoint are zero
- **Issue**: Block ResetMinBypass computes relFlo as VChiWat_flow divided by max(VMinChiWat_setpoint, 100*eps) and compares relFlo against relFloThr. When VMinChiWat_setpoint and VChiWat_flow are both zero, relFlo evaluates to zero and permanently deadlocks yMinBypRes at false.
- **Fix**: Added LessThreshold block zerSet and logical OR block floAch so flow achievement evaluates true when VMinChiWat_setpoint is zero while preserving relative-flow hysteresis for positive setpoints.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 99. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.UpEnd`

- **File**: [UpEnd.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/Processes/Subsequences/UpEnd.mo)
- **Summary**: Missing chiIsoValTyp propagation, TrueFalseHold command loss, and startup valve closure in UpEnd
- **Issue**: Block UpEnd omits propagating parameter chiIsoValTyp to disChiIsoVal, places TrueFalseHold block chiStaHol with a 900 s initial and false hold duration on enaChi.yChi that drops chiller start commands when endStaTri clears uStaUp, and drives isolation valve outputs from uChi alone instead of keeping newly commanded chillers open during startup.
- **Fix**: Propagated chiIsoValTyp to disChiIsoVal, removed chiStaHol while retaining parameter delStaCha on UpEnd, and drove chiWatIso.u1, disChiIsoVal.uChi, and booToRea1.u from the logical OR of uChi and enaChi.yChi.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 100. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Subsequences.Validation.ReduceDemand` (**Doubt**)

- **File**: [ReduceDemand.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/Processes/Subsequences/Validation/ReduceDemand.mo)
- **Summary**: Incorrect stage-up demand formula, staging direction, and heat flow rate units in Validation.ReduceDemand documentation
- **Issue**: The documentation of Validation.ReduceDemand misstates the stage-up demand formula as taking max(chiDemRedFac, yOpeParLoaRatMin), describes stage-down instance chiDemRed1 as staging up, and reports HeatFlowRate values in Amperes instead of Watts.
- **Fix**: Corrected the stage-up demand formula, the stage-down chiller swap description for chiDemRed1, and the SI units from A to W in Documentation.
- **Verification**: **Doubt**. Retained yOpeParLoaRatMin1(final k=0.7) in the validation model so simulated trajectories remain consistent with the existing reference result file outside this slice.

## 101. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Up` (**Doubt**)

- **File**: [Up.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/Processes/Up.mo)
- **Summary**: Missing parameter propagation of nConWatPum and chiIsoValTyp in stage-up sequence
- **Issue**: Block Up declares parameters nConWatPum and chiIsoValTyp, but omits final nConWatPum=nConWatPum on conWatPumCon, final valTyp=chiIsoValTyp on enaChiIsoVal, and final chiIsoValTyp=chiIsoValTyp on endUp. When chiIsoValTyp is TwoPosition with end switches, enaChiIsoVal remains configured as Modulating, which disables its end-switch inputs and leaves internal blocks unconnected.
- **Fix**: Propagated final nConWatPum=nConWatPum to conWatPumCon, final valTyp=chiIsoValTyp to enaChiIsoVal, and final chiIsoValTyp=chiIsoValTyp to endUp.
- **Verification**: **Doubt**. Subcomponent UpEnd in another slice also instantiates disChiIsoVal without propagating valTyp=chiIsoValTyp and requires a matching update for end-to-end two-position valve operation.

## 102. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Up`

- **File**: [Up.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/Processes/Up.mo)
- **Summary**: Unlatched minimum-flow switch, air-cooled edge loss, and dedicated condenser water pump deadlock in stage-up sequence
- **Issue**: Switch control swi1.u2 connects directly to unlatched enaChiIsoVal.yChaChiWatIsoVal instead of lat5.y, causing premature switching of yChiWatMinFloSet during pony-chiller swaps with valve end switches. In air-cooled mode, or1 passes uEnaPla to enaChiIsoVal.uUpsDevSta before lat.y rises, suppressing the rising edge needed to start valve opening. In water-cooled mode with dedicated condenser water pumps, conWatPumCon.uLeaChiEna receives only proven-on chiller status mulOr.y, keeping dedicated pumps off during stage-up step 4 when staging up from zero operating chillers.
- **Fix**: Connected lat5.y to swi1.u2, replaced or1 with logical And block and2 gating or4.y with lat.y for air-cooled valve opening, and drove conWatPumCon.uLeaChiEna from lat2.y or any commanded or proven-on chiller status.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 103. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.Processes.Validation.DownWithOnOff`

- **File**: [DownWithOnOff.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/Processes/Validation/DownWithOnOff.mo)
- **Summary**: Simultaneous load step and unconnected yChiDem in DownWithOnOff validation model
- **Issue**: At 120 s, staDow1.y triggers stage-down and simultaneously switches dowProCon.uChiLoa from 2000 W to 1000 W while leaving dowProCon.yChiDem unconnected. ReduceDemand samples the already-reduced 1000 W load instead of 2000 W, outputs yChiDem = 780 W instead of 1560 W, and stalls for the 300 s fail-safe timeout.
- **Fix**: Connected dowProCon.yChiDem through zerOrdHol7 and chiLoa2 to chiTwoLoa.u1 so uChiLoa is sampled at 2000 W at stage-down initiation and then drops to 1560 W, and updated the documented sequence times and stage 1 minimum flow.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 104. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences.Capacities`

- **File**: [Capacities.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/Capacities.mo)
- **Summary**: Nonzero current stage design capacity yDes at stage 0 in Capacities
- **Issue**: Output yDes connects directly to cap.y instead of mul.y, bypassing the range-check multiplier booToRea[1].y. When the chiller stage u is 0, yDes outputs Stage 1 design capacity uDesCap[1] instead of 0 W.
- **Fix**: Connected mul.y instead of cap.y to yDes so yDes outputs 0 W when u is 0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 105. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences.CapacityRequirement`

- **File**: [CapacityRequirement.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/CapacityRequirement.mo)
- **Summary**: Wrong physical quantity attribute on water specific heat capacity constant cpWat
- **Issue**: Protected constant cpWat for the specific heat capacity of water declares quantity="SpecificEntropy" instead of quantity="SpecificHeatCapacity".
- **Fix**: Changed final quantity on cpWat from "SpecificEntropy" to "SpecificHeatCapacity".
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 106. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences.Change`

- **File**: [Change.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/Change.mo)
- **Summary**: Suppressed stage-change trigger edges after delStaCha in Change subsequence
- **Issue**: TrueFalseHold block staChaHol2 holds triSam.trigger true for delStaCha after each stage change. When staChaHol3 expires at t0 + delStaCha under a sustained uUp or uDow command, or1.y becomes true at the exact instant staChaHol2.timeTrigger fires, keeping staChaHol2.y continuously true with no rising edge on triSam.trigger and doubling consecutive stage-change intervals to 2*delStaCha.
- **Fix**: Removed redundant TrueFalseHold block staChaHol2 and connected or1.y directly to triSam.trigger.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 107. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences.Configurator`

- **File**: [Configurator.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/Configurator.mo)
- **Summary**: Incorrect upper bound max=fill(nSta, nSta) on stage type output yTyp in Configurator
- **Issue**: Output yTyp[nSta] encodes chiller stage types in {1, 2, 3} but sets final max=fill(nSta, nSta), conflating the number of stage types with the number of chiller stages nSta. When nSta is 1 or 2 and centrifugal chillers of type 2 or 3 are present, yTyp violates its declared upper bound.
- **Fix**: Changed final max on yTyp from fill(nSta, nSta) to fill(3, nSta).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 108. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences.Down`

- **File**: [Down.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/Down.mo)
- **Summary**: Missing enable delay and failsafe inhibit on waterside economizer stage-down branch in Down
- **Issue**: In Down, the waterside economizer stage-down condition and2.y connects directly to logSwi.u3 without the parLoaRatDelay enable delay timer and without gating by not1.y (not faiSafCon.y). This causes immediate chiller shutoff on transient TWsePre dips and allows Down.y to override Up.y during an active failsafe condition.
- **Fix**: Added TrueDelay block truDel with delayTime=parLoaRatDelay and delayOnInit=true on and2.y and gated the delayed signal with not1.y via And block and3 before logSwi.u3.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 109. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences.Down`

- **File**: [Down.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/Down.mo)
- **Summary**: Wrong temperature offset TDif and missing TDifHys propagation to faiSafCon in Down
- **Issue**: Parameter faiSafTDif in Down is unused because subcomponent faiSafCon is parameterized with the waterside economizer offset TDif instead of faiSafTDif, and parameter TDifHys is not propagated to faiSafCon.
- **Fix**: Set final TDif=faiSafTDif and final TDifHys=TDifHys on faiSafCon and enabled TDifHys in the parameter dialog regardless of have_WSE.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 110. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences.FailsafeCondition`

- **File**: [FailsafeCondition.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/FailsafeCondition.mo)
- **Summary**: Bypassed failsafe enable delay at initialization due to delayOnInit=false in FailsafeCondition
- **Issue**: All three TrueDelay blocks (truDel, truDel1, and truDel2) in FailsafeCondition set delayOnInit=false. When chilled water temperature or differential pressure exceeds the failsafe threshold at initialization, FailsafeCondition.y asserts true immediately at initial time without waiting faiSafTruDelay.
- **Fix**: Set final delayOnInit=true on truDel and truDel2 and final delayOnInit=fill(true, nRemSen) on truDel1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 111. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences.Initial`

- **File**: [Initial.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/Initial.mo)
- **Summary**: Zero initial stage when uPla starts true and cross-startup hysteresis memory in Initial
- **Issue**: TriggeredSampler blocks triSam and triSam1 only sample on rising edges of uPla after initialization, causing Initial to output yIni = 0 when uPla is already true at initial time. In addition, Hysteresis block hys1 on the single-shot sampled temperature difference retains state across plant startups, erroneously selecting stage 0 on milder startups when TChiWatSupSet - wseTOut.y is between 0 and wseDt.
- **Fix**: Added protected startup-sampling logic so uUp and the WSE temperature difference are output and sampled both when uPla is true at initialization and on subsequent rising edges of uPla, and evaluated the WSE startup condition with memoryless GreaterThreshold greThrWse(t=wseDt).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 112. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences.PartLoadRatios`

- **File**: [PartLoadRatios.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/PartLoadRatios.mo)
- **Summary**: Hardcoded u == 1 check on stage-down-to-zero SPLR override in PartLoadRatios
- **Issue**: Block intEqu4 checks u == 1 instead of checking u > 0 and uDown == 0 to set yStaDow = 1 when staging down to stage 0. When stage 1 is unavailable and the plant operates at a higher lowest-available chiller stage with uDown = 0, yStaDow is set to a chiller-type multiplier below 1 instead of 1.
- **Fix**: Replaced the u == 1 condition driving swi4.u2 with (u > 0) and (uDown == 0).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 113. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences.PartLoadRatios`

- **File**: [PartLoadRatios.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/PartLoadRatios.mo)
- **Summary**: Incorrect mathematical definitions of minimal OPLRs in PartLoadRatios documentation
- **Issue**: The HTML documentation of PartLoadRatios defines minimum operating part load ratios yOpeMin and yOpeUpMin as ratios of current capacity requirement uCapReq to minimal stage capacity instead of the implemented ratios uCapMin / uCapDes and uUpCapMin / uUpCapDes.
- **Fix**: Updated Documentation(info=...) to state yOpe, yOpeUp, and yOpeDow as ratios of uCapReq to stage design capacity and yOpeMin and yOpeUpMin as ratios of minimal stage capacity to design stage capacity.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 114. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences.PartLoadRatios`

- **File**: [PartLoadRatios.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/PartLoadRatios.mo)
- **Summary**: Unchecked variable-speed stage type 2, unguarded lift-range division, and nonzero stage-0 yOpe in PartLoadRatios
- **Issue**: When anyVsdCen is true, movMea.y (>= 0.1) connects directly to swi1.u3 and swi3.u3 without checking whether the relevant stage type equals 2, making the out-of-scope sentinel -1, anyOutOfScoMult, and warning assertions cheStaTyp and cheStaTyp1 unreachable. Division block div also lacks a zero-denominator guard when uLifMax equals uLifMin, and opePlrSta outputs uCapReq/small when uCapDes is zero at stage 0.
- **Fix**: Checked intSwi1[1].y == 2 for swi1.u3 and intSwi1[3].y == 2 for swi3.u3 (outputting -1 otherwise), guarded div.u2 with max(small, sub2.y), and set yOpe to 0 when uCapDes <= small.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 115. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences.Up`

- **File**: [Up.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/Up.mo)
- **Summary**: Ineffective plant-enable gating and spurious stage-0 unavailability trigger in Up subsequence
- **Issue**: In Up, lat.clr is wired to logSwi.y while logSwi1 computes (not lat.y) and logSwi.y, which reduces identically to y = logSwi.y for all inputs and renders uPla ineffective. In addition, not1.y = not uAvaCur triggers stage-up even when u = 0 (plant disabled or starting up before the initial chiller proves on).
- **Fix**: Gated output y with uPla via And block andPla and gated not uAvaCur with u > 0 via intGreThrCur and andAva.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 116. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences.Validation.Change`

- **File**: [Change.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/Validation/Change.mo)
- **Summary**: Missing nSta=10 parameter modifier on cha2 in Change validation model
- **Issue**: Instance cha2 omits final nSta=10 and defaults to nSta=3, whereas uIni2=3 causes cha2.ySta to reach 4 and cha2.uAvaUp to reach 5, violating cha2.uAvaUp(final max=nSta).
- **Fix**: Added final nSta=10 to cha2 to match cha and cha1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 117. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Staging.SetPoints.Subsequences.Validation.PartLoadRatios_u_uTyp`

- **File**: [PartLoadRatios_u_uTyp.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Staging/SetPoints/Subsequences/Validation/PartLoadRatios_u_uTyp.mo)
- **Summary**: Miswired PLRs5.uUpCapMin and unexercised variable speed centrifugal SPLR in PartLoadRatios_u_uTyp
- **Issue**: Instance PLRs5 has next higher stage staUp5 = 3 and uUpCapDes = capDes1[3], but connects capMin1[1].y instead of capMin1[3].y to PLRs5.uUpCapMin. Furthermore, staTyp4 = {1, 2, 3} never exercises the variable speed centrifugal SPLR curve in any of PLRs4 through PLRs7.
- **Fix**: Connected capMin1[3].y to PLRs5.uUpCapMin and set staTyp4 to {2, 2, 3} so variable speed centrifugal SPLR calculation is exercised on both stage-up and stage-down.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 118. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Towers.FanSpeed.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Towers/FanSpeed/Controller.mo)
- **Summary**: Missing propagation and unit attribute for samplePeriod in cooling tower FanSpeed.Controller
- **Issue**: Parameter samplePeriod in Towers.FanSpeed.Controller lacks unit="s" and is omitted from the modifier list of subcomponent fanSpeRetTem, causing user-configured sampling periods to be ignored in less-coupled plants.
- **Fix**: Declared unit="s" on samplePeriod and propagated final samplePeriod=samplePeriod to fanSpeRetTem.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 119. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Towers.FanSpeed.EnabledWSE.Subsequences.IntegratedOperation`

- **File**: [IntegratedOperation.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Towers/FanSpeed/EnabledWSE/Subsequences/IntegratedOperation.mo)
- **Summary**: Maximum-speed hold latch triggers without prior WSE-only operation and fails to clear on mode exit
- **Issue**: The block froWseOnl computed uWse and chiOn.y without checking whether the plant was previously operating in WSE-only mode, and lat.clr only cleared after intModTim expired. Entering integrated operation from chiller-only mode or at initial time forced 100% tower fan speed and disabled loaCon for 10 minutes, and leaving integrated mode early failed to clear lat.
- **Fix**: Tracked prior WSE-only operation using wseOnl and preWseOnl so froWseOnl triggers lat only upon transition from WSE-only mode to integrated operation. Added clrLat to clear lat when intOpeTim expires or when integrated operation ends.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 120. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Towers.FanSpeed.EnabledWSE.Subsequences.WSEOperation`

- **File**: [WSEOperation.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Towers/FanSpeed/EnabledWSE/Subsequences/WSEOperation.mo)
- **Summary**: Fan cycle-off timer and latch accumulate and remain set outside WSE-only mode
- **Issue**: The fan cycle-off delay truDel remained active outside WSE-only mode and fanCycOff only cleared when cycOn became true. When uWse was false or chillers were running, low fan speed and low chilled water supply temperature latched fanCycOff true and locked ySpeSet at zero upon entering WSE-only mode.
- **Fix**: Gated the cycle-off condition with enaFan via chkCycOff before pre1 and truDel, and cleared fanCycOff via clrCycOff whenever onlWse is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 121. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Towers.FanSpeed.EnabledWSE.Subsequences.WSEOperation`

- **File**: [WSEOperation.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Towers/FanSpeed/EnabledWSE/Subsequences/WSEOperation.mo)
- **Summary**: Parameters yMax and yMin are not propagated to chiWatTemCon
- **Issue**: Public parameters yMax and yMin were used for linear rescaling in lin but chiWatTemCon hardcoded yMax=1, yMin=0, and y_reset=0. Non-default yMax or yMin values misaligned the controller saturation bounds and the rescaling endpoints.
- **Fix**: Propagated yMax and yMin to chiWatTemCon as yMax=yMax, yMin=yMin, and y_reset=yMin.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 122. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Towers.FanSpeed.ReturnWaterTemperature.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Towers/FanSpeed/ReturnWaterTemperature/Controller.mo)
- **Summary**: Active mode gating, part-load clamping, and startup hold propagation errors in tower return water temperature controller
- **Issue**: The controller connected staged cell status uTow directly to enaTow.uTow even when condenser water return temperature control was inactive, while enaTow.yTow only switched ySpeSet to zero without updating uTow. In addition, parLoaRat could exceed 1 and violate conWatRetSet.uOpeParLoaRat.max=1 during pull-down, and the 600 s setpoint hold parameter iniPlaTim overwrote the 300 s rolling-average startup hold in lesCouTowSpe.
- **Fix**: Gated uTow with active condenser water return temperature control and2 before enaTow.uTow, clamped parLoaRat to [0, 1] with limParLoa, and removed the iniPlaTim override on lesCouTowSpe so its 300 s startup hold matches its 300 s moving average.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 123. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Towers.FanSpeed.ReturnWaterTemperature.Subsequences.Coupled`

- **File**: [Coupled.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Towers/FanSpeed/ReturnWaterTemperature/Subsequences/Coupled.mo)
- **Summary**: Controller limits yMin and yMax overwrite physical off and full-scale fan speeds in Coupled
- **Issue**: Constant blocks zer(k=yMin) and one(k=yMax) were shared between the controller output domain inputs CWRTSpd.x1 and CWRTSpd.x2 and the physical fan speed outputs swi.u3 and CWRTSpd.f2. Setting yMin other than 0 or yMax other than 1 produced nonzero fan speed when all condenser water pumps were off and scaled maximum fan speed to yMax instead of 1.
- **Fix**: Added constant blocks maxTowSpe(k=1) for CWRTSpd.f2 and zerSpe(k=0) for swi.u3 while keeping one(k=yMax) and zer(k=yMin) on CWRTSpd.x2 and CWRTSpd.x1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 124. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Towers.FanSpeed.ReturnWaterTemperature.Subsequences.Enable`

- **File**: [Enable.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Towers/FanSpeed/ReturnWaterTemperature/Subsequences/Enable.mo)
- **Summary**: Tower fan disable state fails to latch and minimum-speed timer counts while fans are off
- **Issue**: When chaTow.y became false after disabling tower fans, logSwi1 reverted to mulOr1.y instead of holding the disabled fan state, and truDel monitored not mulOr1.y instead of the disabled fan output. Furthermore, truDel1 did not check that uFanSpe was positive, so 5 minutes of zero fan speed satisfied the minimum-speed timer prior to fan startup.
- **Fix**: Added latches latDis and latEna to hold the disabled and enabled fan states until the opposite transition condition is satisfied, connected fanOff from pre2.y to truDel.u, and gated truDel1.u with positive fan speed hysteresis hysFanOn.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 125. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Towers.FanSpeed.ReturnWaterTemperature.Subsequences.LessCoupled`

- **File**: [LessCoupled.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Towers/FanSpeed/ReturnWaterTemperature/Subsequences/LessCoupled.mo)
- **Summary**: Controller upper limit ySupConMax overwrites maximum fan speed at CWSTSpd.f2 in LessCoupled
- **Issue**: Constant block one1(k=ySupConMax) was connected to both CWSTSpd.x2 and CWSTSpd.f2. Any ySupConMax value other than 1 mapped full controller output to ySupConMax instead of 100% fan speed.
- **Fix**: Added constant block maxTowSpe(k=1) connected to CWSTSpd.f2 while keeping one1(k=ySupConMax) connected to CWSTSpd.x2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 126. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Towers.FanSpeed.ReturnWaterTemperature.Subsequences.Setpoint`

- **File**: [Setpoint.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Towers/FanSpeed/ReturnWaterTemperature/Subsequences/Setpoint.mo)
- **Summary**: Missing delayOnInit=true in delPlaEna skips startup setpoint hold when plant starts enabled
- **Issue**: Block delPlaEna omitted delayOnInit=true and used the default delayOnInit=false. When uPla was true at initial time, delPlaEna.y started true immediately and bypassed the 10-minute initial condenser water return temperature setpoint hold.
- **Fix**: Set final delayOnInit=true on delPlaEna.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 127. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Towers.Staging.Subsequences.CellsNumber`

- **File**: [CellsNumber.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Towers/Staging/Subsequences/CellsNumber.mo)
- **Summary**: Wrong WSE stage increment in booToRea1 and missing lead-cell gating on yNumCel
- **Issue**: Block booToRea1 used the default realTrue=1.0 instead of 0.5 when encoding uWse into the stage indicator vector staVec={0,0.5,1,1.5,2,2.5}, shifting WSE stages up by a full chiller stage. In addition, yNumCel ignored the lead cell enable logic or2.y, leaving tower cells enabled when all condenser water pumps were proven off.
- **Fix**: Set final realTrue=0.5 on booToRea1 and gated booToInt1.u with or2.y through enaCelAnd so yNumCel drops to zero when lead cells are disabled.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 128. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Towers.Staging.Subsequences.StageProcesses`

- **File**: [StageProcesses.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Towers/Staging/Subsequences/StageProcesses.mo)
- **Summary**: Global latch clear aborts multi-cell staging and global valve-count check enables fans against closed valves
- **Issue**: All per-cell latches lat[1:nTowCel] were cleared simultaneously by endStaPro whenever any single cell changed status, aborting remaining cells during multi-cell staging. In addition, isolation valve end-switch proof used a scalar sum totOpe > triSam and equality check u1InlIsoValOpe == u1OutIsoValOpe that evaluated true when both valves were closed, enabling fans before their own isolation valves opened.
- **Fix**: Cleared each latch lat[i] elementwise when cell i changes status or its change request clears, generated yEndSta from FallingEdge on staPro.y when all cells finish staging, and replaced the global valve-count logic with per-cell valve proof via newValCha and isoValOpe.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 129. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Towers.WaterLevel`

- **File**: [WaterLevel.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Towers/WaterLevel.mo)
- **Summary**: Default pre_y_start=false opens make-up water valve when initial level is within operating band
- **Issue**: Hysteresis block hys used the default pre_y_start=false while yMakUp was computed as not hys.y. When the initial basin water level was already between watLevMin and watLevMax, yMakUp opened the make-up water valve at initialization before the water level fell below watLevMin.
- **Fix**: Set final pre_y_start=true on hys while preserving public parameter and connector declarations for backward compatibility.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 130. `Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Validation.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/Plants/Chillers/Validation/Controller.mo)
- **Summary**: Chiller capacities entered as 200 W instead of megawatt scale in plant controller validation model
- **Issue**: The validation model specified chiDesCap={200,200} and chiMinCap={20,20} in Watts alongside VChiWat_flow_nominal=0.5 m3/s, producing internal part-load ratios near 25,000, and contained unused source blocks TOut1 and chiWatFlo alongside a mislabeled outdoor air temperature ramp TChiWatRetDow1.
- **Fix**: Set chiDesCap={6e6,6e6} and chiMinCap={6e5,6e5} in Watts consistent with 0.5 m3/s nominal chilled water flow, removed unused blocks TOut1 and chiWatFlo, and corrected the description string on TChiWatRetDow1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 131. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.CoolingOnly.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/CoolingOnly/Controller.mo)
- **Summary**: Parameter iniDam is not propagated to damper subsequence dam
- **Issue**: Public parameter iniDam on CoolingOnly.Controller was not passed to subcomponent dam, so user-configured initial damper positions were ignored.
- **Fix**: Added final iniDam=iniDam to the instantiation of dam.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 132. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.CoolingOnly.Subsequences.Alarms`

- **File**: [Alarms.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/CoolingOnly/Subsequences/Alarms.mo)
- **Summary**: Airflow sensor calibration alarm yFloSenAla is erroneously gated on occupied mode
- **Issue**: The fan-off airflow sensor calibration alarm truDel2.y was combined with occupied mode isOcc.y in and6, suppressing yFloSenAla whenever the AHU supply fan was off during unoccupied periods.
- **Fix**: Connected truDel2.y to both inputs of public block and6 so yFloSenAla triggers regardless of occupancy mode while preserving all public subcomponents.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 133. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.CoolingOnly.Subsequences.Dampers`

- **File**: [Dampers.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/CoolingOnly/Subsequences/Dampers.mo)
- **Summary**: Damper command yDam is not closed when AHU supply fan status u1Fan is false
- **Issue**: Supply fan status u1Fan only triggered a rising-edge reset on conPID while conPID.y remained connected to swi2.u3 when u1Fan was false, allowing PI windup to 100% open or leaving the damper open when the supply fan was off.
- **Fix**: Added protected switch fanOffSwi upstream of override switch swi2 to command yDam=0 whenever u1Fan is false and no commissioning override is active.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 134. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.CoolingOnly.Subsequences.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/CoolingOnly/Subsequences/SystemRequests.mo)
- **Summary**: Single reset request hysteresis clears at 0.94 instead of 0.85 and low-airflow persistence timer omits airflow terms
- **Issue**: Threshold blocks greThr and greThr3 used near-zero hysteresis looHys and damPosHys for single reset requests instead of 0.10, clearing 1-request signals near 0.94 rather than below 0.85. Furthermore, tim3(delayTime=durTimFlo) only delayed uDam > 0.95 rather than the full 2-request and 3-request low-airflow conjunctions.
- **Fix**: Set final h=0.1 on greThr, added greThrDam(t=0.95, h=0.1) for single static pressure reset requests, and placed TrueDelay blocks tim3 and tim4(delayTime=durTimFlo) downstream of the complete 3-request and 2-request conjunctions and3 and and4 while retaining the samplePeriod input samplers.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 135. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctColdDuctMin.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctColdDuctMin/Controller.mo)
- **Summary**: False diffuser oversupply warnings from dynamic minimum flow and strict inequality
- **Issue**: The diffuser oversupply warning network in Controller connected add2.u2 to the dynamic CO2-reset signal VOccZonMin_flow instead of the static design parameter VMin_flow. Under demand-controlled ventilation, VOccZonMin_flow resets up to VCooMax_flow and caused false warnings. In addition, strict inequality in Greater evaluated VCooMax_flow > add2.y as false when VMin_flow + VHeaMax_flow equaled VCooMax_flow.
- **Fix**: Added protected blocks desMinFlo, cooMaxTol, and notGre so add2 sums VHeaMax_flow and static design VMin_flow while assMes checks that the sum does not exceed VCooMax_flow within 0.5*floHys tolerance, preserving all public subcomponents.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 136. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctColdDuctMin.Subsequences.ActiveAirFlow` (**Doubt**)

- **File**: [ActiveAirFlow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctColdDuctMin/Subsequences/ActiveAirFlow.mo)
- **Summary**: Ungated oversupply check across operation modes and strict equality failure in ActiveAirFlow
- **Issue**: The oversupply warning in ActiveAirFlow summed raw input VOccMin_flow and parameter VHeaMax_flow across all operation modes, including unoccupied modes where active minimum flow is zero. Strict inequality in Greater also triggered false warnings when active minimum flow plus active heating maximum flow equaled VCooMax_flow.
- **Fix**: Connected active outputs pro.y and heaMaxFlo.y to add2, added tolerance 0.5*floHys to cooMax, and inverted Greater output gre.y through notGre before assMes so equality with VCooMax_flow does not trigger a warning.
- **Verification**: **Doubt**. ActiveAirFlow receives dynamic VOccMin_flow rather than static design VMin_flow or zone thermal state, so occupied CO2 demand-controlled ventilation resetting VOccMin_flow near VCooMax_flow can still exceed VCooMax_flow - VHeaMax_flow.

## 137. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctColdDuctMin.Subsequences.Dampers` (**Doubt**)

- **File**: [Dampers.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctColdDuctMin/Subsequences/Dampers.mo)
- **Summary**: Hot-duct airflow setpoint jumps to VActMin_flow when THotSup is colder than TZon
- **Issue**: In heating state when hot-deck supply air temperature THotSup was below zone temperature TZon by more than dTHys, switch swi2 set VHotDucDis_flow_Set to VActMin_flow instead of zero. At low heating demand where lin1.y was below VActMin_flow, this increased cold hot-deck airflow on top of the VActMin_flow already supplied by the cold duct.
- **Fix**: Connected conZer3.y to swi2.u1 instead of VActMin_flow so VHotDucDis_flow_Set becomes zero when THotSup is below TZon during heating state, and updated the block documentation accordingly.
- **Verification**: **Doubt**. ASHRAE Guideline 36 Section 5.14.5 states that the heating supply airflow setpoint shall be no higher than the minimum, which in cold-duct-minimum sequences corresponds to zero supplemental hot-duct flow rather than min(VActMin_flow, lin1.y).

## 138. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctColdDuctMin.Subsequences.Dampers` (**Doubt**)

- **File**: [Dampers.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctColdDuctMin/Subsequences/Dampers.mo)
- **Summary**: Missing negation between or2 and or1 forces heating damper closed in heating state
- **Issue**: Block or2 computes cooling or heating state, and block or1 is intended to detect cooling or deadband state to close the heating damper via booToRea1 and mul1. Connecting or2.y directly to or1.u2 without logical negation yielded or1.y = greThr1.y or greThr2.y, forcing yHeaDam to zero throughout heating state and failing to close yHeaDam during deadband state.
- **Fix**: Added a protected Logical.Not block not1 between or2.y and or1.u2 so or1.y is true in cooling or deadband state and false in heating state, and updated the description of greThr2.
- **Verification**: **Doubt**. The missing negation logic is correctly addressed by inserting a NOT block. However, for the hot-duct setpoint when THotSup < TZon, Guideline 36 phrasing is ambiguous on whether to clamp at minimum flow or zero for cold-duct-minimum units. The implemented fix capping at zero is physically sensible, but interpreting ASHRAE G36 text justifies the doubt.

## 139. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctColdDuctMin.Subsequences.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctColdDuctMin/Subsequences/SystemRequests.mo)
- **Summary**: Wrong hysteresis on 95-to-85 percent reset requests and misplaced 1-minute low-airflow timers
- **Issue**: Single temperature and static pressure reset-request comparators used near-zero hysteresis looHys or damPosHys instead of 0.10, clearing requests near 0.94 instead of 0.85. In addition, 1-minute low-airflow delay timers tim3 and tim8 delayed only the damper-above-0.95 signal rather than the low-airflow conjunctions.
- **Fix**: Set hysteresis h=0.1 on greThr and greThr10, added greThrCooDam1 and greThrHeaDam1 with h=0.1 for single damper pressure reset requests, moved TrueDelay blocks tim3, tim4, tim8, and tim9 downstream of and3, and4, and8, and and9, and corrected documentation typos.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 140. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctColdDuctMin.Subsequences.Validation.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctColdDuctMin/Subsequences/Validation/SystemRequests.mo)
- **Summary**: Zero-Kelvin initial temperature setpoints and sub-threshold damper ramps in SystemRequests validation
- **Issue**: UnitDelay blocks TZonCooSet and TZonHeaSet omitted y_start and defaulted to 0 K for the first 1800 s of simulation. In addition, damper ramps colDamPos and hotDamPos peaked at 0.70 below the 0.95 threshold, leaving static pressure reset requests untested.
- **Fix**: Set y_start=296.15 on TZonCooSet and y_start=293.15 on TZonHeaSet, and increased peak damper positions in colDamPos and hotDamPos to 1.0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 141. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctMixConDischargeSensor.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctMixConDischargeSensor/Controller.mo)
- **Summary**: Missing propagation of parameter staTim to alarm subsequence ala
- **Issue**: Parameter staTim on DualDuctMixConDischargeSensor.Controller was not propagated to subcomponent ala of type Subsequences.Alarms, causing non-default fan-startup alarm delay values to be ignored.
- **Fix**: Added final staTim=staTim to the parameter modifiers of component ala.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 142. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctMixConDischargeSensor.Subsequences.Dampers`

- **File**: [Dampers.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctMixConDischargeSensor/Subsequences/Dampers.mo)
- **Summary**: Broken heating-state cooling damper setpoint and proportional high-limit heating damper law
- **Issue**: In heating state, cooling damper controller conCooDam regulated total measured discharge flow VDis_flow to max(0, VActMin_flow - uHea*VActHeaMax_flow), double-subtracting hot-duct flow and starving minimum ventilation. Meanwhile, proportional controller conHeaDam lacked unity high-limit bias and compared uHea*VActHeaMax_flow against VDis_flow directly, producing zero output whenever uHea*VActHeaMax_flow <= VDis_flow and bounding damper position at kHeaMaxDam.
- **Fix**: Fed VActMin_flow via protected switch swiCooConSet to VDisSet_flowNor.u1 outside cooling state so conCooDam maintains VDis_flow at VActMin_flow in heating state, and mapped uHea (zeroed when THotSup < TZon) to the heating damper position capped by conHeaDam configured as a reverse-acting P-only high-limit loop around VActHeaMax_flow with unity bias via addHeaMaxLim.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 143. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctMixConDischargeSensor.Subsequences.Dampers`

- **File**: [Dampers.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctMixConDischargeSensor/Subsequences/Dampers.mo)
- **Summary**: Miswired Or gate forces heating damper closed during heating state
- **Issue**: Input or1.u2 was connected to or2.y instead of not1.y, making or1.y equal to cooling-or-heating state rather than cooling-or-deadband state. This forced heating damper output yHeaDam to zero throughout heating state and failed to force yHeaDam closed in deadband state.
- **Fix**: Replaced connect(or2.y, or1.u2) with connect(not1.y, or1.u2).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 144. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctMixConDischargeSensor.Subsequences.SystemRequests` (**Doubt**)

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctMixConDischargeSensor/Subsequences/SystemRequests.mo)
- **Summary**: Low-airflow duration timer durTimFlo delays only damper position rather than starved-flow condition
- **Issue**: Duration timers tim3 and tim8 with delayTime=durTimFlo were placed only on the damper-above-0.95 comparators rather than on the full low-airflow conjunctions, allowing instantaneous 2- and 3-request spikes on airflow setpoint increases.
- **Fix**: Combined nonzero setpoint, damper above 0.95, active zone state, and low-airflow comparisons before TrueDelay blocks tim3, tim4, tim8, and tim9 for both 2- and 3-request branches.
- **Verification**: **Doubt**. ASHRAE Guideline 36 prose contains minor syntactic ambiguity regarding whether the 1-minute duration applies to the entire low-airflow conjunction or only to damper position above 95 percent, although parameter durTimFlo is documented as duration time of airflow rate less than setpoint.

## 145. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctMixConDischargeSensor.Subsequences.SystemRequests` (**Doubt**)

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctMixConDischargeSensor/Subsequences/SystemRequests.mo)
- **Summary**: Near-zero hysteresis on 95-to-85 percent single reset requests
- **Issue**: Single reset-request thresholds greThr, greThr3, greThr9, and greThr10 used near-zero hysteresis looHys or damPosHys instead of the 0.10 deadband required to hold 1 request from 95 percent down to 85 percent.
- **Fix**: Set h=0.1 on greThr and greThr10, added protected blocks greThrCooDam1 and greThrHeaDam1 with t=0.95 and h=0.1 for booToInt1 and booToInt5, and corrected documentation typos.
- **Verification**: **Doubt**. Hysteresis fixes operate accurately to 85% bounds. Reordering of timers to cover the full logic gate is mathematically sound, but doubt arises from differing interpretations of the Guideline's phrasing on the timer's scope.

## 146. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctMixConDischargeSensor.Subsequences.Validation.ActiveAirFlow`

- **File**: [ActiveAirFlow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctMixConDischargeSensor/Subsequences/Validation/ActiveAirFlow.mo)
- **Summary**: Negative occupied minimum airflow input and incomplete operation-mode sweep in ActiveAirFlow validation
- **Issue**: Sinusoidal source minFlo had offset=0.2 and amplitude=0.3, driving occupied minimum volumetric airflow VOccMin_flow to unphysical negative values down to -0.1 m3/s, and ramp opeMod stopped at mode 6 without testing unoccupied mode 7.
- **Fix**: Set minFlo amplitude to 0.15 and offset to 0.25 so VOccMin_flow stays positive, and increased opeMod height from 5 to 6 to sweep modes 1 through 7.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 147. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctMixConDischargeSensor.Subsequences.Validation.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctMixConDischargeSensor/Subsequences/Validation/SystemRequests.mo)
- **Summary**: Uninitialized UnitDelay blocks output 0 K for temperature setpoints in SystemRequests validation
- **Issue**: UnitDelay blocks TZonCooSet and TZonHeaSet omitted y_start and supplied 0 K to TCooSet and THeaSet during the first 1800 s of simulation, and damper ramps peaked at 0.70 below the 0.95 pressure reset request threshold.
- **Fix**: Set y_start=296.15 on TZonCooSet and y_start=293.15 on TZonHeaSet, and increased peak damper positions in colDamPos and hotDamPos to 1.0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 148. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctMixConInletSensor.Subsequences.Alarms`

- **File**: [Alarms.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctMixConInletSensor/Subsequences/Alarms.mo)
- **Summary**: Unscaled default floHys permanently latches airflow comparators for terminal units up to 0.5 m3/s
- **Issue**: Alarms declared an unscaled default floHys=0.05 m3/s and damPosHys=0.05. For terminal units with VCooMax_flow <= 0.5 m3/s or VHeaMax_flow <= 0.5 m3/s, 0.1*VMax_flow - floHys <= 0 caused Greater blocks gre1 and gre2 to latch permanently true once airflow exceeded 10 percent of maximum, generating false sensor-calibration and leaking-damper alarms at zero flow.
- **Fix**: Changed the default expression of floHys to 0.01*min(VCooMax_flow, VHeaMax_flow) and reduced default damPosHys from 0.05 to 0.005.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 149. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctMixConInletSensor.Subsequences.Dampers`

- **File**: [Dampers.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctMixConInletSensor/Subsequences/Dampers.mo)
- **Summary**: Cold-duct damper loop subtracts hot-duct setpoint instead of measured hot-duct flow in heating state
- **Issue**: In heating state, sub3 subtracted hot-duct setpoint swi3.y instead of measured hot-duct airflow VHotDucDis_flow from VActMin_flow, starving minimum zone ventilation whenever the heating fan was off (such as 0 < uHea <= 0.15) or hot-duct airflow was below setpoint.
- **Fix**: Connected measured VHotDucDis_flow to sub3.u2 so VColDucDis_flow_Set maintains VColDucDis_flow + VHotDucDis_flow at VActMin_flow during heating state, while computing total setpoint VDis_flow_Set as max(VActMin_flow, VHotDucDis_flow_Set) via protected blocks subHeaSet, maxHeaSet, and swiColSet.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 150. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctMixConInletSensor.Subsequences.Dampers`

- **File**: [Dampers.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctMixConInletSensor/Subsequences/Dampers.mo)
- **Summary**: Hot-duct setpoint jumps upward to VActMin_flow when THotSup is below TZon
- **Issue**: When THotSup was colder than TZon during heating state, switch swi2 forced VHotDucDis_flow_Set directly to VActMin_flow instead of capping it at min(VActMin_flow, lin1.y), increasing colder-than-room hot-duct airflow whenever lin1.y was below VActMin_flow.
- **Fix**: Inserted protected Min block minHeaSet taking VActMin_flow and lin1.y to feed swi2.u1 so VHotDucDis_flow_Set never exceeds VActMin_flow or lin1.y when THotSup < TZon.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 151. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctMixConInletSensor.Subsequences.Dampers`

- **File**: [Dampers.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctMixConInletSensor/Subsequences/Dampers.mo)
- **Summary**: Miswired Or gate forces heating damper closed in heating state and leaves it active in deadband
- **Issue**: Input or1.u2 was connected to or2.y instead of not1.y, forcing heating damper position yHeaDam to zero throughout heating state and failing to force yHeaDam closed in deadband state.
- **Fix**: Replaced connect(or2.y, or1.u2) with connect(not1.y, or1.u2) and corrected the description string on greThr2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 152. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctMixConInletSensor.Subsequences.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctMixConInletSensor/Subsequences/SystemRequests.mo)
- **Summary**: Near-zero hysteresis on 95-to-85 percent single reset requests
- **Issue**: Single reset-request comparators greThr, greThr3, greThr9, and greThr10 used near-zero hysteresis looHys or damPosHys instead of 0.10, clearing 1-request outputs near 0.94 instead of holding them until below 0.85.
- **Fix**: Set h=0.1 on greThr and greThr10, added protected blocks greThrCooDam1 and greThrHeaDam1 with t=0.95 and h=0.1 for booToInt1 and booToInt5, and corrected documentation typos.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 153. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctMixConInletSensor.Subsequences.Validation.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctMixConInletSensor/Subsequences/Validation/SystemRequests.mo)
- **Summary**: Uninitialized temperature setpoint delays and sub-threshold damper ramps in validation model
- **Issue**: The discrete unit delay blocks TZonCooSet and TZonHeaSet omitted y_start and supplied 0 K setpoints during the first 1800 s of simulation. In addition, the ramp sources colDamPos, hotDamPos, and uHea peaked below 0.95, leaving three reset request outputs identically zero.
- **Fix**: Set y_start to 296.15 K on TZonCooSet and 293.15 K on TZonHeaSet, and increased the peak values of colDamPos, hotDamPos, and uHea to 1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 154. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctSnapActing.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctSnapActing/Controller.mo)
- **Summary**: Airflow setpoint override oveFloSet bypassed by damper control subsequences
- **Issue**: The airflow setpoint override block setOve was connected only downstream of damDuaSen and damSinSen. Overriding oveFloSet changed the reported VSet_flow and alarm input without changing the setpoints driving the cooling and heating damper controllers.
- **Fix**: Added protected override selection switches upstream of damDuaSen and damSinSen so active oveFloSet values drive the damper control loops, system requests, VSet_flow, and alarms consistently.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 155. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctSnapActing.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctSnapActing/Controller.mo)
- **Summary**: Total discharge setpoint miswired to cold and hot duct setpoint inputs of sysReq
- **Issue**: When have_duaSen is true, the total discharge airflow setpoint damDuaSen.VDis_flow_Set was connected to both sysReq.VColDuc_flow_Set and sysReq.VHotDuc_flow_Set instead of the individual duct setpoints. This supplied a positive setpoint to the inactive duct and caused false static pressure reset requests when an inactive damper was overridden open.
- **Fix**: Connected damDuaSen.VColDucDis_flow_Set to sysReq.VColDuc_flow_Set and damDuaSen.VHotDucDis_flow_Set to sysReq.VHotDuc_flow_Set.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 156. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctSnapActing.Subsequences.ActiveAirFlow` (**Doubt**)

- **File**: [ActiveAirFlow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctSnapActing/Subsequences/ActiveAirFlow.mo)
- **Summary**: Occupied heating maximum airflow setpoint below demand-controlled ventilation minimum
- **Issue**: In occupied mode, VActHeaMax_flow was set equal to VHeaMax_flow instead of the maximum of VHeaMax_flow and VOccMin_flow. Whenever demand-controlled ventilation raised VOccMin_flow above VHeaMax_flow, VActMin_flow exceeded VActHeaMax_flow, inverting the heating loop reset slope and reducing airflow below the occupied minimum ventilation rate.
- **Fix**: Added a protected Max block so VActHeaMax_flow equals max(VHeaMax_flow, VOccMin_flow) in occupied mode while remaining VHeaMax_flow in warm-up and setback modes.
- **Verification**: **Doubt**. The literal table in ASHRAE Guideline 36-2020 Section 5.11.4 lists VHeaMax_flow for occupied mode without the max(VHeaMax_flow, VOccMin_flow) guard used in Section 5.6.4, although the guard is physically required when CO2 demand-controlled ventilation resets VOccMin_flow up to VCooMax_flow.

## 157. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctSnapActing.Subsequences.DampersDualSensors`

- **File**: [DampersDualSensors.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctSnapActing/Subsequences/DampersDualSensors.mo)
- **Summary**: Inactive deck damper opens upon entering deadband due to unfrozen PI output release
- **Issue**: The multipliers booToRea and booToRea1 closed the inactive deck damper only during active cooling or active heating and released it to the PI controller output in deadband. Because the inactive PI integrator remained frozen while its deck was closed, entering deadband caused the inactive damper to open to its prior position.
- **Fix**: Drove booToRea and booToRea1 from the continuous operative-deck latch state so the inactive damper remains closed throughout deadband, and gated each damper PI reset trigger on both air handler status and deck operability.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 158. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctSnapActing.Subsequences.DampersDualSensors`

- **File**: [DampersDualSensors.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctSnapActing/Subsequences/DampersDualSensors.mo)
- **Summary**: Sampled deadband latch outputs zero airflow setpoint on initial deadband and short transitions
- **Issue**: Deadband airflow setpoint selection relied on discrete samplers samCoo and samHea with period samplePeriod. This produced zero airflow setpoints on initial deadband and on active calls shorter than or aligned with samplePeriod.
- **Fix**: Added a protected continuous Latch block tracking the last operative deck from greThr2.y and greThr1.y, defaulting initial deadband ventilation to the cold deck.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 159. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctSnapActing.Subsequences.DampersSingleSensors`

- **File**: [DampersSingleSensors.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctSnapActing/Subsequences/DampersSingleSensors.mo)
- **Summary**: Inverted air handler status multipliers hold dampers closed when air handlers are on
- **Issue**: The BooleanToReal blocks booToRea and booToRea1 used realTrue=0 and realFalse=1 on u1CooAHU and u1HeaAHU. This forced the cooling and heating dampers closed when their air handlers were proven on and allowed them to open when their air handlers were off.
- **Fix**: Set realTrue=1 and realFalse=0 on booToRea and booToRea1, and connected or1 to and1.y and and4.y so conCooDam resets to iniDam when the operative deck air handler is proven on.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 160. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctSnapActing.Subsequences.DampersSingleSensors`

- **File**: [DampersSingleSensors.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctSnapActing/Subsequences/DampersSingleSensors.mo)
- **Summary**: Sampled deadband latch closes both dampers during initial deadband and short transitions
- **Issue**: Deadband damper selection used discrete samplers samCoo and samHea feeding latches lat and lat1. On initial deadband and on transitions shorter than or aligned with samplePeriod, both latches remained false and closed both dampers while VDis_flow_Set remained positive.
- **Fix**: Added a protected continuous Latch block tracking the last operative deck from greThr2.y and greThr1.y to drive or3 and or4 without discrete sampling race conditions.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 161. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctSnapActing.Subsequences.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctSnapActing/Subsequences/SystemRequests.mo)
- **Summary**: Incorrect hysteresis widths on single reset requests and heating fan request
- **Issue**: The four single-request GreaterThreshold blocks for cooling temperature, heating temperature, cold-duct pressure, and hot-duct pressure used looHys or damPosHys instead of 0.10, clearing requests near 94% instead of 85%. In addition, yHeaFanReq used separate GreaterThreshold and LessThreshold blocks that failed to latch if looHys reached 0.14.
- **Fix**: Set h=0.1 on greThr and greThr10, added dedicated GreaterThreshold blocks with t=0.95 and h=0.1 for single damper pressure requests, and replaced the heating fan request latch logic with a direct h=0.14 hysteresis band on greThr12.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 162. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctSnapActing.Subsequences.Validation.ActiveAirFlow`

- **File**: [ActiveAirFlow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctSnapActing/Subsequences/Validation/ActiveAirFlow.mo)
- **Summary**: Negative occupied minimum airflow input in ActiveAirFlow validation model
- **Issue**: The sinusoidal validation source minFlo used offset=0.2 and amplitude=0.3, driving the occupied minimum airflow rate VOccMin_flow negative to -0.1 m3/s.
- **Fix**: Changed minFlo parameters to offset=0.3 and amplitude=0.2 so VOccMin_flow remains non-negative throughout the simulation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 163. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.DualDuctSnapActing.Subsequences.Validation.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/DualDuctSnapActing/Subsequences/Validation/SystemRequests.mo)
- **Summary**: Uninitialized UnitDelay blocks supply 0 K setpoints in SystemRequests validation model
- **Issue**: The UnitDelay blocks TZonCooSet and TZonHeaSet omitted y_start and output 0 K setpoints to sysReq.TCooSet and sysReq.THeaSet for the first 1800 s of simulation.
- **Fix**: Set y_start=296.15 on TZonCooSet and y_start=293.15 on TZonHeaSet to match the sinusoidal setpoint offsets.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 164. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanCVF.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanCVF/Controller.mo)
- **Summary**: Pre-override fan command miswired to alarm subsequence input ala.u1FanCom
- **Issue**: The alarm block input ala.u1FanCom was connected to the pre-override command damVal.y1Fan instead of the post-override command setOve.y1Fan. Manual fan overrides through oveFan caused false terminal fan status alarms after 15 s.
- **Fix**: Connected setOve.y1Fan instead of damVal.y1Fan to ala.u1FanCom.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 165. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanCVF.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanCVF/Controller.mo)
- **Summary**: Structural singularity in ParallelFanCVF.Controller for non-water heating coils
- **Issue**: The outputs yHeaValResReq and yHotWatPlaReq on Controller are unconditional, whereas the corresponding ports on sysReq exist only when heaCoi equals HeatingCoil.WaterBased. Selecting Electric or None removed the connect equations and left the model structurally singular with two unassigned outputs.
- **Fix**: Added protected conditional zero-valued Constant sources connected to yHeaValResReq and yHotWatPlaReq whenever heaCoi is not HeatingCoil.WaterBased, preserving the public connector interface.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 166. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanCVF.Subsequences.Alarms` (**Doubt**)

- **File**: [Alarms.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanCVF/Subsequences/Alarms.mo)
- **Summary**: False leaking valve alarms from plenum air mixing when parallel fan runs or coil is non-water
- **Issue**: The leaking valve alarm yLeaValAla evaluated TDis > TSup + 3 K whenever uVal was zero and u1Fan was true, even when the parallel terminal fan was running or when heaCoi was not water-based. Warm plenum air induced by the running parallel fan raises TDis well above TSup + 3 K during normal cooling and deadband operation, causing false alarms.
- **Fix**: Added protected logic gating the leaking valve alarm timer truDel6 on the terminal fan status being off (not12.y) and heaCoi being HeatingCoil.WaterBased.
- **Verification**: **Doubt**. ASHRAE Guideline 36-2020 Section 5.7.6 repeats the single-duct leaking-valve text without explicitly stating the terminal-fan-off condition, although mixing warm plenum air upstream of TDis physically raises TDis above TSup + 3 K whenever the parallel fan runs.

## 167. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanCVF.Subsequences.DamperValves`

- **File**: [DamperValves.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanCVF/Subsequences/DamperValves.mo)
- **Summary**: Parallel fan latch sticks on when VOAMin_flow is zero and les hysteresis exceeds deadband
- **Issue**: The parallel fan latch lat cleared only when VPri_flow exceeded 1.1*VOAMin_flow for 180 s, which could never occur when both VOAMin_flow and VPri_flow dropped to zero in non-occupied, standby, or window-open modes. In addition, additive hysteresis h=floHys on les exceeded 1.1*VOAMin_flow whenever VOAMin_flow was smaller than 10*floHys.
- **Fix**: Removed additive hysteresis on les, gated the fan turn-on delay truDel7 on VOAMin_flow being positive, and cleared lat whenever VOAMin_flow is zero or uOpeMod is unoccupied.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 168. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanCVF.Subsequences.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanCVF/Subsequences/SystemRequests.mo)
- **Summary**: Incorrect hysteresis thresholds on single reset requests in ParallelFanCVF.SystemRequests
- **Issue**: The single-request GreaterThreshold blocks greThr, greThr3, and greThr5 used looHys, damPosHys, and valPosHys instead of h=0.10, releasing single reset requests near 94.5% instead of 85%.
- **Fix**: Set h=0.1 on greThr and greThr5, and added a dedicated GreaterThreshold block greThrDam1 with t=0.95 and h=0.1 for the single static pressure reset request.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 169. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanCVF.Subsequences.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanCVF/Subsequences/SystemRequests.mo)
- **Summary**: Low-airflow timer tim3 delays only damper position instead of combined airflow conditions
- **Issue**: The 1-minute delay tim3 delayed only the damper position check uDam > 0.95 rather than the combined low-airflow conditions VPri_flow < 0.5*VSet_flow and VPri_flow < 0.7*VSet_flow. Any step increase in VSet_flow or brief dip in VPri_flow while uDam > 0.95 triggered 2 or 3 requests instantaneously.
- **Fix**: Moved tim3 downstream of and3 for the 3-request branch and added tim3_2 with delayTime=durTimFlo downstream of and4 for the 2-request branch.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 170. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanCVF.Subsequences.Validation.ActiveAirFlow`

- **File**: [ActiveAirFlow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanCVF/Subsequences/Validation/ActiveAirFlow.mo)
- **Summary**: Negative minimum airflow input and missing unoccupied mode in validation model
- **Issue**: The validation source minFlo used offset=0.2 and amplitude=0.3, driving VOccMin_flow negative to -0.1 m3/s, and opeMod used height=5, omitting OperationModes.unoccupied (7).
- **Fix**: Set minFlo to offset=0.3 and amplitude=0.2, and increased opeMod height from 5 to 6.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 171. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanCVF.Subsequences.Validation.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanCVF/Subsequences/Validation/SystemRequests.mo)
- **Summary**: Uninitialized UnitDelay TZonCooSet supplies 0 K cooling setpoint in validation model
- **Issue**: The UnitDelay block TZonCooSet omitted y_start and supplied an unphysical 0 K cooling setpoint to sysReq.TCooSet during the first 1800 s of simulation.
- **Fix**: Set y_start=296.15 on TZonCooSet to match the sinusoidal source offset.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 172. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanVVF.Controller` (**Doubt**)

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanVVF/Controller.mo)
- **Summary**: Pre-override fan command damVal.y1Fan miswired to ala.u1FanCom
- **Issue**: The pre-override fan command damVal.y1Fan was connected to ala.u1FanCom instead of the post-override command setOve.y1Fan, generating false fan status alarms during manual fan overrides.
- **Fix**: Connected setOve.y1Fan instead of damVal.y1Fan to ala.u1FanCom.
- **Verification**: **Doubt**. Added protected logic to enforce a max(VFan_flow_Set, minRat) floor when overriding the VVF fan on. This is physically required to actually move air when the fan is forced on, as G36 Section 5.8.7 doesn't explicitly declare the command rate for a stopped VVF fan.

## 173. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanVVF.Controller` (**Doubt**)

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanVVF/Controller.mo)
- **Summary**: Structural singularity and active valve outputs for non-water coil configurations
- **Issue**: Unconditional outputs yHeaValResReq and yHotWatPlaReq lost their defining equations when heaCoi was not HeatingCoil.WaterBased, making Controller structurally singular. In addition, yVal remained active when heaCoi was HeatingCoil.None and yLeaValAla remained active for non-water coils.
- **Fix**: Added protected conditional zero-valued Constant blocks for yHeaValResReq and yHotWatPlaReq when heaCoi is not water-based, forced heating off in setOve when heaCoi is HeatingCoil.None, and set yLeaValAla to zero when heaCoi is not water-based.
- **Verification**: **Doubt**. Added protected logic to enforce a max(VFan_flow_Set, minRat) floor when overriding the VVF fan on. This is physically required to actually move air when the fan is forced on, as G36 Section 5.8.7 doesn't explicitly declare the command rate for a stopped VVF fan.

## 174. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanVVF.Controller` (**Doubt**)

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanVVF/Controller.mo)
- **Summary**: Zero parallel fan airflow setpoint when oveFan overrides a stopped fan on
- **Issue**: Overriding a stopped variable-volume parallel fan on via oveFan=2 set y1Fan to true while multiplying damVal.VFan_flow_Set=0 by 1, leaving VFan_flow_Set at 0 m3/s instead of at least minRat.
- **Fix**: Added protected override blocks enforcing max(damVal.VFan_flow_Set, minRat) before mul1 when oveFan equals 2.
- **Verification**: **Doubt**. ASHRAE Guideline 36-2020 Section 5.8.7 specifies binary fan on/off override without explicitly stating whether overriding a stopped variable-volume parallel fan on commands minRat or maxRat.

## 175. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanVVF.Subsequences.DamperValves`

- **File**: [DamperValves.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanVVF/Subsequences/DamperValves.mo)
- **Summary**: Duplicate hysteresis upstream of cooling fan latch deadlocks parallel fan startup
- **Issue**: Comparators gre and gre1 applied hysteresis h=floHys upstream of Latch block lat for occupied cooling fan control. Because Latchalready separates the start threshold VOAMin_flow - 0.5*minRat from the stop threshold VOAMin_flow and triggers only on rising edges, setting floHys greater than or equal to 0.5*minRat inverted the set and clear thresholds and permanently deadlocked lat.y at false.
- **Fix**: Removed the final h=floHys modifier from Greater blocks gre and gre1 so Latch block lat implements the exact 0.5*minRat hysteresis band between fan startup and shutdown.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 176. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanVVF.Subsequences.DamperValves`

- **File**: [DamperValves.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanVVF/Subsequences/DamperValves.mo)
- **Summary**: Parallel fan command fails to enable when fan flow setpoint is at or below floHys
- **Issue**: The parallel fan command y1Fan was derived from GreaterThreshold greThr3 comparing VFan_flow_Set against floHys, which defaulted to an unscaled 0.01 m3/s. Whenever minRat was less than or equal to floHys, y1Fan remained false throughout first-stage heating while the heating valve opened. In cooling and deadband, positive fan flow setpoints at or below floHys also produced y1Fan equal to false while VFan_flow_Set was positive.
- **Fix**: Replaced GreaterThreshold greThr3 with logical blocks that derive y1Fan directly from active mode and outdoor-air deficit conditions while gating off in unoccupied mode. Scaled the default value of floHys to 0.01*VMin_flow and removed hysteresis from gre2 so y1Fan matches positive VFan_flow_Set across all modes.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 177. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanVVF.Subsequences.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanVVF/Subsequences/SystemRequests.mo)
- **Summary**: 1-request reset comparators clear near 95% instead of 85%
- **Issue**: The 1-request GreaterThreshold blocks for cooling supply air temperature reset (greThr), static pressure reset (greThr3), and hot-water reset (greThr5) used near-zero hysteresis parameters looHys, damPosHys, and valPosHys instead of 0.1. As a result, 1-request outputs cleared near 94% instead of remaining active until the control signal dropped to 85%.
- **Fix**: Set final h=0.1 on greThr and greThr5, and added dedicated GreaterThreshold block greThrDam with final t=0.95 and final h=0.1 for the 1-request static pressure branch while retaining greThr3 for the 2-request and 3-request conditions.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 178. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanVVF.Subsequences.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanVVF/Subsequences/SystemRequests.mo)
- **Summary**: Upstream 120 s sampling and un-delayed airflow comparisons corrupt static pressure request timing
- **Issue**: Continuous inputs uCoo, VPri_flow, VSet_flow, and uDam were sampled with zero-order-hold Sampler blocks at samplePeriod=120 s upstream of the 60 s TrueDelay block tim3. In addition, tim3 delayed only uDam > 0.95 while VSet_flow > floHys and the 50% and 70% low-airflow comparisons bypassed the 60 s persistence delay.
- **Fix**: Removed the protected upstream Sampler instances while preserving public parameter samplePeriod, connected the continuous inputs directly, and placed TrueDelay blocks tim3 and tim6 with delayTime=durTimFlo downstream of the combined 3-request and 2-request conditions.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 179. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.ParallelFanVVF.Subsequences.Validation.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/ParallelFanVVF/Subsequences/Validation/SystemRequests.mo)
- **Summary**: Validation ramp inputs never cross 0.95 position or 17 K temperature thresholds
- **Issue**: Ramp sources damPos and valPos started at 0.7 and ramped down to 0, never exceeding the 0.95 request activation threshold. Ramp source TDis also decreased by only 5 K to 15 K below TDisSet, never crossing the 17 K threshold for 3 hot-water reset requests.
- **Fix**: Set offset=1 and height=-1 on damPos and valPos, and set height=-8 on TDis so all static pressure, hot-water reset, and hot-water plant request thresholds and hysteresis resets are exercised.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 180. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.Reheat.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/Reheat/Controller.mo)
- **Summary**: Missing propagation of iniDam to DamperValves subsequence
- **Issue**: Public parameter iniDam on Reheat.Controller was not propagated to subsequence instance damVal, leaving damVal.iniDam fixed at its default value of 0.01 regardless of the controller parameter setting.
- **Fix**: Added final iniDam=iniDam to the modifier list of component damVal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 181. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.Reheat.Subsequences.ActiveAirFlow`

- **File**: [ActiveAirFlow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/Reheat/Subsequences/ActiveAirFlow.mo)
- **Summary**: Zero active heating airflow setpoints during freeze protection mode
- **Issue**: ActiveAirFlow checked only warmUp and setBack modes when enabling non-occupied heating airflow setpoints, omitting OperationModes.freezeProtection. When uOpeMod equaled freezeProtection, ActiveAirFlow output zero for VActHeaMin_flow and VActHeaMax_flow, closing the VAV damper during freeze protection setback.
- **Fix**: Added constant freProMod, comparator ifFrePro, and logical Or block or4 so OperationModes.freezeProtection applies the setback active heating airflow setpoints VHeaMax_flow and VCooMax_flow.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 182. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.Reheat.Subsequences.Alarms`

- **File**: [Alarms.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/Reheat/Subsequences/Alarms.mo)
- **Summary**: Low discharge temperature delay timers run before plant, fan, and occupancy gating
- **Issue**: Low discharge air temperature TrueDelay blocks truDel4 and truDel5 ran directly on temperature comparators les1 and les2 upstream of fanHotPlaOn and isOcc gating. The delay timers expired while the hot-water plant, supply fan, or occupied mode was inactive and triggered false Level 2 and Level 3 alarms immediately upon startup.
- **Fix**: Rewired logical And blocks and6, and15, and8, and and14 upstream of truDel4 and truDel5 so lowTemTim accumulates only while the zone is occupied and both the supply fan and hot-water plant are proven on.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 183. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.Reheat.Subsequences.Alarms`

- **File**: [Alarms.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/Reheat/Subsequences/Alarms.mo)
- **Summary**: Unscaled default floHys permanently latches airflow comparator for small terminal units
- **Issue**: Parameter floHys had an unscaled default of 0.05 m3/s. For any terminal unit with VCooMax_flow at or below 0.5 m3/s using the default floHys, the reset threshold 0.1*VCooMax_flow - floHys of comparator gre1 was non-positive, permanently latching gre1.y true once triggered.
- **Fix**: Changed the default value of parameter floHys to 0.01*VCooMax_flow.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 184. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.Reheat.Subsequences.DamperValves`

- **File**: [DamperValves.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/Reheat/Subsequences/DamperValves.mo)
- **Summary**: Occupied low-discharge-temperature protection uses wrong setpoint and chatters, and occupied heating omits TDisMin floor
- **Issue**: During occupied cooling or deadband when TDis dropped below TDisMin, switch swi3 set conVal.u_s to max(TSupSet, TDisMin) instead of TDisMin while lowMin cut yVal to zero at TDisMin + dTHys, causing bang-bang valve chattering whenever TSupSet exceeded TDisMin + dTHys. In occupied heating, conTDisHeaSet also lacked the TDisMin floor.
- **Fix**: Applied max(conTDisHeaSet.y, TDisMin) via switch swi7 during occupied heating, connected lowDisAirTem.y (TDisMin) to swi3.u3 as the non-heating low-limit setpoint, and latched the occupied low-limit enable via latLow until TDis exceeds TDisMin + dTHys and conVal.y falls below looHys.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 185. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.Reheat.Subsequences.DamperValves`

- **File**: [DamperValves.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/Reheat/Subsequences/DamperValves.mo)
- **Summary**: Un-interlocked 600-second TrueFalseHold blocks cause simultaneous cooling and reheat and lock heating airflow
- **Issue**: Independent 600-second TrueFalseHold blocks truFalHol and truFalHol1 held the heating and cooling states active without mutual exclusion. Leaving heating kept the reheat valve controller active for 600 s during deadband or cooling, and entering heating within 600 s after cooling locked VSet_flow to VActCooMin_flow.
- **Fix**: Removed TrueFalseHold blocks truFalHol and truFalHol1 and connected state comparators greThr1 and greThr2 directly to the cooling, deadband, and heating control branches.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 186. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.Reheat.Subsequences.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/Reheat/Subsequences/SystemRequests.mo)
- **Summary**: 1-request reset comparators use near-zero hysteresis instead of 0.1
- **Issue**: The 1-request GreaterThreshold blocks greThr, greThr3, and greThr5 used near-zero hysteresis parameters looHys, damPosHys, and valPosHys instead of 0.1, clearing 1-request outputs near 94% instead of 85%.
- **Fix**: Set final h=0.1 on greThr and greThr5, and added dedicated GreaterThreshold block greThrDam with final t=0.95 and final h=0.1 for the 1-request static pressure branch while retaining greThr3 for the 2-request and 3-request conditions.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 187. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.Reheat.Subsequences.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/Reheat/Subsequences/SystemRequests.mo)
- **Summary**: Upstream 120 s sampling and un-delayed airflow comparisons distort static pressure reset requests
- **Issue**: Continuous inputs uCoo, uDam, VDis_flow, and VSet_flow were sampled at samplePeriod=120 s upstream of the 60 s TrueDelay block tim3, and tim3 delayed only uDam > 0.95 instead of the full low-airflow static pressure request conditions.
- **Fix**: Removed the protected upstream Sampler instances while keeping public parameter samplePeriod, wired the continuous inputs directly, and placed TrueDelay blocks tim3 and tim6 with delayTime=durTimFlo after the combined 3-request and 2-request conditions.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 188. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanCVF.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/SeriesFanCVF/Controller.mo)
- **Summary**: Pre-override fan command wired to alarm block input ala.u1FanCom
- **Issue**: SeriesFanCVF.Controller connected pre-override fan command damVal.y1Fan instead of post-override command setOve.y1Fan to alarm input ala.u1FanCom, triggering false fan status alarms whenever oveFan was active.
- **Fix**: Connected post-override fan command setOve.y1Fan to ala.u1FanCom.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 189. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanCVF.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/SeriesFanCVF/Controller.mo)
- **Summary**: Unassigned public outputs yHeaValResReq and yHotWatPlaReq when heaCoi is not water-based
- **Issue**: Public outputs yHeaValResReq and yHotWatPlaReq on SeriesFanCVF.Controller are declared unconditionally, whereas sysReq.yHeaValResReq and sysReq.yHotWatPlaReq exist only when heaCoi equals HeatingCoil.WaterBased. Setting heaCoi to Electric or None left two public outputs without equations and caused a structural singularity.
- **Fix**: Added a protected conditional Integer Constant block zerReq(final k=0) enabled when heaCoi <> HeatingCoil.WaterBased and connected it to yHeaValResReq and yHotWatPlaReq, preserving the unconditional public interface while balancing equations in all heating coil configurations.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 190. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanCVF.Subsequences.DamperValves`

- **File**: [DamperValves.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/SeriesFanCVF/Subsequences/DamperValves.mo)
- **Summary**: Series-fan startup interlock deadlocks fan off or locks primary damper closed
- **Issue**: Fan proof timer tim(t=15) was driven solely by u1TerFan, so whenever u1TerFan was already true for 15 s before a rising edge of fan demand or4.y, tim.passed held lat.clr true, preventing damper closure and permanently blocking fan startup y1Fan. Conversely, if or4.y dropped false before tim.passed became true, lat.y remained latched true and locked yDam at zero.
- **Fix**: Gated tim.u with u1TerFan and pre(lat1.y) via Logical.Pre block preFan and Logical.And block and1 so the 15 s proof timer runs only after the terminal fan is commanded on, and cleared lat.clr via Logical.Or block or3 when either tim.passed is true or or4.y is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 191. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanCVF.Subsequences.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/SeriesFanCVF/Subsequences/SystemRequests.mo)
- **Summary**: Level-1 cooling SAT, static pressure, and hot-water reset comparators clear near 94% instead of 85%
- **Issue**: Level-1 reset comparators greThr, greThr3, and greThr5 used near-zero hysteresis parameters looHys, damPosHys, and valPosHys instead of 0.1, clearing 1-request signals near 94% instead of 85%.
- **Fix**: Set final h=0.1 on greThr and greThr5, and added dedicated GreaterThreshold block greThrDam with final t=0.95 and final h=0.1 feeding booToInt1 while keeping greThr3 for tim3.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 192. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanCVF.Subsequences.Validation.ActiveAirFlow`

- **File**: [ActiveAirFlow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/SeriesFanCVF/Subsequences/Validation/ActiveAirFlow.mo)
- **Summary**: Validation source minFlo drives occupied minimum airflow negative
- **Issue**: Sinusoidal source minFlo used offset=0.2 and amplitude=0.3, driving occupied minimum airflow VOccMin_flow negative to -0.1 m3/s during the second half of the simulation.
- **Fix**: Set final amplitude=0.2 and final offset=0.3 on minFlo so VOccMin_flow remains non-negative throughout the simulation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 193. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanCVF.Subsequences.Validation.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/SeriesFanCVF/Subsequences/Validation/SystemRequests.mo)
- **Summary**: UnitDelay TCooSet initializes cooling setpoint to 0 K for first 1800 s
- **Issue**: UnitDelay block TCooSet omitted parameter y_start, defaulting to 0 K (-273.15 degC) for the first 1800 s sample period.
- **Fix**: Added final y_start=296.15 to UnitDelay block TCooSet to match sine.offset.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 194. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanVVF.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/SeriesFanVVF/Controller.mo)
- **Summary**: Pre-override fan command wired to alarm block input ala.u1FanCom
- **Issue**: SeriesFanVVF.Controller wired pre-override fan command damVal.y1Fan instead of post-override command setOve.y1Fan to alarm input ala.u1FanCom, triggering false fan status alarms during manual fan overrides.
- **Fix**: Connected post-override fan command setOve.y1Fan to ala.u1FanCom. Note that pre-zeroing of damVal.VFan_flow_Set occurs inside SeriesFanVVF.Subsequences.DamperValves, which is outside the assigned file list for this slice.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 195. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanVVF.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/SeriesFanVVF/Controller.mo)
- **Summary**: Unassigned public outputs yHeaValResReq and yHotWatPlaReq when heaCoi is not water-based
- **Issue**: Public outputs yHeaValResReq and yHotWatPlaReq on SeriesFanVVF.Controller are declared unconditionally, whereas sysReq.yHeaValResReq and sysReq.yHotWatPlaReq exist only when heaCoi equals HeatingCoil.WaterBased, causing a structural singularity when heaCoi is Electric or None.
- **Fix**: Added a protected conditional Integer Constant block zerReq(final k=0) enabled when heaCoi <> HeatingCoil.WaterBased and connected it to yHeaValResReq and yHotWatPlaReq, preserving the unconditional public interface while balancing equations in all heating coil configurations.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 196. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanVVF.Subsequences.Alarms` (**Doubt**)

- **File**: [Alarms.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/SeriesFanVVF/Subsequences/Alarms.mo)
- **Summary**: Unconditional leaking-valve alarm for non-water heating coils
- **Issue**: The leaking-valve alarm yLeaValAla and assertion assMes6 lacked a heating-coil type check. They generated false leaking-water-valve alarms when heaCoi was Electric or None.
- **Fix**: Added a protected check havWatCoi for heaCoi == HeatingCoil.WaterBased and gated leaValAla1.y with and20 before truDel6.u so that yLeaValAla and assMes6 only activate for water-based heating coils. Updated the class documentation accordingly.
- **Verification**: **Doubt**. Suppressing yLeaValAla for non-water coils is backward compatible. Accounting for warm induced plenum air in TDis > TSup + 3 K was not added because the block has no zone or plenum temperature input on its public interface.

## 197. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanVVF.Subsequences.DamperValves`

- **File**: [DamperValves.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/SeriesFanVVF/Subsequences/DamperValves.mo)
- **Summary**: Series fan airflow setpoint smaller than primary airflow setpoint
- **Issue**: In a series fan-powered VAV terminal unit, total fan airflow equals primary airflow plus induced plenum airflow, so VFan_flow_Set must be at least VPri_flow_Set whenever the fan operates. DamperValves set VFan_flow_Set to VOAMin_flow in deadband, heating, TSup > TZon cooling, and flow overrides, which allowed VFan_flow_Set < VPri_flow_Set. In addition, oveFloSet documented option 4 for heating maximum airflow even though option 4 is not implemented.
- **Fix**: Connected max1.y to swi4.u1, swi7.u1, heaFanRat.f1, and swi8.u3, and bounded heaFanRat.f2 with max(maxRat, max1.y) via max2 so VFan_flow_Set >= VPri_flow_Set across all active operating states and flow overrides. Removed unimplemented option 4 from the oveFloSet description and updated the documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 198. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanVVF.Subsequences.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/SeriesFanVVF/Subsequences/SystemRequests.mo)
- **Summary**: Incorrect hysteresis width on 95%-to-85% system reset requests
- **Issue**: GreaterThreshold blocks greThr, greThr3, and greThr5 used closed-position tolerances looHys, damPosHys, and valPosHys instead of h = 0.1. Reset requests cleared at 94% to 94.5% instead of 85%.
- **Fix**: Set final h = 0.1 on greThr, greThr3, and greThr5 so 1-request reset signals activate above 95% and clear below 85%.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 199. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanVVF.Subsequences.SystemRequests`

- **File**: [SystemRequests.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/SeriesFanVVF/Subsequences/SystemRequests.mo)
- **Summary**: Upstream 120 s discrete samplers distort 60 s static-pressure request delay
- **Issue**: Discrete 120 s zero-order-hold samplers were placed upstream of the 60 s TrueDelay block tim3, and tim3 only delayed uDam > 0.95 without including VSet_flow > 0 and low primary airflow. Momentary spikes at sample instants caused false 2-request and 3-request outputs, and genuine 1-minute starvation events could be delayed up to 180 s or missed.
- **Fix**: Removed upstream samplers sampler1, sampler2, and sampler3 so thresholds evaluate continuous inputs uDam, VPri_flow, and VSet_flow. Applied 60 s TrueDelay blocks tim3 and tim6 directly to the combined 3-request and 2-request conditions.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 200. `Buildings.Controls.OBC.ASHRAE.G36.TerminalUnits.SeriesFanVVF.Subsequences.Validation.ActiveAirFlow`

- **File**: [ActiveAirFlow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/TerminalUnits/SeriesFanVVF/Subsequences/Validation/ActiveAirFlow.mo)
- **Summary**: Negative occupied minimum airflow input in validation model
- **Issue**: Validation sine source minFlo used offset = 0.2 and amplitude = 0.3, which drove the occupied minimum airflow input VOccMin_flow negative down to -0.1 m3/s.
- **Fix**: Reduced minFlo amplitude from 0.3 to 0.15 so VOccMin_flow stays non-negative between 0.05 m3/s and 0.35 m3/s.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 201. `Buildings.Controls.OBC.ASHRAE.G36.ThermalZones.Alarms`

- **File**: [Alarms.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/ThermalZones/Alarms.mo)
- **Summary**: Level 2 high-CO2 alarm active outside occupied mode and masks Level 3 alarm
- **Issue**: The Level 2 high-CO2 alarm condition ppmCO2 > 1.1*CO2Set fed tenMinDur4 without checking that uOpeMod equals OperationModes.occupied. This caused false Level 2 alarms outside occupied mode and suppressed the Level 3 unoccupied sensor-calibration alarm via not6 and and6 when CO2 drifted above 1.1*CO2Set.
- **Fix**: Gated greThr1.y with uOpeMod == OperationModes.occupied using protected blocks occMod, intEqu2, and and7 before tenMinDur4.u, and updated the documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 202. `Buildings.Controls.OBC.ASHRAE.G36.ThermalZones.ControlLoops`

- **File**: [ControlLoops.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/ThermalZones/ControlLoops.mo)
- **Summary**: Premature PI integrator reset during active zone cooling and heating control
- **Issue**: Connecting enaCooLoo.y and enaHeaLoo.y directly to conCoo.trigger and conHea.trigger reset the PI integrators to zero whenever TZon crossed the dTHys band around setpoint while the control loops were still enabled.
- **Fix**: Added Latch blocks latCoo and latHea set by enaCooLoo.y and enaHeaLoo.y and cleared by disCooCon.y and disHeaCon.y. Connected the latch outputs to conCoo.trigger, conHea.trigger, zerCoo.u, and zerHea.u so PI integrators only reset when transitioning from disabled to enabled.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 203. `Buildings.Controls.OBC.ASHRAE.G36.ThermalZones.Setpoints`

- **File**: [Setpoints.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/ThermalZones/Setpoints.mo)
- **Summary**: Broken 1-minute occupancy restoration timer and frozen setpoints while unpopulated
- **Issue**: TrueFalseHold truHol measured its 60 s hold from the rising edge of tim.passed rather than from occupancy resumption, dropping immediately after 6 minutes of unoccupancy and blocking demand-limit updates via TriggeredSampler blocks cooSetSam and heaSetSam.
- **Fix**: Replaced truHol, edg1, cooSetSam, and heaSetSam with a 60 s occupancy timer popTim and latch unpLat cleared when populated for 60 s or when leaving occupied mode, shifting live setpoints directly by +0.5 K and -0.5 K.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 204. `Buildings.Controls.OBC.ASHRAE.G36.ThermalZones.Setpoints`

- **File**: [Setpoints.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/ThermalZones/Setpoints.mo)
- **Summary**: Local heating setpoint adjustment disabled during warm-up and cool-down modes
- **Issue**: Local heating setpoint adjustment switch swi3.u2 was gated by occupied mode intEqu2.y instead of or9.y, which discarded local heating adjustments during warmUp and coolDown modes.
- **Fix**: Gated both cooling and heating local setpoint adjustments with or9.y so local adjustments apply in occupied, warmUp, and coolDown modes.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 205. `Buildings.Controls.OBC.ASHRAE.G36.ThermalZones.Setpoints`

- **File**: [Setpoints.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/ThermalZones/Setpoints.mo)
- **Summary**: Misplaced local-adjustment limiters and inverted unoccupied setpoint bounds
- **Issue**: Limiters cooSetLim and heaSetLim were placed downstream of window-open switches, demand-limit offsets, and occupancy setbacks, and were applied even when have_locAdj was false. Downstream min and max comparisons against TUnoCooSet and TUnoHeaSet also had inverted inequality directions and overwrote window-open setpoints TWinOpeCooSet and TWinOpeHeaSet as well as demand-limit adjustments.
- **Fix**: Applied cooSetLim and heaSetLim only to locally adjusted occupied setpoints when have_locAdj is true. Bounded unoccupied setpoints via max(TUnoCooSet, swi17.y) and min(TUnoHeaSet, swi18.y) prior to mode selection, and placed occupancy setbacks, demand-limit offsets, window-open overrides, and the 0.5 K anti-overlap check downstream.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 206. `Buildings.Controls.OBC.ASHRAE.G36.ThermalZones.Setpoints`

- **File**: [Setpoints.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/ThermalZones/Setpoints.mo)
- **Summary**: Zero-Kelvin initialization and full-setpoint freeze during demand limiting
- **Issue**: TriggeredSampler blocks cooSetFre and heaSetFre defaulted to y_start = 0, outputting 0 K setpoints whenever demand limiting was active at initialization. They also froze the entire mode-selected setpoint instead of freezing only the local setpoint adjustment offset.
- **Fix**: Sampled only the local adjustment offsets swi4.y and swi6.y on post-initialization demand-limit onset using edg(pre_u_start=true) and latDemEdg, and held initial adjustment values via TriggeredMax blocks iniCooAdj and iniHeaAdj when demand limiting is already active at initialization.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 207. `Buildings.Controls.OBC.ASHRAE.G36.ThermalZones.Validation.Setpoints`

- **File**: [Setpoints.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/ThermalZones/Validation/Setpoints.mo)
- **Summary**: Inverted window status wiring on setpoint adjustment switches in validation model
- **Issue**: Switches swi1 and swi2 used the inverted signal not2.y instead of winSta.y on u2, forcing local setpoint adjustments to zero when the window was closed instead of when the window was open.
- **Fix**: Connected winSta.y instead of not2.y to swi1.u2 and swi2.u2 so local adjustments are zeroed only when the window is open.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 208. `Buildings.Controls.OBC.ASHRAE.G36.VentilationZones.ASHRAE62_1.Setpoints`

- **File**: [Setpoints.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/VentilationZones/ASHRAE62_1/Setpoints.mo)
- **Summary**: Unclamped parallel-fan airflow deduction inverts CO2 ventilation reset slope
- **Issue**: When have_CO2Sen and have_parFanPowUni were true outside cooling state, unclamped VCooMax_flow - VParFan_flow fed occMinAirSet.f2, inverting the CO2 reset slope whenever VCooMax_flow - VParFan_flow < VMin_flow and allowing negative VOccZonMin_flow when VParFan_flow > VCooMax_flow.
- **Fix**: Added CDL.Reals.Max block max2 to bound maxFloCO2.y from below by zonMinFlo.y before occMinAirSet.f2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 209. `Buildings.Controls.OBC.ASHRAE.G36.VentilationZones.ASHRAE62_1.Validation.Setpoints`

- **File**: [Setpoints.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/VentilationZones/ASHRAE62_1/Validation/Setpoints.mo)
- **Summary**: Negative parallel fan airflow input in ASHRAE 62.1 validation model
- **Issue**: Validation sine source parFanFlo used offset = 0.008 and amplitude = 0.01, driving parallel fan volumetric flow rate VParFan_flow negative down to -0.002 m3/s.
- **Fix**: Reduced parFanFlo amplitude from 0.01 to 0.008 so VParFan_flow stays non-negative.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 210. `Buildings.Controls.OBC.ASHRAE.G36.VentilationZones.Title24.Setpoints`

- **File**: [Setpoints.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/VentilationZones/Title24/Setpoints.mo)
- **Summary**: Inverted window-open and unpopulated switch priority for VOccZonMin_flow
- **Issue**: For VOccZonMin_flow, outer switch zonOccMin checked notOcc while inner switch zonOccMin1 checked winOpe, outputting 0.25*VAreMin_flow instead of 0 when a window was open in an unpopulated zone.
- **Fix**: Swapped the priority of zonOccMin and zonOccMin1 so winOpe forces VOccZonMin_flow to 0 with highest priority, and updated the documentation order.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 211. `Buildings.Controls.OBC.ASHRAE.G36.VentilationZones.Title24.Setpoints`

- **File**: [Setpoints.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/VentilationZones/Title24/Setpoints.mo)
- **Summary**: Unclamped parallel-fan airflow deduction inverts Title 24 CO2 reset slope
- **Issue**: When have_CO2Sen and have_parFanPowUni were true outside cooling state, unclamped VCooMax_flow - VParFan_flow fed zonOccMin3.f2, inverting the Title 24 CO2 reset slope below VMin_flow and allowing negative VOccZonMin_flow.
- **Fix**: Added CDL.Reals.Max block max2 to bound maxFloCO2.y from below by zonMinFlo.y before zonOccMin3.f2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 212. `Buildings.Controls.OBC.ASHRAE.G36.VentilationZones.Title24.Setpoints`

- **File**: [Setpoints.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/VentilationZones/Title24/Setpoints.mo)
- **Summary**: Unconnected switch input causes structural singularity for default CO2 configuration
- **Issue**: When have_CO2Sen was true and have_typTerUni, have_parFanPowUni, and have_SZVAV remained at their default false values, zonOccMin1 was enabled while gai1, zonOccMin2, and zonOccMin3 were all disabled, leaving zonOccMin1.u3 unconnected.
- **Fix**: Changed the condition on zonOccMin2 to have_CO2Sen and not (have_SZVAV or have_parFanPowUni), guarded zonOccMin3 with not have_SZVAV, and updated enable conditions on VCooMax_flow, zonCooMaxFlo, and hal to have_CO2Sen and not have_SZVAV.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 213. `Buildings.Controls.OBC.ASHRAE.G36.VentilationZones.Title24.Validation.Setpoints`

- **File**: [Setpoints.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/VentilationZones/Title24/Validation/Setpoints.mo)
- **Summary**: Negative parallel fan airflow input in Title 24 validation model
- **Issue**: Validation sine source parFanFlo used offset = 0.008 and amplitude = 0.01, driving parallel fan volumetric flow rate VParFan_flow negative down to -0.002 m3/s.
- **Fix**: Reduced parFanFlo amplitude from 0.01 to 0.008 so VParFan_flow stays non-negative.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 214. `Buildings.Controls.OBC.ASHRAE.G36.ZoneGroups.GroupStatus`

- **File**: [GroupStatus.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/ZoneGroups/GroupStatus.mo)
- **Summary**: Group-average temperature difference divided by building zone count instead of group zone count
- **Issue**: Blocks div1 and div2 divided nGroZon-zone temperature difference sums by totZon(k=nBuiZon) instead of nGroZon, scaling down the group-average temperature differences whenever nGroZon < nBuiZon.
- **Fix**: Set totZon parameter k to nGroZon and divided group temperature difference sums by max(1, nGroZon - yOpeWin).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 215. `Buildings.Controls.OBC.ASHRAE.G36.ZoneGroups.GroupStatus`

- **File**: [GroupStatus.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/ZoneGroups/GroupStatus.mo)
- **Summary**: Open-window zones not excluded from group-average setback and setup calculations
- **Issue**: GroupStatus included zones with open windows when summing TZon, THeaSetOff, and TCooSetOff for ySetBac and ySetUp, and documented the inverted boolean sense for u1Win.
- **Fix**: Weighted filtered zone temperatures and unoccupied setpoints by BooleanToReal(uWinFil.y), divided by max(1, nGroZon - totOpeWin.y) to exclude open-window zones without division by zero, and corrected u1Win in the documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 216. `Buildings.Controls.OBC.ASHRAE.G36.ZoneGroups.OperationMode`

- **File**: [OperationMode.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/ZoneGroups/OperationMode.mo)
- **Summary**: Invalid summed operation mode integers, stuck setback/setup latches, 3-hour timer lockout, and off-by-one window alarm threshold
- **Issue**: OperationMode summed non-mutually-exclusive integer mode values across addInt through addInt5, producing out-of-range or colliding yOpeMod outputs such as 11 during simultaneous setback and freeze protection or 6 during simultaneous cool-down and warm-up. In addition, allCol and allHot triggered when all windows were open with zero cold or hot zones, Edge blocks on lat.clr and lat2.clr permanently locked setback and setup latches, missing falseHoldDuration=0 on truFalHol and truFalHol1 blocked warm-up and cool-down for 3 hours after initialization, and intGreThr1 used t=1 instead of t=0 for the open-window alarm.
- **Fix**: Replaced integer summation with a priority Switch chain for yOpeMod. Gated allCol and allHot with totColZon > 0 and totHotZon > 0, replaced Edge blocks on lat.clr and lat2.clr with Or blocks clearing on u1EndSetBac/u1EndSetUp or or8.y, added final falseHoldDuration=0 to truFalHol and truFalHol1, and changed intGreThr1 threshold from t=1 to t=0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 217. `Buildings.Controls.OBC.ASHRAE.G36.ZoneGroups.Validation.GroupStatus`

- **File**: [GroupStatus.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/ZoneGroups/Validation/GroupStatus.mo)
- **Summary**: Incorrect unoccupied pulse duration constants for tNexOcc in validation model
- **Issue**: Validation blocks con and con1 subtracted elapsed unoccupied time from 1800 s and 2100 s instead of the actual 1440 s unoccupied pulse duration, overpredicting tNexOcc[1] by 360 s and tNexOcc[3] by 660 s.
- **Fix**: Set final k = 1440 on both con and con1 to match the 1440 s unoccupied duration of zonOcc1 and zonOcc3.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 218. `Buildings.Controls.OBC.ASHRAE.G36.ZoneGroups.ZoneStatusDuplicator`

- **File**: [ZoneStatusDuplicator.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/ASHRAE/G36/ZoneGroups/ZoneStatusDuplicator.mo)
- **Summary**: Inverted Boolean polarity in y1Win connector description
- **Issue**: The public output y1Win replicates u1Win directly via BooleanVectorReplicator without negation, so true indicates a closed window and false indicates an open window. However, the description string of y1Win stated the inverted Boolean polarity where true indicates an open window.
- **Fix**: Updated the description string of y1Win to match the Boolean convention of u1Win and GroupStatus.u1Win, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 219. `Buildings.Controls.OBC.CDL.Discrete.FirstOrderHold`

- **File**: [FirstOrderHold.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Discrete/FirstOrderHold.mo)
- **Summary**: Broken firstTrigger detection for non-multiple start times and inaccurate documentation
- **Issue**: When the simulation start time is not an integer multiple of samplePeriod, t0 is strictly less than the start time and the first sample occurs at t0 + samplePeriod, causing firstTrigger = (time <= t0 + samplePeriod/2) to evaluate to false on the first sample and corrupting the initial slope c. In addition, the info documentation described linear extrapolation rather than linear interpolation delayed by one samplePeriod.
- **Fix**: Added a protected discrete Boolean variable hasSampled initialized with pre(hasSampled) = false so firstTrigger is true on the first sample event, initialized pre_uSample to u on firstTrigger, and updated the documentation and revision history.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 220. `Buildings.Controls.OBC.CDL.Integers.Sources.TimeTable`

- **File**: [TimeTable.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Integers/Sources/TimeTable.mo)
- **Summary**: Transposed table index in period assertion and periodic wrap-around error in getIndex
- **Issue**: The period assertion checked table[1, end] (first row, last data column, unscaled) instead of timeStamps[end] (last row, first column scaled by timeScale). In addition, getIndex computed mod(t, period) without subtracting t0 or wrapping values within tolerance of period back to zero, causing periodic wrap-around lookup errors near multiples of period.
- **Fix**: Replaced table[1, end] with timeStamps[end] in the period assertion, passed time - t0 to getIndex, bounded the lookup tolerance by 0.5*(period - x[end]), wrapped tS values near period to zero, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 221. `Buildings.Controls.OBC.CDL.Integers.Stage`

- **File**: [Stage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Integers/Stage.mo)
- **Summary**: Top-stage threshold lockup, spurious hold-timer resets, and asymmetric hysteresis comparison in Stage
- **Issue**: In the top stage y = n, upperThreshold was set to staThr[n] equal to lowerThreshold, causing permanent lockup at y = n when holdDuration = 0 and spurious hold-timer resets every holdDuration seconds when holdDuration > 0. In addition, checkUpper used staThr - h instead of staThr + h and lowerThreshold lacked bounds protection for non-default pre_y_start.
- **Fix**: Updated protected upperThreshold, lowerThreshold, checkUpper, and checkLower equations and initial equations so boundary stages cannot trigger spurious transitions while preserving the public connector contract, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 222. `Buildings.Controls.OBC.CDL.Logical.Proof`

- **File**: [Proof.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Logical/Proof.mo)
- **Summary**: Bypassed feedbackDelay and debounce checks, missing feedbackDelay clamp, and incomplete latch clearing in Proof
- **Issue**: Component cheDif used Logical.Or instead of Logical.And, which bypassed feedbackDelay after setpoint changes when u_m was previously stable and bypassed debounce on measurement glitches when u_s was steady. Furthermore, delChe1 and delChe2 omitted max(feedbackDelay, debounce) and delayOnInit = true, fault latches cleared only on edge(valEqu.y) and failed to clear opposite latches when transitioning from an unstable measurement to a locked fault, and the documentation swapped u_s and u_m in one paragraph.
- **Fix**: Changed cheDif to Logical.And, defined adjustedFeedbackDelay = max(feedbackDelay, debounce) with delayOnInit = true on delChe1 and delChe2, replaced samInpEdg with Logical.Or clear gates clrFal and clrTru for holTru and holTru1, and updated the documentation and revision notes.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 223. `Buildings.Controls.OBC.CDL.Logical.Timer`

- **File**: [Timer.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Logical/Timer.mo)
- **Summary**: Erroneous passed = true at initialization when u is false and t <= 0 in Timer
- **Issue**: In the initial equation, pre(passed) = (t <= 0) initialized passed to true whenever t <= 0 (including default t = 0) even when u was false at the start time, leaving passed = true while the timer was off at y = 0.
- **Fix**: Changed the initial equation for pre(passed) to u and (t <= 0), and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 224. `Buildings.Controls.OBC.CDL.Logical.TimerAccumulating`

- **File**: [TimerAccumulating.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Logical/TimerAccumulating.mo)
- **Summary**: Erroneous passed = true when u is false and non-standard pre(y) on continuous variable in TimerAccumulating
- **Issue**: Both the initial equation and the when reset branch set passed = (t <= 0) without checking u, causing passed to become true while u = false and y = 0 whenever t <= 0. In addition, elsewhen not u applied pre(y) to the continuous-time variable y instead of discrete-time variables.
- **Fix**: Updated pre(passed) in the initial equation and passed in the when reset branch to u and (t <= 0), replaced pre(y) with pre(yAcc) + time - pre(entryTime), and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 225. `Buildings.Controls.OBC.CDL.Logical.VariablePulse`

- **File**: [VariablePulse.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Logical/VariablePulse.mo)
- **Summary**: Bypassed deltaU deadband on pulse width and fixed-precision t_sta rounding dropouts in VariablePulse
- **Issue**: Component cycOut used raw continuous input u rather than the sampled input updated on deltaU events, allowing sub-deltaU changes from zero to start pulsing and generating continuous pulse-width variations. In addition, fixed 6-decimal rounding in Cycle.t_sta could round t_sta above time and cause false dropouts.
- **Fix**: Added discrete sampled width uSam inside Cycle updated on go events and initialized to u, removed fixed decimal rounding in t_sta, added boundary guards for zero and unit duty cycles, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 226. `Buildings.Controls.OBC.CDL.Psychrometrics.DewPoint_TDryBulPhi`

- **File**: [DewPoint_TDryBulPhi.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Psychrometrics/DewPoint_TDryBulPhi.mo)
- **Summary**: Logarithm singularity and lower-bound violation at zero relative humidity in DewPoint_TDryBulPhi
- **Issue**: Input phi allows values down to min = 0, at which p_w = 0 causes Modelica.Math.log(p_w/1000.0) to fail with a domain error and (p_w/1000.0)^0.1984 to have an unbounded derivative, while tiny positive p_w values drive the cubic correlation below TDewPoi.min = 100 K.
- **Fix**: Regularized p_w away from zero using Buildings.Utilities.Math.Functions.smoothMax with x2 = 0.1 Pa and deltaX = 0.05 Pa so TDewPoi remains smooth and above 100 K at phi = 0, and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 227. `Buildings.Controls.OBC.CDL.Psychrometrics.Validation.DewPoint_TDryBulPhi`

- **File**: [DewPoint_TDryBulPhi.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Psychrometrics/Validation/DewPoint_TDryBulPhi.mo)
- **Summary**: Relative humidity ramp exceeds 1.0 in Validation.DewPoint_TDryBulPhi
- **Issue**: The relative humidity ramp phi used offset = 0.001 and height = 1 over StopTime = 1.0, reaching phi = 1.001 > 1.0, violating dewBulPhi.phi(max = 1), and producing TDewPoi > TDryBul.
- **Fix**: Changed height of ramp phi from 1 to 0.999 so phi stays within [0.001, 1.0], and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 228. `Buildings.Controls.OBC.CDL.Psychrometrics.Validation.SpecificEnthalpy_TDryBulPhi`

- **File**: [SpecificEnthalpy_TDryBulPhi.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Psychrometrics/Validation/SpecificEnthalpy_TDryBulPhi.mo)
- **Summary**: Relative humidity ramp exceeds 1.0 in Validation.SpecificEnthalpy_TDryBulPhi
- **Issue**: The relative humidity ramp phi used offset = 0.001 and height = 1 over StopTime = 1.0, reaching phi = 1.001 > 1.0 and violating hBulPhi.phi(max = 1).
- **Fix**: Changed height of ramp phi from 1 to 0.999 so phi stays within [0.001, 1.0], and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 229. `Buildings.Controls.OBC.CDL.Psychrometrics.WetBulb_TDryBulPhi`

- **File**: [WetBulb_TDryBulPhi.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Psychrometrics/WetBulb_TDryBulPhi.mo)
- **Summary**: Inconsistent unit conversion factors in wet-bulb temperature correlation
- **Issue**: The correlation for wet-bulb temperature applied the unit conversion factor uniCon with unit 1/rad to the second group of arctangent terms instead of a factor with unit K/rad, which added a dimensionless quantity to TWetBul in Kelvin. In addition, TDryBul_degC with unit degC was added directly to dimensionless rh_per inside atan.
- **Fix**: Added protected constants uniConK with unit K/rad and uniConInvK with unit 1/K, set unit="1" on rh_per, multiplied TDryBul_degC by uniConInvK inside atan, and multiplied the second group of arctangent terms by uniConK.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 230. `Buildings.Controls.OBC.CDL.Reals.Derivative`

- **File**: [Derivative.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Reals/Derivative.mo)
- **Summary**: Unguarded time constant T in Derivative initial equation
- **Issue**: The equation section guards the time-constant input T via T_nonZero = max(T, 100*eps), whereas the initial equation initialized state x using the unguarded input T. When T was smaller than 100*eps at the start time, the initial output y did not equal y_start.
- **Fix**: Replaced T with T_nonZero in the initial equation for state x so that y equals y_start at initialization for all values of T.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 231. `Buildings.Controls.OBC.CDL.Reals.IntegratorWithReset`

- **File**: [IntegratorWithReset.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Reals/IntegratorWithReset.mo)
- **Summary**: Omitted gain k and incorrect reset lower bound in IntegratorWithReset documentation
- **Issue**: The integral formula in Documentation omitted the integrator gain k and stated that trigger resets y_start without advancing the lower integration limit t_0 to the reset instant.
- **Fix**: Updated the explicit integral formula in Documentation to include gain k and stated that a rising edge of trigger at t_r resets both t_0 = t_r and y(t_0) = y_reset_in.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 232. `Buildings.Controls.OBC.CDL.Reals.LimitSlewRate`

- **File**: [LimitSlewRate.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Reals/LimitSlewRate.mo)
- **Summary**: Wrong units and inverted scaling in default Td of LimitSlewRate
- **Issue**: Parameter Td has unit s, whereas raisingSlewRate has unit 1/s. Setting the default Td = raisingSlewRate*10 caused a unit mismatch, violated Td.min for very small slew rates, and scaled Td proportionally with raisingSlewRate so that larger slew rates slowed the output response instead of limiting the rate.
- **Fix**: Changed the default value of parameter Td from raisingSlewRate*10 to 0.001 s.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 233. `Buildings.Controls.OBC.CDL.Reals.MovingAverage`

- **File**: [MovingAverage.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Reals/MovingAverage.mo)
- **Summary**: Unscaled denominator regularization and formula mismatch in MovingAverage
- **Issue**: During the initial averaging window before time reaches tStart + delta, MovingAverage divided by time - tStart + 1E-3 with a fixed 1E-3 s regularization offset even though delta permits values down to 1E-5 s. For small delta, the unscaled 1E-3 s offset attenuated y and caused a step discontinuity at tStart + delta. Furthermore, Documentation stated t < delta and an offset of 10^-10.
- **Fix**: Defined protected final parameter eps_time = min(1E-3, 1E-4*delta) for the initial-window denominator and updated the formula in Documentation to match t - t_0 < delta and eps_time.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 234. `Buildings.Controls.OBC.CDL.Reals.PID`

- **File**: [PID.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Reals/PID.mo)
- **Summary**: Incorrect limiter, derivative approximation, and Ti tuning formulas in PID documentation
- **Issue**: The Documentation equations in PID wrote y instead of y_u inside the output limiter formula, omitted division by T_d in the derivative approximation formula, and recommended starting with Ti = 1/100 s instead of 100 s for 100 s oscillations.
- **Fix**: Updated Documentation to use y_u in the limiter equation, divide by T_d in the derivative approximation equation, and specify Ti = 100 s in the tuning guidance.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 235. `Buildings.Controls.OBC.CDL.Reals.PIDWithReset`

- **File**: [PIDWithReset.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Reals/PIDWithReset.mo)
- **Summary**: Incorrect limiter, derivative approximation, and Ti tuning formulas in PIDWithReset documentation
- **Issue**: The Documentation equations in PIDWithReset wrote y instead of y_u inside the output limiter formula, omitted division by T_d in the derivative approximation formula, and recommended starting with Ti = 1/100 s instead of 100 s for 100 s oscillations.
- **Fix**: Updated Documentation to use y_u in the limiter equation, divide by T_d in the derivative approximation equation, and specify Ti = 100 s in the tuning guidance.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 236. `Buildings.Controls.OBC.CDL.Reals.Ramp`

- **File**: [Ramp.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Reals/Ramp.mo)
- **Summary**: Wrong default Td units and bypassed startup ramp on simultaneous active and input steps in Ramp
- **Issue**: Parameter Td defaulted to raisingSlewRate*0.001, assigning a 1/s expression to a parameter with unit s and causing bound violations for small slew rates and sluggish response for large engineering-unit slew rates. In addition, executing reinit(y_internal, u) when active became true set y_internal to the post-step input u whenever active and u transitioned simultaneously, bypassing slew-rate limiting.
- **Fix**: Set default Td = 0.001 s, defined thr = (u - y_internal)/Td, removed reinit(y_internal, u), and let y_internal track u with time constant Td when active is false so simultaneous activation and input steps ramp smoothly from the prior value.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 237. `Buildings.Controls.OBC.CDL.Reals.Sources.CalendarTime`

- **File**: [CalendarTime.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Reals/Sources/CalendarTime.mo)
- **Summary**: Outdated lastYear bound and documented year range in CDL CalendarTime
- **Issue**: CalendarTime restricted Custom yearRef via lastYear = firstYear + 21 (2031) even though CDL.Types.ZeroTime and the wrapped Utilities.Time.CalendarTime support years up to 2050, and Documentation still stated a range of 2010 to 2020.
- **Fix**: Updated lastYear to firstYear + 40 (2050) and updated the supported year range in Documentation from 2020 to 2050.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 238. `Buildings.Controls.OBC.CDL.Reals.Validation.IntegratorWithReset`

- **File**: [IntegratorWithReset.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Reals/Validation/IntegratorWithReset.mo)
- **Summary**: Broken initial-reset and no-reset test setup in Validation.IntegratorWithReset
- **Issue**: In Validation.IntegratorWithReset, intWitRes1 set y_start = -2 equal to ramp.y(0) = -2 so the initial sample-trigger reset at t = 0 was indistinguishable from no reset, and intDef.trigger was connected to sampleTrigger.y so operation without reset was never tested.
- **Fix**: Set intWitRes1.y_start = 5 distinct from ramp.offset = -2, connected intDef.trigger to a constant false Boolean source noTri, and updated Documentation to reference y_reset_in(0).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 239. `Buildings.Controls.OBC.CDL.Reals.Validation.PIDInitialState`

- **File**: [PIDInitialState.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Reals/Validation/PIDInitialState.mo)
- **Summary**: Outdated derivative initialization formula in Validation.PIDInitialState documentation
- **Issue**: Documentation in Validation.PIDInitialState referenced removed parameters xd_start = -0.5 and wd = 0 and stated that the derivative input is u = -0.5, whereas CDL.Reals.PID uses yd_start = 0 and feeds u = u_s - u_m = 0.25 with x(t_0) = 0.25.
- **Fix**: Updated Documentation to describe initialization with default yd_start = 0, derivative input u = 0.25, and initial state x(t_0) = 0.25.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 240. `Buildings.Controls.OBC.CDL.Reals.Validation.Ramp`

- **File**: [Ramp.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Reals/Validation/Ramp.mo)
- **Summary**: Pulse timing mismatch preventing upward ramp test in Validation.Ramp
- **Issue**: In Validation.Ramp, booPul2 turned ramUpDow.active false on [0.8, 2.0) s while pul1 stepped upward at t = 1.5 s, causing ramUpDow.y to jump instantaneously instead of testing upward slew-rate limiting.
- **Fix**: Changed booPul2 to shift = 1 and width = 0.4 so ramUpDow.active is true across the rising edge and part of the falling edge of pul1, validating upward ramping, downward ramping, and deactivation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 241. `Buildings.Controls.OBC.CDL.Utilities.SunRiseSet`

- **File**: [SunRiseSet.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/CDL/Utilities/SunRiseSet.mo)
- **Summary**: Solar day indexing, polar transition, and cross-midnight event lockup bugs in SunRiseSet
- **Issue**: computeSunRise and computeSunSet compared candidate timestamps against fixed staTim instead of current simulation time t, indexed days by civil midnight rather than solar day when timCor shifted sunrise before 00:00 or sunset after 24:00, and sampled solar declination at t + iDay*86400 preserving arbitrary time-of-day. These defects caused StartTime-dependent polar dates, inverted sunUp across polar night or midnight sun, skipped sunsets, and permanently locked when events.
- **Fix**: Evaluated solar declination at local solar midnight and local solar noon with event-time refinement for each candidate solar day, enforced strict future-time filtering via tMin in computeSunRise and computeSunSet, removed the ad-hoc -86400 initialization offset, and removed unused variables with wrong units.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 242. `Buildings.Controls.OBC.UnitConversions.From_hp`

- **File**: [From_hp.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/UnitConversions/From_hp.mo)
- **Summary**: Horsepower-to-watt conversion factor off by a factor of 1000
- **Issue**: The block converts power from mechanical horsepower to watt, with output y having unit W. However, the protected multiplier k was set to 0.7457, which is the conversion factor from horsepower to kilowatt. This made the output power too small by a factor of 1000.
- **Fix**: Changed the protected conversion constant k from 0.7457 to 745.7 and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 243. `Buildings.Controls.OBC.UnitConversions.From_quad`

- **File**: [From_quad.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/UnitConversions/From_quad.mo)
- **Summary**: Typo in quad-to-joule conversion multiplier
- **Issue**: One quad equals 1e15 Btu, and From_Btu uses 1055.056 J/Btu, which yields 1055.056e15 J/quad. However, From_quad set the protected multiplier k to 1055.56e15 due to a missing zero after the decimal point.
- **Fix**: Changed the protected conversion constant k from 1055.56e15 to 1055.056e15 and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 244. `Buildings.Controls.OBC.UnitConversions.To_hp`

- **File**: [To_hp.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/UnitConversions/To_hp.mo)
- **Summary**: Watt-to-horsepower conversion factor off by a factor of 1000
- **Issue**: The block converts power from watt to mechanical horsepower, with input u having unit W. However, the protected multiplier k was set to 1./0.7457 instead of 1./745.7. This made the converted output too large by a factor of 1000.
- **Fix**: Changed the protected conversion constant k from 1./0.7457 to 1./745.7 and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 245. `Buildings.Controls.OBC.UnitConversions.To_quad`

- **File**: [To_quad.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/UnitConversions/To_quad.mo)
- **Summary**: Typo in joule-to-quad conversion multiplier
- **Issue**: One quad equals 1055.056e15 J, so converting joules to quads requires multiplying by 1./1055.056e15. However, To_quad set the protected multiplier k to 1./1055.56e15 due to a missing zero after the decimal point.
- **Fix**: Changed the protected conversion constant k from 1./1055.56e15 to 1./1055.056e15 and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 246. `Buildings.Controls.OBC.UnitConversions.Validation.From_hp`

- **File**: [From_hp.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/UnitConversions/Validation/From_hp.mo)
- **Summary**: Validation outputs in From_hp off by a factor of 1000
- **Issue**: The validation model computed expected watt outputs kout and kout1 for 10 hp and 45 hp using the kilowatt factor 0.7457 instead of 745.7 W/hp. This masked the 1000-fold conversion error in From_hp.
- **Fix**: Updated protected parameters kout to 10.*745.7 and kout1 to 45.*745.7 and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 247. `Buildings.Controls.OBC.UnitConversions.Validation.From_quad`

- **File**: [From_quad.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/UnitConversions/Validation/From_quad.mo)
- **Summary**: Typo in expected joule outputs of From_quad validation model
- **Issue**: The validation model computed expected joule outputs kout and kout1 using the mistyped constant 1055.56e15 instead of 1055.056e15 J/quad. This masked the multiplier typo in From_quad.
- **Fix**: Updated protected parameters kout to 1.*1055.056e15 and kout1 to 2.*1055.056e15 and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 248. `Buildings.Controls.OBC.UnitConversions.Validation.To_hp`

- **File**: [To_hp.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/UnitConversions/Validation/To_hp.mo)
- **Summary**: Validation inputs in To_hp off by a factor of 1000
- **Issue**: The validation model specified watt inputs kin and kin1 corresponding to 10 hp and 45 hp using 0.7457 instead of 745.7 W/hp. This masked the 1000-fold conversion error in To_hp.
- **Fix**: Updated protected parameters kin to 10.*745.7 and kin1 to 45.*745.7 and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 249. `Buildings.Controls.OBC.UnitConversions.Validation.To_quad`

- **File**: [To_quad.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/UnitConversions/Validation/To_quad.mo)
- **Summary**: Typo in validation inputs of To_quad validation model
- **Issue**: The validation model specified joule inputs kin and kin1 using the mistyped constant 1055.56e15 instead of 1055.056e15 J/quad. This masked the multiplier typo in To_quad.
- **Fix**: Updated protected parameters kin to 1.*1055.056e15 and kin1 to 2.*1055.056e15 and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 250. `Buildings.Controls.OBC.Utilities.BaseClasses.OptimalStartCalculation`

- **File**: [OptimalStartCalculation.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/Utilities/BaseClasses/OptimalStartCalculation.mo)
- **Summary**: Ignored uHigh startup threshold, stale slope sampling, and missing tOptMax cutoff in OptimalStartCalculation
- **Issue**: First, reqStaUp used threshold t = 0 instead of uHigh, which started the HVAC system when 0 < TDif <= uHigh while hys held lat cleared, and midnight sampling via samTri and triAve then divided today's TDif by stale duration data. Second, lat and timRea lacked the documented tOptMax cutoff, so an unreached setpoint left lat permanently latched true and caused sub1.y <= 0 to be clamped to 120 s instead of tOptMax.
- **Fix**: Set reqStaUp threshold t to uHigh, triggered samTemSloAve on falEdg.y when a startup measurement cycle completes, added timer timCut with Pre and Or to clear lat after tOptMax, bounded sub1.y from above by maxStaTim.y via Min block timReaMax, and extended truHol hold duration to cover 2*tOptMax + 3600.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 251. `Buildings.Controls.OBC.Utilities.PIDWithAutotuning.AutoTuner.AMIGO.BaseClasses.PIDGain`

- **File**: [PIDGain.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/Utilities/PIDWithAutotuning/AutoTuner/AMIGO/BaseClasses/PIDGain.mo)
- **Summary**: Addition written instead of multiplication in PIDGain documentation formula
- **Issue**: The documentation formula wrote k = 1/k_p + (0.2 + 0.45 T/L) with a plus sign instead of multiplication. That expression is dimensionally inhomogeneous and contradicts both the block equations and the AMIGO PID tuning formula.
- **Fix**: Replaced the plus sign with multiplication in the HTML equation for k in Documentation and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 252. `Buildings.Controls.OBC.Utilities.PIDWithAutotuning.FirstOrderAMIGO`

- **File**: [FirstOrderAMIGO.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/Utilities/PIDWithAutotuning/FirstOrderAMIGO.mo)
- **Summary**: Unpropagated y_reset, missing yMax - yMin gain scaling, and unlatched triTun wiring in FirstOrderAMIGO
- **Issue**: First, public parameter y_reset was not propagated to con, which hardcoded final y_reset = xi_start. Second, the relay output is scaled by yMax - yMin whereas conProMod identifies kp using normalized [0, 1] relay amplitudes, so connecting PIPar.k and PIDPar.k directly to samk.u made the tuned loop gain off by 1/(yMax - yMin). Third, raw input triTun instead of latched status inTunPro.y was connected to rel.trigger, resPro.trigger, sam_u_s.trigger, and nand1.u2, which froze the relay on pulse triggers and misdetected setpoint changes.
- **Fix**: Propagated y_reset to con, multiplied PIPar.k and PIDPar.k by yMax - yMin via MultiplyByParameter gaiK before samk.u, connected inTunPro.y to rel.trigger, resPro.trigger, and sam_u_s.trigger, and connected inTunPro.y through Pre block preInTun to nand1.u2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 253. `Buildings.Controls.OBC.Utilities.PIDWithAutotuning.Relay.BaseClasses.TuningMonitor`

- **File**: [TuningMonitor.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/Utilities/PIDWithAutotuning/Relay/BaseClasses/TuningMonitor.mo)
- **Summary**: Time-squared dimensional mismatch and false triEnd pulse after aborted tuning in TuningMonitor
- **Issue**: Block mul multiplied addtOntOff.y in s by tMin.y in s to produce a signal in s2 that was compared against tolerance eps = 1E-5 s via unit-overridden Greater blocks. In addition, TriggeredSampler samAddtOntOff was not reset or gated when tOn and tOff reset to 0 after an aborted tuning, immediately firing a false triEnd pulse when re-tuning started.
- **Fix**: Sampled tOn and tOff separately on greThr1.y, compared their absolute changes |tOn - samtOn.y| and |tOff - samtOff.y| directly against eps in units of seconds, and gated tCha.y with greThr1.y via And block bothPosAndCha before edgTunEnd.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 254. `Buildings.Controls.OBC.Utilities.PIDWithAutotuning.Relay.Controller`

- **File**: [Controller.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/Utilities/PIDWithAutotuning/Relay/Controller.mo)
- **Summary**: Lower bound on relay output level yLow rejects valid zero value
- **Issue**: Parameter yLow in Relay.Controller was declared with final min=1E-6, whereas yLow represents the raw lower relay output level. In FirstOrderAMIGO, yLow has min=0 and all four autotuning validation models pass yLow=0, which violated rel.yLow.min.
- **Fix**: Changed the lower bound attribute on parameter yLow from final min=1E-6 to final min=0 and added a revision note.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 255. `Buildings.Controls.OBC.Utilities.PIDWithAutotuning.SystemIdentification.FirstOrderTimeDelay.BaseClasses.Gain`

- **File**: [Gain.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/Utilities/PIDWithAutotuning/SystemIdentification/FirstOrderTimeDelay/BaseClasses/Gain.mo)
- **Summary**: One-sided offset on signed integral Iu fails to prevent division by zero and biases gain
- **Issue**: Block Gain added a constant positive offset of 1E-3 to the signed relay input integral Iu = tOn*yHig - tOff*yLow before dividing Iy by Iu. Because Iu takes negative values when tOff*yLow exceeds tOn*yHig, adding 1E-3 shifted the division-by-zero singularity to Iu = -1E-3 and introduced bias for small magnitudes of Iu.
- **Fix**: Replaced the AddParameter offset block with a sign-preserving magnitude guard using CDL LessThreshold, Max, Min, and Switch blocks with tolerance eps=1E-6.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 256. `Buildings.Controls.OBC.Utilities.PIDWithAutotuning.SystemIdentification.FirstOrderTimeDelay.BaseClasses.TimeConstantDelay`

- **File**: [TimeConstantDelay.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/Utilities/PIDWithAutotuning/SystemIdentification/FirstOrderTimeDelay/BaseClasses/TimeConstantDelay.mo)
- **Summary**: Documentation formula for time constant T subtracts y_hig instead of y_low
- **Issue**: The documentation equation for the time constant T subtracted y_hig instead of y_low in the numerator inside the natural logarithm, contradicting both the analytical asymmetric relay limit-cycle solution and the block implementation.
- **Fix**: Replaced -y_hig with -y_low in the numerator of the documentation formula for T.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 257. `Buildings.Controls.OBC.Utilities.PIDWithAutotuning.SystemIdentification.FirstOrderTimeDelay.BaseClasses.TimeConstantDelay`

- **File**: [TimeConstantDelay.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/Utilities/PIDWithAutotuning/SystemIdentification/FirstOrderTimeDelay/BaseClasses/TimeConstantDelay.mo)
- **Summary**: Unguarded divisions by zero, negative time parameters, and edge-latched failure flag in TimeConstantDelay
- **Issue**: TimeConstantDelay divided by unguarded |k| in div1, divided by unguarded yHig - deaBan/|k| in div2, and clamped the logarithm argument to 1E-6 instead of above 1, causing division by zero at div2.y = 1 and negative T and L outputs when div2.y < 1 or rat < 0. In addition, triFai used an Edge block and checked only min(div2.y, rat) < -1E-6, missing invalid positive logarithm arguments below 1 and masking repeated or initial tuning failures.
- **Fix**: Guarded |k| and sub1.y away from zero, bounded the logarithm input to at least 1 + eps, ensured non-negative L via max(rat, eps), and computed triFai statelessly from all four validity conditions (|k| > eps, sub1.y > eps, div2.y > 1 + eps, and rat > eps).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 258. `Buildings.Controls.OBC.Utilities.PIDWithAutotuning.SystemIdentification.FirstOrderTimeDelay.ControlProcessModel`

- **File**: [ControlProcessModel.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/Utilities/PIDWithAutotuning/SystemIdentification/FirstOrderTimeDelay/ControlProcessModel.mo)
- **Summary**: Unguarded division by zero at tau = 1 and ungated autotuning failure warning in ControlProcessModel
- **Issue**: ControlProcessModel divided samTau.y by 1 - samTau.y without guarding against tau approaching or reaching 1, which caused division by zero at tau = 1 and exponential overflow in TimeConstantDelay near tau = 1. In addition, assTunFai was not gated by triEnd, allowing pre-tuning sampler start values to trigger false failure warnings at initialization.
- **Fix**: Bounded 1 - samTau.y from below by eps=2E-3 and samTau.y from above by 1 before division, required 1 - samTau.y > eps for valid tuning completion tunSta, and gated assTunFai with triEnd using Logical.Nand.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 259. `Buildings.Controls.OBC.Utilities.PIDWithAutotuning.Validation.DirectActingPIDWithFirstOrderAMIGO` (**Doubt**)

- **File**: [DirectActingPIDWithFirstOrderAMIGO.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/Utilities/PIDWithAutotuning/Validation/DirectActingPIDWithFirstOrderAMIGO.mo)
- **Summary**: Direct-acting PID validation model sets yRef = 0.8 instead of steady-state output 0.2
- **Issue**: In DirectActingPIDWithFirstOrderAMIGO, the controlled plant has steady-state relation u_m = 1 - y and setpoint 0.8, which requires a steady-state actuator output of y_ss = 0.2. Component PIDWitTun set yRef = 0.8 instead of 0.2, inverting the relative relay step amplitudes yHig - yRef and yRef - yLow.
- **Fix**: Updated parameter yRef on PIDWitTun from 0.8 to 0.2 to match the steady-state operating point of the direct-acting plant.
- **Verification**: **Doubt**. With yRef = 0.2, the identified process gain in Gain.mo is negative unless Buildings.Controls.OBC.Utilities.PIDWithAutotuning.FirstOrderAMIGO (assigned to slice Controls_fix_14) also inverts rel.yDif when reverseActing = false before passing it to conProMod.u.

## 260. `Buildings.Controls.OBC.Utilities.PIDWithAutotuning.Validation.DirectActingPIWithFirstOrderAMIGO` (**Doubt**)

- **File**: [DirectActingPIWithFirstOrderAMIGO.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/Utilities/PIDWithAutotuning/Validation/DirectActingPIWithFirstOrderAMIGO.mo)
- **Summary**: Baseline PI controller configured as PID and wrong reference output yRef in DirectActingPIWithFirstOrderAMIGO
- **Issue**: In DirectActingPIWithFirstOrderAMIGO, the baseline controller PI was configured with SimpleController.PID instead of SimpleController.PI, and PIWitTun set yRef = 0.8 instead of the steady-state direct-acting plant output 0.2.
- **Fix**: Changed PI.controllerType to Buildings.Controls.OBC.CDL.Types.SimpleController.PI and updated PIWitTun.yRef from 0.8 to 0.2.
- **Verification**: **Doubt**. Setting PIWitTun.yRef = 0.2 relies on the companion fix in Buildings.Controls.OBC.Utilities.PIDWithAutotuning.FirstOrderAMIGO (assigned to slice Controls_fix_14) that inverts rel.yDif when reverseActing = false so conProMod.k is positive.

## 261. `Buildings.Controls.OBC.Utilities.PIDWithAutotuning.PIDWithInputGains`

- **File**: [PIDWithInputGains.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/Utilities/PIDWithInputGains.mo)
- **Summary**: Documentation equations for output limiter and derivative approximation are incorrect in PIDWithInputGains
- **Issue**: The documentation of PIDWithInputGains wrote y instead of the unlimited control signal y_u inside the output limiter equation and omitted division by T_d in the derivative approximation formula for d/dt e(t).
- **Fix**: Updated the limiter equation to use y_u and included division by T_d in the derivative approximation equation in Documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 262. `Buildings.Controls.OBC.Utilities.SetPoints.SupplyReturnTemperatureReset`

- **File**: [SupplyReturnTemperatureReset.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/OBC/Utilities/SetPoints/SupplyReturnTemperatureReset.mo)
- **Summary**: Temperature differences qRelDen.y and qRelNum.y declared as ThermodynamicTemperature
- **Issue**: Protected Subtract blocks qRelDen and qRelNum compute temperature differences between two thermodynamic temperatures, but their outputs y were declared with quantity ThermodynamicTemperature and displayUnit degC instead of TemperatureDifference in K.
- **Fix**: Changed y on qRelDen and qRelNum to final quantity="TemperatureDifference" and final unit="K".
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 263. `Buildings.Controls.Predictors.BaseClasses.weatherRegression`

- **File**: [weatherRegression.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/Predictors/BaseClasses/weatherRegression.mo)
- **Summary**: Unscaled eps threshold on temperature sum-of-squares den in weatherRegression
- **Issue**: Function weatherRegression guarded the least-squares denominator den (in K^2) against unscaled Modelica.Constants.eps (2.22e-16). Under constant or near-constant outdoor temperatures, ODE integration and floating-point rounding noise in sampled interval temperatures exceed eps and cause severe amplification of regression slope b.
- **Fix**: Introduced constant dTMin = 0.01 K and required den > k*dTMin^2 before computing a non-zero weather regression slope b.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 264. `Buildings.Controls.Predictors.ElectricalLoad`

- **File**: [ElectricalLoad.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/Predictors/ElectricalLoad.mo)
- **Summary**: Day-of adjustment corrupts adj on event days and across midnight day-type transitions
- **Issue**: When use_dayOfAdj = true, ElectricalLoad stored PPreHis at the start of an event day and continued recomputing adj across unrecorded event intervals, mixing today's baseline prediction with a prior day's actual load and overwriting the pre-event adjustment factor. In addition, indexing PPreHis and P by today's _typeOfDay[1] read days-old data instead of the preceding evening's data whenever the lookback window crossed midnight between different day types.
- **Fix**: Replaced day-type-indexed PPreHis lookup with a chronological ring buffer storing matched actual and unadjusted predicted interval powers on non-event intervals, and held adj = pre(adj) during event days until midnight.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 265. `Buildings.Controls.Predictors.ElectricalLoad`

- **File**: [ElectricalLoad.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/Predictors/ElectricalLoad.mo)
- **Summary**: Documentation inverts storeHistory Boolean polarity and misnames adjustment limit parameters
- **Issue**: The documentation of ElectricalLoad stated that setting storeHistory = true stops baseline history storage on event days (inverting the actual false polarity) and referred to parameters minAdjFac and maxAdjFac as adjFacMin and adjFacMax.
- **Fix**: Updated Documentation to state that storeHistory = false excludes intervals for the remainder of the day from baseline history and corrected the parameter names to minAdjFac and maxAdjFac.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 266. `Buildings.Controls.Predictors.ElectricalLoad`

- **File**: [ElectricalLoad.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/Predictors/ElectricalLoad.mo)
- **Summary**: Function isMidNight fails for negative simulation times and floating-point rounding below midnight
- **Issue**: Protected function isMidNight used rem(t, 86400.0) < 1, which evaluates to true at every non-positive time t <= 0 (causing array out-of-bounds errors in getTypeOfDays and broken event-day latching for negative start times) and misses midnight when floating-point rounding produces values slightly below a multiple of 86400.
- **Fix**: Reimplemented isMidNight using mod(t, 86400.0) and distance to the nearest day boundary min(tMod, 86400.0 - tMod) < min(1.0, 0.5*dt).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 267. `Buildings.Controls.SetPoints.OccupancySchedule`

- **File**: [OccupancySchedule.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/SetPoints/OccupancySchedule.mo)
- **Summary**: OccupancySchedule inverts occupied and miscomputes look-ahead times when schedule spans 0 to period
- **Issue**: When occupancy[1] == 0 and occupancy[nRow] == period (both permitted by the parameter assertions), tOcc and tNonOcc became equal during the final interval of each period, inverting occupied (tNonOcc < tOcc) and miscomputing look-ahead times across the period boundary where the switches at period and 0 cancel.
- **Fix**: Updated getOutput to handle schedules with occupancy[1] == 0 and occupancy[nRow] == period for both nRow == 2 (constant occupancy state) and nRow >= 4 (canceling the coincident boundary switches and using interior switches occupancy[2:nRow-1] with inverted initial state).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 268. `Buildings.Controls.SetPoints.SupplyReturnTemperatureReset`

- **File**: [SupplyReturnTemperatureReset.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Controls/SetPoints/SupplyReturnTemperatureReset.mo)
- **Summary**: Unregularized fractional power qRel^(1/m) has singular derivative at zero load in SupplyReturnTemperatureReset
- **Issue**: SupplyReturnTemperatureReset evaluated the unregularized fractional power qRel^(1/m), whose derivative diverges at qRel = 0 whenever m > 1 (including default m = 1.3), causing division by zero if TSup or TRet is differentiated or enters a Jacobian at zero load. It also lacked guards for m <= 0 and zero nominal temperature difference.
- **Fix**: Added min=Modelica.Constants.small on m, added initial assertions for m > 0 and non-zero nominal temperature difference, and regularized qRel^(1/m) on 0 <= qRel <= 0.01 for m > 1 with a monotone C^2 cubic polynomial using smooth(2, ...).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

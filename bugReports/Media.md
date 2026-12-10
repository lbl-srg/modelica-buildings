# Physics and Mathematics Bug Report for `Buildings.Media`

This report documents 19 physics, mathematics, dimensional, and control issues identified and corrected across 13 Modelica files in `Buildings.Media`. Independent verification was performed using separate LLM models (`pro` and `flash`) alongside OpenModelica `checkModel` validation.

## 1. `Buildings.Media.Air.specificHelmholtzEnergy`

- **File**: [Air.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Air.mo)
- **Summary**: Inconsistent p*v term in Air.specificHelmholtzEnergy
- **Issue**: The function specificHelmholtzEnergy subtracted gasConstant(state)*state.T instead of pStp/dStp. Because Buildings.Media.Air defines internal energy as u = h - pStp/dStp, this expression violated the thermodynamic identity f = u - T*s whenever R_s*T differed from pStp/dStp.
- **Fix**: Updated specificHelmholtzEnergy to compute specificInternalEnergy(state) - state.T*specificEntropy(state).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 2. `Buildings.Media.Air.setState_psX`

- **File**: [Air.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Air.mo)
- **Summary**: Missing pressure ratio in Air.setState_psX
- **Issue**: The function setState_psX omitted the pressure ratio factor p/reference_p inside the logarithm and hardcoded 273.15 instead of reference_T. As a result, setState_psX was not the inverse of specificEntropy when p differed from reference_p, and isentropicEnthalpy did not depend on downstream pressure.
- **Fix**: Included the factor p/reference_p inside Modelica.Math.log and replaced 273.15 with reference_T in setState_psX so that it symbolically inverts specificEntropy.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 3. `Buildings.Media.Air.isothermalCompressibility`

- **File**: [Air.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Air.mo)
- **Summary**: Negative sign in Air.isothermalCompressibility
- **Issue**: The function isothermalCompressibility returned -1/state.p in the algorithm and stated -1/p in the documentation. Because specific volume is proportional to 1/p in Buildings.Media.Air, its pressure derivative is negative and the isothermal compressibility kappa_T = -(1/v)*(dv/dp)_T equals +1/p.
- **Fix**: Changed kappa from -1/state.p to 1/state.p in the algorithm and updated the corresponding equation in the documentation to 1/p.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 4. `Buildings.Media.Air.isobaricExpansionCoefficient`

- **File**: [Air.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Air.mo)
- **Summary**: Sign error in documentation of Air.isobaricExpansionCoefficient
- **Issue**: The documentation of isobaricExpansionCoefficient stated beta_p = -(1/v)*(dv/dT)_p = 0 with an erroneous leading minus sign on the specific-volume derivative.
- **Fix**: Removed the erroneous minus sign in the documentation equation of isobaricExpansionCoefficient so that it reads beta_p = (1/v)*(dv/dT)_p = 0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 5. `Buildings.Media.Antifreeze.Functions.EthyleneGlycolWater.volumeToMassFraction`

- **File**: [EthyleneGlycolWater.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Antifreeze/Functions/EthyleneGlycolWater.mo)
- **Summary**: Overly restrictive output bound in EthyleneGlycolWater.volumeToMassFraction
- **Issue**: The function volumeToMassFraction allowed input volume fraction phi up to 1 while constraining output mass fraction y to max=X_a_max (0.6). Because ethylene glycol is denser than water, valid inputs phi above approximately 0.574 produced y values above 0.6 and violated the upper bound attribute.
- **Fix**: Removed the min=X_a_min and max=X_a_max modifiers on output y so that it uses the standard MassFraction bounds from 0 to 1 matching input phi.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 6. `Buildings.Media.Conversions.FlowResistanceFlowWork.flowWork_equalHeatFlowRate`

- **File**: [FlowResistanceFlowWork.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Conversions/FlowResistanceFlowWork.mo)
- **Summary**: Wrong density factor in documentation of flowWork_equalHeatFlowRate
- **Issue**: The documentation of flowWork_equalHeatFlowRate wrote the flow work equation as W = V_dot * dp / rho, which divides by density twice, has incorrect physical dimensions, and contradicts the implementation.
- **Fix**: Updated the flow work equation in the documentation of flowWork_equalHeatFlowRate to W_dot = V_dot * dp = m_dot * dp / rho.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 7. `Buildings.Media.Conversions.Validation.PressureDrop_massFlowRate`

- **File**: [PressureDrop_massFlowRate.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Conversions/Validation/PressureDrop_massFlowRate.mo)
- **Summary**: Unit inconsistency in Validation.PressureDrop_massFlowRate
- **Issue**: The dimensionless variables ratio_m_flow and ratio_V_flow were assigned 0.5 + time, which adds a dimensionless number to time in seconds and causes unit inconsistency diagnostics.
- **Fix**: Added a protected unit conversion constant conv = 1 with unit 1/s and updated the bindings of ratio_m_flow and ratio_V_flow to 0.5 + conv*time.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 8. `Buildings.Media.Refrigerants.R410A.dSpecificVolumeVap_pT`

- **File**: [dSpecificVolumeVap_pT.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Refrigerants/R410A/dSpecificVolumeVap_pT.mo)
- **Summary**: Wrong sign on temperature derivative in R410A.dSpecificVolumeVap_pT
- **Issue**: The Jacobian function dSpecificVolumeVap_pT computed dv := dp/dpdv + dT*(dpdT/dpdv) instead of subtracting the temperature term. Differentiating p(T, v) = p gives (dp/dT)_v * dT + (dp/dv)_T * dv = dp, so dv = (dp - dT*dpdT)/dpdv. The wrong sign produced a negative thermal expansion derivative dv/dT for R410A vapor.
- **Fix**: Replaced dv := dp/dpdv + dT*(dpdT/dpdv) with dv := (dp - dT*dpdT)/dpdv.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 9. `Buildings.Media.Refrigerants.R410A.enthalpySatLiq_T`

- **File**: [enthalpySatLiq_T.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Refrigerants/R410A/enthalpySatLiq_T.mo)
- **Summary**: Negative smoothMax undershoot in R410A.enthalpySatLiq_T
- **Issue**: The function enthalpySatLiq_T evaluated smoothMax(1 - T/TCri, 1e-4, 5e-3)^(1/3). Because deltaX = 5e-3 was 50 times larger than the lower bound 1e-4, the cubic polynomial in regStep undershot zero and became negative for temperatures slightly above TCri, causing a domain error in the fractional power.
- **Fix**: Reduced the transition width deltaX in smoothMax from 5e-3 to 5e-5 so that the argument of the cube root remains positive for all temperatures.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 10. `Buildings.Media.Refrigerants.R410A.enthalpySatVap_T`

- **File**: [enthalpySatVap_T.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Refrigerants/R410A/enthalpySatVap_T.mo)
- **Summary**: Negative smoothMax undershoot in R410A.enthalpySatVap_T
- **Issue**: The function enthalpySatVap_T evaluated smoothMax(1 - T/TCri, 1e-4, 5e-3)^(1/3). Because deltaX = 5e-3 was 50 times larger than the lower bound 1e-4, the cubic polynomial in regStep undershot zero and became negative for temperatures slightly above TCri, causing a domain error in the fractional power.
- **Fix**: Reduced the transition width deltaX in smoothMax from 5e-3 to 5e-5 so that the argument of the cube root remains positive for all temperatures.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 11. `Buildings.Media.Refrigerants.R410A.specificIsochoricHeatCapacityVap_Tv`

- **File**: [specificIsochoricHeatCapacityVap_Tv.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Refrigerants/R410A/specificIsochoricHeatCapacityVap_Tv.mo)
- **Summary**: Missing specific volume regularization in R410A.specificIsochoricHeatCapacityVap_Tv
- **Issue**: Unlike the sibling Martin-Hou functions pressureVap_Tv, dPressureVap_dSpecificVolume_Tv, and dPressureVap_dTemperature_Tv, the function specificIsochoricHeatCapacityVap_Tv divided directly by (v - b)^i without regularizing v above b, risking division by zero at v = b and inconsistency near the covolume limit.
- **Fix**: Added smoothed specific volume v_abs := Buildings.Utilities.Math.Functions.smoothMax(v, 1.01*b, 0.01*b) and replaced (v - b)^i with (v_abs - b)^i.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 12. `Buildings.Media.Refrigerants.Validation.R410A_dSpecificVolumeVap_pT`

- **File**: [R410A_dSpecificVolumeVap_pT.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Refrigerants/Validation/R410A_dSpecificVolumeVap_pT.mo)
- **Summary**: Unused finite-difference increments in Validation.R410A_dSpecificVolumeVap_pT
- **Issue**: The validation model computed finite-difference increments dv_p_num and dv_T_num, but assigned dvdp_num = dv_p / dp and dvdT_num = dv_T / dT using the analytical increments dv_p and dv_T. This copy-paste error masked the sign error in dSpecificVolumeVap_pT.
- **Fix**: Updated dvdp_num and dvdT_num to divide the finite-difference increments dv_p_num and dv_T_num by dp and dT.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 13. `Buildings.Media.Specialized.Air.PerfectGas.saturationPressure`

- **File**: [PerfectGas.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Specialized/Air/PerfectGas.mo)
- **Summary**: Overstated smoothOrder in PerfectGas.saturationPressure
- **Issue**: The function saturationPressure in PerfectGas declared smoothOrder=5 while blending liquid and ice saturation pressures via regStep, which is only once continuously differentiable.
- **Fix**: Changed smoothOrder from 5 to 1 in PerfectGas.saturationPressure to match the C1 continuity of regStep.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 14. `Buildings.Media.Specialized.Water.ConstantProperties_pT` (**Doubt**)

- **File**: [package.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Specialized/Water/ConstantProperties_pT/package.mo)
- **Summary**: Missing liquid-phase temperature bounds on T_nominal in ConstantProperties_pT
- **Issue**: The constant T_nominal lacked liquid-phase min and max bounds relative to T_min and T_max_nominal = tsat(p_nominal). Setting T_nominal above tsat(p_nominal), such as 100 degC at default atmospheric pressure where tsat is 99.974 degC, caused IF97_Utilities functions to evaluate superheated steam properties for liquid water.
- **Fix**: Added min=T_min and max=T_max_nominal bounds to T_nominal and documented the valid nominal temperature range.
- **Verification**: **Doubt**. Because ConstantProperties_pT is a directory package whose package.order file is outside the allowed edit list, bounds are enforced via min and max attributes on T_nominal rather than adding a new helper function or BaseProperties class.

## 15. `Buildings.Media.Specialized.Water.TemperatureDependentDensity`

- **File**: [TemperatureDependentDensity.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Specialized/Water/TemperatureDependentDensity.mo)
- **Summary**: Incorrect smoothness annotations in TemperatureDependentDensity
- **Issue**: In TemperatureDependentDensity, density_derT_p is piecewise constant and quadratic with discontinuous second derivatives of density at 278.15 K and 373.15 K, yet it declared smoothOrder=1 without a smooth(0, ...) wrapper. In addition, specificInternalEnergy declared smoothOrder=5 even though it divides by density(state), which is only C1 continuous.
- **Fix**: Wrapped the piecewise expression in density_derT_p with smooth(0, ...), changed smoothOrder of density_derT_p to 0, and changed smoothOrder of specificInternalEnergy to 1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 16. `Buildings.Media.Specialized.Water.TemperatureDependentDensity.isobaricExpansionCoefficient`

- **File**: [TemperatureDependentDensity.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Specialized/Water/TemperatureDependentDensity.mo)
- **Summary**: Sign error in documentation of TemperatureDependentDensity.isobaricExpansionCoefficient
- **Issue**: The documentation of isobaricExpansionCoefficient in TemperatureDependentDensity wrote beta_p = -(1/v)*(dv/dT)_p with an erroneous minus sign that contradicted thermodynamic definitions and the implementation.
- **Fix**: Removed the erroneous minus sign in the documentation formula so that it reads beta_p = (1/v)*(dv/dT)_p.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 17. `Buildings.Media.Specialized.Water.TemperatureDependentDensity.velocityOfSound`

- **File**: [TemperatureDependentDensity.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Specialized/Water/TemperatureDependentDensity.mo)
- **Summary**: Unimplemented velocityOfSound function in TemperatureDependentDensity
- **Issue**: TemperatureDependentDensity declared the protected constant a_const = 1484 for the velocity of sound, but never redeclared velocityOfSound to return it, leaving the inherited partial function unimplemented.
- **Fix**: Added redeclare function extends velocityOfSound returning a := a_const with Inline=true and smoothOrder=99.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 18. `Buildings.Media.Steam.specificHelmholtzEnergy`

- **File**: [Steam.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Steam.mo)
- **Summary**: Ideal-gas p*v approximation in Steam.specificHelmholtzEnergy
- **Issue**: Steam.specificHelmholtzEnergy subtracted the ideal-gas term steam.R*state.T instead of state.p/density(state), violating f = u - T*s for real-gas Region 2 steam where u = h - p/d.
- **Fix**: Updated Steam.specificHelmholtzEnergy to compute specificInternalEnergy(state) - state.T*specificEntropy(state).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 19. `Buildings.Media.Steam.isentropicEnthalpy`

- **File**: [Steam.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Media/Steam.mo)
- **Summary**: Inconsistent entropy-enthalpy inversion in Steam.isentropicEnthalpy
- **Issue**: Steam.isentropicEnthalpy passed the polynomial approximation specificEntropy(refState) into the exact IAPWS-IF97 backward function IF97_Utilities.isentropicEnthalpy. Because the polynomial entropy differs from IF97 entropy by up to 47 J/(kg.K), isentropicEnthalpy had an offset of up to 21 kJ/kg at zero pressure change and could violate the Second Law for moderate pressure changes.
- **Fix**: Updated Steam.isentropicEnthalpy to evaluate specificEnthalpy(setState_psX(p=p_downstream, s=specificEntropy(refState), X=X_default)) with smoothOrder=2 so that forward and backward functions are mutually consistent.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

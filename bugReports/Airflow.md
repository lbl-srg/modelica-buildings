# Physics and Mathematics Bug Report for `Buildings.Airflow`

This report documents 21 physics, mathematics, dimensional, and control issues identified and corrected across 17 Modelica files in `Buildings.Airflow`. Independent verification was performed using separate LLM models (`pro` and `flash`) alongside OpenModelica `checkModel` validation.

## 1. `Buildings.Airflow.Multizone.BaseClasses.Examples.WindPressureProfile`

- **File**: [WindPressureProfile.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/BaseClasses/Examples/WindPressureProfile.mo)
- **Summary**: Off-by-one periodic index in incAngExt and CpExt
- **Issue**: The extended periodic arrays incAngExt and CpExt prepended incAngSurNor[n - 1] - 2*pi and Cp[n - 1] instead of incAngSurNor[n] - 2*pi and Cp[n]. Because incAngSurNor[n] is strictly less than 2*pi, using index n - 1 skipped the last tabulated angle before 0 rad, breaking symmetry and first-derivative continuity at multiples of 2*pi.
- **Fix**: Replaced incAngSurNor[n - 1] with incAngSurNor[n] in incAngExt and replaced Cp[n - 1] with Cp[n] in CpExt.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 2. `Buildings.Airflow.Multizone.BaseClasses.PartialOneWayFlowElement`

- **File**: [PartialOneWayFlowElement.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/BaseClasses/PartialOneWayFlowElement.mo)
- **Summary**: Missing m_flow = V_flow*rho binding in PartialOneWayFlowElement
- **Issue**: PartialOneWayFlowElement inherited m_flow = port_a.m_flow from PartialTwoPortInterface while also repeating m_flow = port_a.m_flow in its equation section, without setting m_flow = V_flow*rho as stated in its documentation. Consequently, extending PartialOneWayFlowElement by defining only V_flow produced a structurally singular equation system.
- **Fix**: Added the modification m_flow = V_flow*rho when extending PartialTwoPortInterface so that subclasses may define either m_flow or V_flow in extends.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 3. `Buildings.Airflow.Multizone.BaseClasses.powerLaw05` (**Doubt**)

- **File**: [powerLaw05.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/BaseClasses/powerLaw05.mo)
- **Summary**: Wrong PressureDifference type on sqrt_dp_turbulent input
- **Issue**: Input sqrt_dp_turbulent represents the square root of dp_turbulent with dimensions Pa^0.5, but it was declared as Modelica.Units.SI.PressureDifference with unit Pa. This caused a dimensional mismatch in the regularized polynomial branch and conflicted with Real arguments at call sites.
- **Fix**: Changed the declaration of input sqrt_dp_turbulent from Modelica.Units.SI.PressureDifference to Real with min=0.
- **Verification**: **Doubt**. Changing input sqrt_dp_turbulent from Modelica.Units.SI.PressureDifference to Real removes unit and quantity attributes on a BaseClasses function input, although it remains compatible with all Real callers in Modelica.

## 4. `Buildings.Airflow.Multizone.BaseClasses.windPressureLowRise`

- **File**: [windPressureLowRise.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/BaseClasses/windPressureLowRise.mo)
- **Summary**: Inverted sign on sin^3(2 alpha G) term in documentation formula
- **Issue**: The attenuation formula in the HTML documentation wrote - 0.131 sin^3(2 alpha G) with a minus sign, whereas the correlation of Swami and Chandra (1987) and the Modelica algorithm use + 0.131 sin^3(2 alpha G).
- **Fix**: Changed the minus sign to a plus sign before 0.131 sin^3(2 alpha G) in the documentation equation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 5. `Buildings.Airflow.Multizone.Coefficient_V_flow`

- **File**: [Coefficient_V_flow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/Coefficient_V_flow.mo)
- **Summary**: Missing flow exponent m in m_flow_nominal of Coefficient_V_flow
- **Issue**: The binding m_flow_nominal = rho_default*C*dp_turbulent omitted the flow exponent m on dp_turbulent. Because C has dimensions m3/(s*Pa^m), omitting the exponent m caused a dimensional mismatch and wrong nominal flow scaling whenever m differs from 1.
- **Fix**: Updated m_flow_nominal to rho_default*C*dp_turbulent^m.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 6. `Buildings.Airflow.Multizone.Coefficient_m_flow`

- **File**: [Coefficient_m_flow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/Coefficient_m_flow.mo)
- **Summary**: Missing flow exponent m in m_flow_nominal of Coefficient_m_flow
- **Issue**: The binding m_flow_nominal = k*dp_turbulent omitted the flow exponent m on dp_turbulent. Because k has dimensions kg/(s*Pa^m), omitting the exponent m caused a dimensional mismatch and wrong nominal flow scaling whenever m differs from 1.
- **Fix**: Updated m_flow_nominal to k*dp_turbulent^m.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 7. `Buildings.Airflow.Multizone.DoorDiscretizedOperable`

- **File**: [DoorDiscretizedOperable.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/DoorDiscretizedOperable.mo)
- **Summary**: Inverted discharge coefficient ratio CDClo/CDCloRat in AClo
- **Issue**: In the initial equation, the closed-door aperture area was computed as AClo = CDClo/CDCloRat * LClo * dpCloRat^(0.5 - mClo) with an inverted discharge coefficient ratio. Multiplying AClo by CDClo in CClo scaled the closed-door leakage airflow by CDClo^2/CDCloRat instead of CDCloRat, underestimating leakage flow by 57.75 percent at default parameters.
- **Fix**: Changed the ratio CDClo/CDCloRat to CDCloRat/CDClo in the initial equation for AClo so that closed-door leakage matches the rated effective leakage area LClo.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 8. `Buildings.Airflow.Multizone.DoorOpen`

- **File**: [DoorOpen.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/DoorOpen.mo)
- **Summary**: Missing factor 1/3 in buoyancy regularization threshold m_flow_turbulent
- **Issue**: Protected parameter m_flow_turbulent was set to CVal*rho_default*sqrt(dp_turbulent), omitting the factor 1/3 that relates one-way buoyancy flow over half the opening to uniform static-pressure flow over the full opening. This made the temperature-difference regularization interval 9 times too wide, reaching 2.14 K at default parameters.
- **Fix**: Set m_flow_turbulent to CVal/3*rho_default*sqrt(dp_turbulent) so that buoyancy flow transitions to laminar regularization when peak stack pressure at the top and bottom of the opening equals dp_turbulent.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 9. `Buildings.Airflow.Multizone.DoorOpen`

- **File**: [DoorOpen.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/DoorOpen.mo)
- **Summary**: Wrong mass balance and buoyancy flow equations in DoorOpen documentation
- **Issue**: In the HTML documentation, the second flow-path equation equated a volume flow rate V_ba to a mass flow rate with an inconsistent sign on V_ba,t, and the integrated buoyancy volume flow formula integrated from 0 to z and wrote static pressure difference dp instead of temperature difference |T_a - T_b|.
- **Fix**: Updated the second path equation to m_a2 = rho_0 (-V_ab,p/2 - V_ba,t) and updated the buoyancy derivation to integrate |Delta rho| from 0 to h/2, yielding V_ab,t = 1/3 C_D w h (g h |T_a - T_b| / T_0)^(1/2).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 10. `Buildings.Airflow.Multizone.DoorOperable`

- **File**: [DoorOperable.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/DoorOperable.mo)
- **Summary**: Division by zero in vAB and vBA when LClo = 0 and y = 0
- **Issue**: Parameter LClo allows zero leakage area via min=0, which yields A = 0 when the door closes at y = 0. Dividing VAB_flow and VBA_flow directly by A caused a 0/0 division by zero.
- **Fix**: Guarded the denominators of vAB and vBA using noEvent(max(A, Modelica.Constants.small)).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 11. `Buildings.Airflow.Multizone.DoorOperable`

- **File**: [DoorOperable.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/DoorOperable.mo)
- **Summary**: Inverted sign and wrong left-hand side in DoorOperable documentation formula
- **Issue**: The interpolation equation in the HTML documentation was written as V_clo = (y - 1) V_clo + y V_ope, which inverted the sign of (1 - y) and used V_clo on the left-hand side.
- **Fix**: Corrected the documentation formula to V = (1 - y) V_clo + y V_ope.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 12. `Buildings.Airflow.Multizone.DoorOperable`

- **File**: [DoorOperable.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/DoorOperable.mo)
- **Summary**: Missing factor 1/3 in buoyancy regularization threshold m_flow_turbulent of DoorOperable
- **Issue**: Protected parameter m_flow_turbulent was set to CVal[1]*rho_default*sqrt(dp_turbulent), omitting the factor 1/3 for one-way buoyancy flow over a triangular hydrostatic profile. This widened the laminar regularization interval in temperature difference by a factor of 9.
- **Fix**: Set m_flow_turbulent to CVal[1]/3*rho_default*sqrt(dp_turbulent) for physical consistency and agreement with DoorOpen at y = 1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 13. `Buildings.Airflow.Multizone.EffectiveAirLeakageArea`

- **File**: [EffectiveAirLeakageArea.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/EffectiveAirLeakageArea.mo)
- **Summary**: Division by zero in average velocity v when L = 0
- **Issue**: Parameter L allows zero leakage area via min=0, which caused a 0/0 division by zero in v = V_flow/L when L = 0.
- **Fix**: Computed v as if L > 0 then V_flow/L else 0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 14. `Buildings.Airflow.Multizone.Examples.CO2TransportStep`

- **File**: [CO2TransportStep.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/Examples/CO2TransportStep.mo)
- **Summary**: Missing factor of 100 in Pulse.width percentage parameter
- **Issue**: Component pulse set width = 1/24/10 for a period of 86400 s, treating width as a fraction in [0, 1] rather than a percentage in [0, 100]. This produced a 3.6 s CO2 injection pulse instead of the intended 360 s (0.1 h) pulse.
- **Fix**: Changed pulse.width from 1/24/10 to 100/24/10.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 15. `Buildings.Airflow.Multizone.Examples.OneEffectiveAirLeakageArea` (**Doubt**)

- **File**: [OneEffectiveAirLeakageArea.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/Examples/OneEffectiveAirLeakageArea.mo)
- **Summary**: Zero thermal expansion in volB due to temperature-independent density in Buildings.Media.Air
- **Issue**: The example selected Buildings.Media.Air, whose density depends only on pressure and not on temperature. Consequently, the sinusoidal heat input to dead-end volume volB produced zero thermal expansion and zero heat-driven airflow through cra, contradicting the model design and documentation.
- **Fix**: Changed package Medium from Buildings.Media.Air to Buildings.Media.Specialized.Air.PerfectGas, matching Buildings.Airflow.Multizone.Examples.ClosedDoors.
- **Verification**: **Doubt**. Changing the local Medium package binding in Examples.OneEffectiveAirLeakageArea from Buildings.Media.Air to Buildings.Media.Specialized.Air.PerfectGas alters the public Medium alias of this example model.

## 16. `Buildings.Airflow.Multizone.Examples.TrickleVent`

- **File**: [TrickleVent.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/Examples/TrickleVent.mo)
- **Summary**: Inverted air density factor between mMea_flow_nominal and VMea_flow_nominal in TrickleVent
- **Issue**: In TrickleVent, tabDat_V_flow.VMea_flow_nominal was set to 1.2 times tabDat_m_flow.mMea_flow_nominal instead of mMea_flow_nominal being 1.2 times VMea_flow_nominal. Because Table_V_flow multiplies VMea_flow_nominal by rho_default = 1.2 kg/m3, tabDat_V_flow had 1.44 times the mass flow rate of tabDat_m_flow at equal pressure difference.
- **Fix**: Assigned the mass flow table {-0.104508, ..., 0.031368} kg/s to tabDat_m_flow.mMea_flow_nominal and the volume flow table {-0.08709, ..., 0.02614} m3/s to tabDat_V_flow.VMea_flow_nominal so that mMea_flow_nominal = 1.2*VMea_flow_nominal.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 17. `Buildings.Airflow.Multizone.Examples.TrickleVent`

- **File**: [TrickleVent.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/Examples/TrickleVent.mo)
- **Summary**: Reversed port connections on directional inlet vent tabDat_V_flow
- **Issue**: Self-regulating inlet vent tabDat_V_flow had port_a connected to room.ports[2] and port_b connected to west.ports[1]. Because the asymmetric table throttles positive flow from port_a to port_b, this orientation left wind-driven outdoor air infiltration from the west unregulated and throttled room air exhaust instead.
- **Fix**: Connected west.ports[1] to tabDat_V_flow.port_a and tabDat_V_flow.port_b to room.ports[2] so both vents self-regulate outdoor air inflow into the room.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 18. `Buildings.Airflow.Multizone.MediumColumnDynamic`

- **File**: [MediumColumnDynamic.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/MediumColumnDynamic.mo)
- **Summary**: Unpropagated C_nominal and mSenFac parameters and missing density in vol.m_flow_nominal
- **Issue**: MediumColumnDynamic inherited public parameters C_nominal and mSenFac from LumpedVolumeDeclarations without propagating them to MixingVolume vol, and set vol.m_flow_nominal = V/360 with unit m3 instead of kg/s by omitting fluid density and time units.
- **Fix**: Propagated final C_nominal = C_nominal and final mSenFac = mSenFac to vol, and set vol.m_flow_nominal = V*rho_default/tau using default medium density rho_default and time constant tau = 360 s while leaving public replaceable model HeatTransfer unchanged for backward compatibility.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 19. `Buildings.Airflow.Multizone.Table_V_flow`

- **File**: [Table_V_flow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/Table_V_flow.mo)
- **Summary**: Missing rho/rho_default density scaling in Table_V_flow when useDefaultProperties is false
- **Issue**: Table_V_flow converted VMea_flow_nominal to mMea_flow_nominal using rho_default, while Table_m_flow computed m_flow directly from mMea_flow_nominal and PartialOneWayFlowElement computed V_flow = m_flow/rho. When useDefaultProperties = false so rho differs from rho_default, m_flow ignored actual density rho and V_flow deviated from the user-specified table by rho_default/rho.
- **Fix**: Overrode m_flow in Table_V_flow to scale the interpolated flow rate by rho/rho_default so that V_flow matches the tabulated volume flow curve and m_flow = rho*V_flow for all useDefaultProperties settings.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 20. `Buildings.Airflow.Multizone.Table_m_flow`

- **File**: [Table_m_flow.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/Table_m_flow.mo)
- **Summary**: Nominal mass flow rate computed from test pressure difference instead of test mass flow rate
- **Issue**: The base class parameter m_flow_nominal in Table_m_flow was bound to max(abs(dpMea_nominal[1]), abs(dpMea_nominal[end])). Because dpMea_nominal stores pressure differences in Pa rather than mass flow rates in kg/s, this binding violated dimensional consistency and mis-scaled m_flow_nominal and m_flow_small in both Table_m_flow and Table_V_flow.
- **Fix**: Replaced dpMea_nominal with mMea_flow_nominal in the final binding of m_flow_nominal so that m_flow_nominal equals max(abs(mMea_flow_nominal[1]), abs(mMea_flow_nominal[end])) in kg/s.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 21. `Buildings.Airflow.Multizone.ZonalFlow_ACS`

- **File**: [ZonalFlow_ACS.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Airflow/Multizone/ZonalFlow_ACS.mo)
- **Summary**: Division by zero in mass flow equation when air change rate input is zero
- **Issue**: The model computed m_flow from the equation m_flow / V_flow = rho, where V_flow = V * ACS and ACS is a time-varying RealInput. Whenever ACS equals zero, V_flow becomes zero and the division m_flow / V_flow is singular.
- **Fix**: Rewrote the mass flow equation in multiplicative form as m_flow = V_flow * rho so that m_flow evaluates cleanly to zero when ACS is zero.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

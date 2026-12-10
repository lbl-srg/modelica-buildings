# Physics and Mathematics Bug Report for `Buildings.Occupants`

This report documents 24 physics, mathematics, dimensional, and control issues identified and corrected across 24 Modelica files in `Buildings.Occupants`. Independent verification was performed using separate LLM models (`pro` and `flash`) alongside OpenModelica `checkModel` validation.

## 1. `Buildings.Occupants.BaseClasses.logit1DQuadratic`

- **File**: [logit1DQuadratic.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/BaseClasses/logit1DQuadratic.mo)
- **Summary**: Unguarded log10 singularity and unclamped probability in logit1DQuadratic
- **Issue**: The function evaluated log10(x) without guarding non-positive inputs, which caused a runtime domain error whenever x was zero or negative. In addition, the four-parameter log-logistic expression A + C/(1 + exp(-B*(log10(x) - D))) was not clamped to [0, 1], which violated the min=0 and max=1 bounds of binaryVariableGeneration.
- **Fix**: Added a branch for x <= Modelica.Constants.small using the analytical limit as x approaches zero from above, capped the exponential argument to prevent overflow, and clamped the probability to [0, 1] before calling binaryVariableGeneration.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 2. `Buildings.Occupants.Office.Blinds.Haldi2008BlindsTIn`

- **File**: [Haldi2008BlindsTIn.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Blinds/Haldi2008BlindsTIn.mo)
- **Summary**: Inverted blind-lowering probability pDown and one-step pre(pDown) delay in Haldi2008BlindsTIn
- **Issue**: Public variable pDown computed 1 - P_down, which is the probability of raising the blinds rather than lowering them, and inverted the assignment to blindState a second time. In addition, binaryVariableGeneration used pre(pDown) instead of pDown, introducing a one-step sample delay and forcing blindState = 1 on the first sample upon arrival, while initial equation set blindState = 0 even when unoccupied.
- **Fix**: Computed pDown directly from the logistic expression exp(A*(TIn - 273.15) + B)/(exp(A*(TIn - 273.15) + B) + 1) when occupied, passed p=pDown to binaryVariableGeneration, assigned blindState = 1 when ran is true and 0 otherwise, and initialized blindState = if occ then 0 else 1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 3. `Buildings.Occupants.Office.Blinds.Haldi2008BlindsTOut`

- **File**: [Haldi2008BlindsTOut.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Blinds/Haldi2008BlindsTOut.mo)
- **Summary**: Inverted blind-lowering probability pDown and one-step pre(pDown) delay in Haldi2008BlindsTOut
- **Issue**: Public variable pDown computed 1 - P_down, which is the probability of raising the blinds rather than lowering them, and inverted the assignment to blindState a second time. In addition, binaryVariableGeneration used pre(pDown) instead of pDown, introducing a one-step sample delay and forcing blindState = 1 on the first sample upon arrival, while initial equation set blindState = 0 even when unoccupied.
- **Fix**: Computed pDown directly from the logistic expression exp(A*(TOut - 273.15) + B)/(exp(A*(TOut - 273.15) + B) + 1) when occupied, passed p=pDown to binaryVariableGeneration, assigned blindState = 1 when ran is true and 0 otherwise, and initialized blindState = if occ then 0 else 1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 4. `Buildings.Occupants.Office.Blinds.Inkarojrit2008BlindsSolarIntensity`

- **File**: [Inkarojrit2008BlindsSolarIntensity.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Blinds/Inkarojrit2008BlindsSolarIntensity.mo)
- **Summary**: Inverted blind-closing logistic probability and unguarded log10(H) at zero irradiance in Inkarojrit2008BlindsSolarIntensity
- **Issue**: The blind-lowering probability p subtracted the logistic function from 1 while setting blindState = 1 when ran is true. Consequently, high solar irradiance H and high brightness sensitivity LSen opened the blinds instead of closing them. In addition, log10(H) was unguarded for H <= 0 during occupied dark hours, and initial equation set blindState = 0 when unoccupied.
- **Fix**: Removed the erroneous subtraction from 1 in the logistic expression for p, guarded log10(H) for H <= Modelica.Constants.small using the analytical limit, and initialized blindState = if occ then 0 else 1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 5. `Buildings.Occupants.Office.Blinds.Newsham1994BlindsSolarIntensity`

- **File**: [Newsham1994BlindsSolarIntensity.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Blinds/Newsham1994BlindsSolarIntensity.mo)
- **Summary**: Inverted solar irradiance threshold in Newsham1994BlindsSolarIntensity
- **Issue**: Output blindState is defined with 1 representing blinds down, yet the occupied control logic set blindState = 1 when H < HSet and blindState = 0 when H >= HSet. This opened blinds under high solar irradiance above 233 W/m2 and closed blinds in low sunlight. Parameter HSet also lacked unit W/m2, and blindState initialized to 0 when unoccupied.
- **Fix**: Changed the occupied threshold condition to set blindState = 1 when H > HSet and blindState = 0 otherwise, updated the documentation accordingly, added unit="W/m2" to HSet, and initialized blindState = if occ then 0 else 1.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 6. `Buildings.Occupants.Office.Blinds.Validation.Zhang2012BlindsSolarAltitude`

- **File**: [Zhang2012BlindsSolarAltitude.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Blinds/Validation/Zhang2012BlindsSolarAltitude.mo)
- **Summary**: Unit mismatch on solar altitude source in Validation.Zhang2012BlindsSolarAltitude
- **Issue**: Sine source SA computed solar altitude in radians and connected SA.y to bli.solarAltitude with unit rad, but declared y(unit="1"), causing a unit mismatch.
- **Fix**: Changed the unit attribute on SA.y from "1" to "rad" to match bli.solarAltitude.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 7. `Buildings.Occupants.Office.Blinds.Zhang2012BlindsSolarAltitude` (**Doubt**)

- **File**: [Zhang2012BlindsSolarAltitude.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Blinds/Zhang2012BlindsSolarAltitude.mo)
- **Summary**: Swapped Markov transition branches for pUp and pDown in Zhang2012BlindsSolarAltitude
- **Issue**: Boolean variable isOpen is false when blinds are down (blindState = 1.0) and true when blinds are up (blindState = 0.0), but the Markov state transition branches were inverted. When blinds were down, the model set pUp = 0 and raised blinds with probability pDown. When blinds were up, it set pDown = 0 and lowered blinds with probability pUp. In addition, the description string of blindState stated 1 being up, contradicting the equations and documentation.
- **Fix**: Swapped the Markov branches so that when pre(isOpen) is true, pDown is evaluated and isOpen becomes not (ran < pDown), and when pre(isOpen) is false, pUp is evaluated and isOpen becomes ran < pUp. Updated the description of blindState to state 1 being blinds down.
- **Verification**: **Doubt**. Default slopes AUp = 1.089 and ADown = 1.031 are both positive, which yields lower transition probabilities at lower solar altitude and conflicts with the qualitative prose in Documentation. Default regression parameter values were left unchanged because the original table in Zhang and Barrett (2012) could not be verified offline.

## 8. `Buildings.Occupants.Office.Blinds.Zhang2012BlindsSolarIntensity` (**Doubt**)

- **File**: [Zhang2012BlindsSolarIntensity.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Blinds/Zhang2012BlindsSolarIntensity.mo)
- **Summary**: Swapped Markov transition branches for pUp and pDown in Zhang2012BlindsSolarIntensity
- **Issue**: Boolean variable isOpen is false when blinds are down (blindState = 1.0) and true when blinds are up (blindState = 0.0), but the Markov state transition branches were inverted. When blinds were down, the model set pUp = 0 and raised blinds with probability pDown. When blinds were up, it set pDown = 0 and lowered blinds with probability pUp.
- **Fix**: Swapped the Markov branches so that when pre(isOpen) is true, pDown is evaluated and isOpen becomes not (ran < pDown), and when pre(isOpen) is false, pUp is evaluated and isOpen becomes ran < pUp.
- **Verification**: **Doubt**. Default slope AUp = 0.003 is positive, which increases blind-raising probability with solar intensity and conflicts with the qualitative prose in Documentation. Default regression parameter values were left unchanged because the original table in Zhang and Barrett (2012) could not be verified offline.

## 9. `Buildings.Occupants.Office.Lighting.Gunay2016Light`

- **File**: [Gunay2016Light.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Lighting/Gunay2016Light.mo)
- **Summary**: Arrival probability bypassed on sample instants and delayed turn-off upon departure in Gunay2016Light
- **Issue**: Inside when {occ, sampleTrigger}, testing sampleTrigger first caused pInter to replace the arrival probability pArriv whenever occupant arrival coincided with a multiple of samplePeriod = 120 s. In addition, omitting not occ from the when condition left lights on for up to samplePeriod after departure.
- **Fix**: Added protected state wasOcc and triggered on {occ, not occ, sampleTrigger} so departure immediately sets on = false, arrival transitions always evaluate on = ran < pArriv, and intermediate occupied samples evaluate pInter.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 10. `Buildings.Occupants.Office.Lighting.Hunt1979Light`

- **File**: [Hunt1979Light.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Lighting/Hunt1979Light.mo)
- **Summary**: Bypassed arrival light switching, delayed departure turn-off, and negative pArriv overshoot in Hunt1979Light
- **Issue**: Inside when {occ, sampleTrigger}, testing sampleTrigger first bypassed arrival light switching whenever occupancy began at a multiple of samplePeriod = 120 s, leaving lights permanently off for standard schedules. Omitting not occ from the when condition also delayed turn-off after departure, and pArriv became slightly negative between 656.93 lux and 657.7 lux.
- **Fix**: Added protected state wasOcc and triggered on {occ, not occ, sampleTrigger} so arrival always evaluates pArriv and departure immediately sets on = false. Guarded log10(ill) for non-positive illuminance and clamped pArriv to [0, 1].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 11. `Buildings.Occupants.Office.Lighting.Love1998Light1`

- **File**: [Love1998Light1.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Lighting/Love1998Light1.mo)
- **Summary**: Singular inverted-sign logistic formula, 100x scaling error, unguarded log10(ill), and masked arrival events in Love1998Light1
- **Issue**: The switching probability used exp(z)/(1 - exp(z))*100 instead of the logistic function 1/(1 + exp(-z)), producing a division-by-zero singularity at 3.102 lux, negative values below 3.102 lux, and a 100-fold percentage scaling error. In addition, log10(ill) was unguarded for ill <= 0, sampleTrigger masked arrival switching at multiples of 120 s, and lights remained on after departure until the next sample.
- **Fix**: Replaced the probability equation with the standard logistic expression 1/(1 + exp(-(B + M*log10(ill)))) guarded for non-positive ill, and updated the discrete event block with wasOcc and {occ, not occ, sampleTrigger} to handle arrival and departure transitions accurately.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 12. `Buildings.Occupants.Office.Lighting.Love1998Light2`

- **File**: [Love1998Light2.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Lighting/Love1998Light2.mo)
- **Summary**: Singular inverted-sign logistic formula, 100x scaling error, unguarded log10(ill), and masked arrival events in Love1998Light2
- **Issue**: The switching probability used exp(z)/(1 - exp(z))*100 instead of the logistic function 1/(1 + exp(-z)), producing a division-by-zero singularity at 2.639 lux, negative values below 2.639 lux, and a 100-fold percentage scaling error. In addition, log10(ill) was unguarded for ill <= 0, sampleTrigger masked arrival switching at multiples of 120 s, and lights remained on after departure until the next sample.
- **Fix**: Replaced the probability equation with the standard logistic expression 1/(1 + exp(-(B + M*log10(ill)))) guarded for non-positive ill, and updated the discrete event block with wasOcc and {occ, not occ, sampleTrigger} to handle arrival and departure transitions accurately.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 13. `Buildings.Occupants.Office.Lighting.Reinhart2003Light`

- **File**: [Reinhart2003Light.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Lighting/Reinhart2003Light.mo)
- **Summary**: Unguarded log10(ill) domain error, unclamped pArriv bounds, and masked arrival events in Reinhart2003Light
- **Issue**: Continuous equations for pArriv and pInter evaluated log10(ill) without guarding ill <= 0, causing runtime domain errors at zero illuminance, and pArriv exceeded [0, 1] at low and high illuminance. In addition, sampleTrigger masked pArriv when arrival coincided with a multiple of 120 s, and missing not occ delayed turn-off upon departure.
- **Fix**: Guarded log10(ill) for non-positive illuminance and clamped both pArriv and pInter to [0, 1]. Added protected state wasOcc and triggered on {occ, not occ, sampleTrigger} so arrival always uses pArriv and departure immediately switches lights off.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 14. `Buildings.Occupants.Office.Occupancy.Wang2005Occupancy`

- **File**: [Wang2005Occupancy.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Occupancy/Wang2005Occupancy.mo)
- **Summary**: Initial occupied duration sampled with mean vacancy duration zero_mu in Wang2005Occupancy
- **Issue**: Output occ initializes to true by default, yet initial equation hardcoded mu = zero_mu instead of selecting one_mu when occ is true, causing the initial occupied interval to be sampled with the mean vacancy duration. Protected variable mu was also declared as bare Real rather than Modelica.Units.SI.Time.
- **Fix**: Changed the initial equation for mu to if occ then one_mu else zero_mu and declared protected variable mu as discrete Modelica.Units.SI.Time.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 15. `Buildings.Occupants.Office.Windows.Haldi2008WindowsTIn`

- **File**: [Haldi2008WindowsTIn.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Windows/Haldi2008WindowsTIn.mo)
- **Summary**: Unoccupied window can initialize open in Haldi2008WindowsTIn
- **Issue**: In initial equation, window-opening probability p and state on = ran < p were evaluated without checking occupancy input occ, allowing the window to initialize open when the space is unoccupied and violating the documented unoccupied closed-window condition.
- **Fix**: Guarded the initial equations for p and on with occ so that p = 0 and on = false during initialization whenever occ is false.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 16. `Buildings.Occupants.Office.Windows.Haldi2008WindowsTOut`

- **File**: [Haldi2008WindowsTOut.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Windows/Haldi2008WindowsTOut.mo)
- **Summary**: Initial window state ignores occupancy and samples random number twice at start time
- **Issue**: In the initial equation section, p and on were computed without checking occupancy occ, which allowed an unoccupied space to initialize with an open window during initialization. In addition, sample(t0, samplePeriod) triggered immediately at t = t0 after initialization and drew a second random number at the initial time.
- **Fix**: Guarded p and on with occ in the initial equation section so that p = 0 and on = false when unoccupied. Shifted the periodic sample start to t0 + samplePeriod to avoid drawing a second random number at t = t0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 17. `Buildings.Occupants.Office.Windows.Herkel2008WindowsCompletelyOpen`

- **File**: [Herkel2008WindowsCompletelyOpen.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Windows/Herkel2008WindowsCompletelyOpen.mo)
- **Summary**: Initial window state ignores occupancy and samples random number twice at start time
- **Issue**: In the initial equation section, p and on were computed without checking occupancy occ, which allowed an unoccupied space to initialize with an open window during initialization. In addition, sample(t0, samplePeriod) triggered immediately at t = t0 after initialization and drew a second random number at the initial time.
- **Fix**: Guarded p and on with occ in the initial equation section so that p = 0 and on = false when unoccupied. Shifted the periodic sample start to t0 + samplePeriod to avoid drawing a second random number at t = t0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 18. `Buildings.Occupants.Office.Windows.Herkel2008WindowsSmall`

- **File**: [Herkel2008WindowsSmall.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Windows/Herkel2008WindowsSmall.mo)
- **Summary**: Initial window state ignores occupancy and samples random number twice at start time
- **Issue**: In the initial equation section, p and on were computed without checking occupancy occ, which allowed an unoccupied space to initialize with an open window during initialization. In addition, sample(t0, samplePeriod) triggered immediately at t = t0 after initialization and drew a second random number at the initial time.
- **Fix**: Guarded p and on with occ in the initial equation section so that p = 0 and on = false when unoccupied. Shifted the periodic sample start to t0 + samplePeriod to avoid drawing a second random number at t = t0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 19. `Buildings.Occupants.Office.Windows.Herkel2008WindowsTiltedOpen`

- **File**: [Herkel2008WindowsTiltedOpen.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Windows/Herkel2008WindowsTiltedOpen.mo)
- **Summary**: Initial window state ignores occupancy and samples random number twice at start time
- **Issue**: In the initial equation section, p and on were computed without checking occupancy occ, which allowed an unoccupied space to initialize with an open window during initialization. In addition, sample(t0, samplePeriod) triggered immediately at t = t0 after initialization and drew a second random number at the initial time.
- **Fix**: Guarded p and on with occ in the initial equation section so that p = 0 and on = false when unoccupied. Shifted the periodic sample start to t0 + samplePeriod to avoid drawing a second random number at t = t0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 20. `Buildings.Occupants.Office.Windows.Rijal2007WindowsTInTOutTComf`

- **File**: [Rijal2007WindowsTInTOutTComf.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Windows/Rijal2007WindowsTInTOutTComf.mo)
- **Summary**: Negative sentinel values assigned to window opening probability p
- **Issue**: The public probability variable p has bounds min = 0 and max = 1, but three deterministic branches inside the sample block assigned negative debug sentinel values of -0.3, -0.5, and -0.1 to p. These values violate probability axioms and the declared lower bound min = 0.
- **Fix**: Replaced the negative sentinel assignments with the exact conditional probabilities of the window being open in each deterministic branch, namely 1 when kept open above the comfort deadband, 0 when kept closed below the comfort deadband, and 1 or 0 matching pre(on) inside the comfort deadband.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 21. `Buildings.Occupants.Office.Windows.Yun2008WindowsTIn` (**Doubt**)

- **File**: [Yun2008WindowsTIn.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Windows/Yun2008WindowsTIn.mo)
- **Summary**: Linear Markov transition coefficients evaluated in logistic function with negated BClose and missing cutoff guards
- **Issue**: Linear Markov transition coefficients AOpen, BOpen, AClose, and BClose (with negated BClose = -0.209) were evaluated inside a logistic function instead of a clamped linear relation, producing roughly 50% opening and 40% closing probabilities at every 120 s step. Furthermore, pOpen and pClose ignored the 293.15 K and 303.15 K temperature cutoff guards applied to on.
- **Fix**: Corrected BClose to 0.209, replaced the logistic expressions for pOpen and pClose with clamped linear relations in [0, 1], and applied the TIn > 293.15 K and TIn < 303.15 K cutoff guards directly to pOpen and pClose.
- **Verification**: **Doubt**. Internal zero-crossing checks (20.97 degC and 29.86 degC matching the 20 degC and 30 degC guards) and BaseClasses.linear1D confirm the linear form and BClose = 0.209, but the original table and Markov time-step interval in Yun and Steemers (2008) should be verified against the paper.

## 22. `Buildings.Occupants.Office.Windows.Yun2008WindowsTOut` (**Doubt**)

- **File**: [Yun2008WindowsTOut.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Office/Windows/Yun2008WindowsTOut.mo)
- **Summary**: Linear Markov transition coefficients evaluated in logistic function with negated BClose and missing cutoff guard
- **Issue**: Linear Markov transition coefficients AOpen, BOpen, AClose = 0, and BClose (with negated BClose = -0.040) were evaluated inside a logistic function instead of a clamped linear relation, producing roughly 52% opening and 49% closing probabilities at every 120 s step. Furthermore, pOpen ignored the TOut > 288.15 K cutoff guard applied to on.
- **Fix**: Corrected BClose to 0.040, replaced the logistic expressions for pOpen and pClose with clamped linear relations in [0, 1], and applied the TOut > 288.15 K cutoff guard to pOpen.
- **Verification**: **Doubt**. Internal cross-checks with Yun2008WindowsTIn (mean closing probability 0.040 at 24.1 degC and opening zero-crossing 12.78 degC below the 15 degC guard) confirm the linear form and BClose = 0.040, but the exact table and Markov interval in Yun and Steemers (2008) should be verified against the paper.

## 23. `Buildings.Occupants.Residential.AirConditioning.Ren2014ACBedroom` (**Doubt**)

- **File**: [Ren2014ACBedroom.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Residential/AirConditioning/Ren2014ACBedroom.mo)
- **Summary**: Unnormalized samplePeriod in Weibull hazard exponent violates SI units and inflates switching rates
- **Issue**: The Weibull transition hazard exponent multiplied the dimensionless temperature ratio directly by samplePeriod in seconds without dividing by the reference time step tau0 of the regression. This passed a quantity with unit of seconds into Modelica.Math.exp and inflated transition hazard rates by three orders of magnitude. In addition, pOn and pOff remained non-zero when occ was false.
- **Fix**: Added protected reference time constant tau0 = 3600 s, normalized samplePeriod by tau0 in pOff, pOn, and the call to weibull1DOFF, and set pOn = 0 and pOff = 0 when occ is false.
- **Verification**: **Doubt**. Setting tau0 = 3600 s matches the 1 h time-step convention of DeST and EnergyPlus obFMU, but the exact reference time step (3600 s vs. 600 s) used to fit L1 and L2 in Ren, Yan, and Wang (2014) should be confirmed against the paper.

## 24. `Buildings.Occupants.Residential.AirConditioning.Ren2014ACLivingroom` (**Doubt**)

- **File**: [Ren2014ACLivingroom.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Occupants/Residential/AirConditioning/Ren2014ACLivingroom.mo)
- **Summary**: Unnormalized samplePeriod in Weibull hazard exponent violates SI units and inflates switching rates
- **Issue**: The Weibull transition hazard exponent multiplied the dimensionless temperature ratio directly by samplePeriod in seconds without dividing by the reference time step tau0 of the regression. This passed a quantity with unit of seconds into Modelica.Math.exp and inflated transition hazard rates by three orders of magnitude. In addition, pOn and pOff remained non-zero when occ was false.
- **Fix**: Added protected reference time constant tau0 = 3600 s, normalized samplePeriod by tau0 in pOff, pOn, and the call to weibull1DOFF, and set pOn = 0 and pOff = 0 when occ is false.
- **Verification**: **Doubt**. Setting tau0 = 3600 s matches the 1 h time-step convention of DeST and EnergyPlus obFMU, but the exact reference time step (3600 s vs. 600 s) used to fit L1 and L2 in Ren, Yan, and Wang (2014) should be confirmed against the paper.

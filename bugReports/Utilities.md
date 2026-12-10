# Physics and Mathematics Bug Report for `Buildings.Utilities`

This report documents 33 physics, mathematics, dimensional, and control issues identified and corrected across 28 Modelica files in `Buildings.Utilities`. Independent verification was performed using separate LLM models (`pro` and `flash`) alongside OpenModelica `checkModel` validation.

## 1. `Buildings.Utilities.Clustering.KMeans`

- **File**: [KMeans.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Clustering/KMeans.mo)
- **Summary**: Logical operator in k-means convergence condition
- **Issue**: The convergence check in the k-means iteration loop used a logical disjunction between the relative and absolute displacement conditions, which required both tolerances to be met simultaneously rather than stopping when either tolerance is satisfied.
- **Fix**: Changed the convergence loop condition to use a logical conjunction of the two inequality checks and initialized the displacement variables to infinity before the first iteration.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 2. `Buildings.Utilities.Clustering.KMeans`

- **File**: [KMeans.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Clustering/KMeans.mo)
- **Summary**: Unbounded loop and unscaled distance check in k-means centroid initialization
- **Issue**: Initial centroid sampling compared squared Euclidean distances against machine epsilon in an unbounded while loop, which caused an infinite loop when point separations were at or below the square root of machine epsilon or when fewer than n_clusters distinct samples existed.
- **Fix**: Evaluated Euclidean distances without squaring, tested for non-positive distance to detect duplicate centroids, and added an upper bound on random sampling attempts.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 3. `Buildings.Utilities.Comfort.Fanger`

- **File**: [Fanger.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Comfort/Fanger.mo)
- **Summary**: Sign contradiction for mechanical work in Fanger comfort model
- **Issue**: Parameter W is constrained to non-positive values while subtracted in M_in_internal - W, causing external mechanical work accomplished by the occupant to increase rather than decrease internal heat production.
- **Fix**: Replaced M_in_internal - W with M_in_internal + W in the skin temperature, clothing temperature, and thermal load equations while preserving the existing non-positive parameter declaration of W.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 4. `Buildings.Utilities.Comfort.Fanger`

- **File**: [Fanger.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Comfort/Fanger.mo)
- **Summary**: Unclamped regulatory sweat heat loss at low metabolic rates
- **Issue**: The regulatory evaporative heat loss by sweating was subtracted unconditionally without clamping at zero, which produced negative evaporative heat loss and spurious body heating for metabolic heat rates below 58.15 W/m2.
- **Fix**: Clamped the regulatory sweat evaporative heat loss term at zero using Buildings.Utilities.Math.Functions.smoothMax with a transition width of 0.001 W/m2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 5. `Buildings.Utilities.Diagnostics.AssertInequality`

- **File**: [AssertInequality.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Diagnostics/AssertInequality.mo)
- **Summary**: Inverted inequality in AssertInequality documentation
- **Issue**: The documentation stated that an assertion is triggered when u1 > u2 - threShold, which is the mathematical negation of the implemented violation condition u1 <= u2 - threShold.
- **Fix**: Updated the inequality in the documentation info section to state that the assertion is triggered if u1 <= u2 - threShold and t > t0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 6. `Buildings.Utilities.IO.BCVTB.BaseClasses.FluidInterface`

- **File**: [FluidInterface.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/IO/BCVTB/BaseClasses/FluidInterface.mo)
- **Summary**: Unpropagated regularization parameter m_flow_small in FluidInterface
- **Issue**: Public parameter m_flow_small was declared on FluidInterface for low-flow regularization but was never propagated to the enthalpy flow rate sensor totEntFloRat.
- **Fix**: Propagated m_flow_small to totEntFloRat via each final m_flow_small=m_flow_small.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 7. `Buildings.Utilities.IO.BCVTB.From_degC`

- **File**: [From_degC.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/IO/BCVTB/From_degC.mo)
- **Summary**: Inverted temperature conversion direction in From_degC documentation
- **Issue**: The documentation stated that From_degC converts the input from Kelvin to degree Celsius, whereas the block converts from degree Celsius to Kelvin.
- **Fix**: Updated the documentation info section to state that the block converts the input from degree Celsius to Kelvin.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 8. `Buildings.Utilities.IO.Files.JSONWriter`

- **File**: [JSONWriter.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/IO/Files/JSONWriter.mo)
- **Summary**: Missing JSON output when customTime equals simulation start time
- **Issue**: When outputTime was set to OutputTime.Custom and customTime equaled the simulation start time, the condition time >= customTime was already true at initialization and never transitioned from false to true, leaving an empty JSON file.
- **Fix**: Recorded the simulation start time in protected parameter t0 and added an initial trigger condition when customTime matches t0 within machine precision.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 9. `Buildings.Utilities.IO.Python_3_12.Functions.Examples.Exchange`

- **File**: [Exchange.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/IO/Python_3_12/Functions/Examples/Exchange.mo)
- **Summary**: Incorrect unit test assertions in Python Exchange example
- **Issue**: The unit test assertion for i1_i1 omitted abs and allowed values above 6 to pass, while the assertion for r1i1_r2 checked stale integer variable yI2[2] instead of real output yR2[2].
- **Fix**: Used abs(6 - yI1[1]) == 0 in the assertion for i1_i1 and replaced yI2[2] with yR2[2] in the assertion for r1i1_r2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 10. `Buildings.Utilities.IO.Python_3_12.Real_Real`

- **File**: [Real_Real.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/IO/Python_3_12/Real_Real.mo)
- **Summary**: Final prefix blocking per-channel flags on flaDblWri in Real_Real
- **Issue**: The final prefix on parameter flaDblWri prevented users from configuring per-channel averaging and integration flags as documented in the class description.
- **Fix**: Removed the final prefix from parameter flaDblWri while retaining its default binding fill(flag, nDblWri).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 11. `Buildings.Utilities.IO.Python_3_12.Real_Real`

- **File**: [Real_Real.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/IO/Python_3_12/Real_Real.mo)
- **Summary**: Sampling interval integration and unit consistency bug in Python Real_Real block
- **Issue**: Sampling logic tested time > 0 instead of checking whether a prior sample had occurred, which corrupted interval averages and integrals for non-zero simulation start times or delayed startTime and assigned inconsistent units to uRWri and uRWri_temp when integrating.
- **Fix**: Introduced protected discrete Boolean hasSampled to detect the first sampling instant and assigned dimensionally consistent initial and first-sample values to uRWri and uRWri_temp.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 12. `Buildings.Utilities.Math.Functions.Examples.TrapezoidalIntegration`

- **File**: [TrapezoidalIntegration.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Math/Functions/Examples/TrapezoidalIntegration.mo)
- **Summary**: One-sided assertion and formula sign error in TrapezoidalIntegration example
- **Issue**: The validation assertion omitted abs on y - 286.0, allowing any value below 286 to pass silently, and the comment and documentation gave the integrand formula as -2*x^2 - 72 instead of -2*x^2 + 72.
- **Fix**: Wrapped y - 286.0 in abs in the assertion statement and corrected -2*x^2 - 72 to -2*x^2 + 72 in the code comment and documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 13. `Buildings.Utilities.Math.Functions.besselY0`

- **File**: [besselY0.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Math/Functions/besselY0.mo)
- **Summary**: Missing domain check and erroneous negative-x evaluation in besselY0
- **Issue**: Function besselY0 lacked a positivity assertion on x and evaluated abs(x) in its branch condition and asymptotic expansion, silently returning +Y0(|x|) for x <= -8 where Y0(x) is complex-valued.
- **Fix**: Added an assertion requiring x > 0 and replaced abs(x) with x in the branch condition and asymptotic expansion.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 14. `Buildings.Utilities.Math.Functions.besselY1`

- **File**: [besselY1.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Math/Functions/besselY1.mo)
- **Summary**: Missing domain check and erroneous negative-x evaluation in besselY1
- **Issue**: Function besselY1 lacked a positivity assertion on x, evaluated 8/abs(x) unconditionally in protected declarations, and used abs(x) and sign(x) in the asymptotic branch to silently return -Y1(|x|) for x <= -8.
- **Fix**: Added an assertion requiring x > 0, moved the evaluation of z = 8/x into the x >= 8 branch, and removed abs(x) and sign(x).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 15. `Buildings.Utilities.Math.Functions.exponentialIntegralE1`

- **File**: [exponentialIntegralE1.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Math/Functions/exponentialIntegralE1.mo)
- **Summary**: Floating-point overflow and NaN in exponentialIntegralE1 for large arguments
- **Issue**: For x >= 1, exponentialIntegralE1 evaluated polynomial(x, a2)/(polynomial(x, b2)*x*exp(x)). Because exp(x) and x^5 were evaluated in the denominator, floating-point overflow occurred in IEEE-754 double precision for x > 677.2, and Inf/Inf = NaN occurred for x > 3.66e77 instead of underflowing cleanly to zero.
- **Fix**: Divided the numerator and denominator of the x >= 1 rational approximation by x^4 to evaluate the polynomials in 1/x with reversed coefficient arrays and multiplied by exp(-x)/x. This prevents polynomial and exponential overflow and ensures clean underflow to zero for large x.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 16. `Buildings.Utilities.Math.Functions.interpolate`

- **File**: [interpolate.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Math/Functions/interpolate.mo)
- **Summary**: Out-of-bounds array indexing in interpolate for single-point tables
- **Issue**: Function interpolate indexed xd[i + 1], yd[i + 1], and d[i + 1] unconditionally with i >= 1. When size(xd, 1) == 1, this caused an out-of-bounds subscript at index 2, which was inconsistent with splineDerivatives and smoothInterpolation.
- **Fix**: Added an assertion that size(xd, 1) >= 1 and handled the size(xd, 1) == 1 case explicitly via z := yd[1] + (u - xd[1])*d[1], which evaluates to yd[1] when d is computed by splineDerivatives.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 17. `Buildings.Utilities.Math.Functions.smoothLimit`

- **File**: [smoothLimit.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Math/Functions/smoothLimit.mo)
- **Summary**: Swapped transition width deltaX and inward shift cor in smoothLimit
- **Issue**: Function smoothLimit passed l + deltaX and u - deltaX as limits with cor = deltaX/10 as the transition width instead of l + cor and u - cor with deltaX as the transition width. This clamped the output to [l + deltaX, u - deltaX], narrowed the smoothing interval by a factor of 10, inverted the limits when deltaX >= (u - l)/2, and left contradictory bounds statements in the documentation.
- **Fix**: Swapped cor and deltaX in the nested smoothMax and smoothMin calls so that the thresholds are l + cor and u - cor with transition width deltaX. Updated the documentation to state that the output is bounded in [l, u] when 0 <= deltaX <= 5*(u - l).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 18. `Buildings.Utilities.Math.InverseXRegularized`

- **File**: [InverseXRegularized.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Math/InverseXRegularized.mo)
- **Summary**: Zero regularization threshold permitted in InverseXRegularized
- **Issue**: Block InverseXRegularized declared parameter delta with min=0, allowing delta = 0 even though Functions.inverseXRegularized requires delta >= Modelica.Constants.eps and computes 1/delta.
- **Fix**: Changed the lower bound on parameter delta to min=Modelica.Constants.eps and added an initial equation asserting delta > 0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 19. `Buildings.Utilities.Math.SmoothLimit`

- **File**: [SmoothLimit.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Math/SmoothLimit.mo)
- **Summary**: Missing parameter bounds and contradictory documentation in SmoothLimit
- **Issue**: Block SmoothLimit lacked parameter bounds and initial assertions on deltaX, lower, and upper, allowing limit inversion or bound violations, and contained contradictory statements in Documentation regarding whether [lower, upper] is respected.
- **Fix**: Added min=Modelica.Constants.eps to deltaX, added initial assertions requiring upper > lower and 0 < deltaX <= 5*(upper - lower), and reconciled the bounds description in Documentation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 20. `Buildings.Utilities.Math.Splice`

- **File**: [Splice.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Math/Splice.mo)
- **Summary**: Unconstrained transition half-width deltax in Splice
- **Issue**: Block Splice placed no positive lower bound or assertion on parameter deltax. In Functions.spliceFunction, deltax = 0 caused division by zero in x/deltax and deltax < 0 inverted the u1 and u2 branches.
- **Fix**: Added min=Modelica.Constants.eps to parameter deltax and added an initial equation asserting deltax > 0.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 21. `Buildings.Utilities.Math.TrapezoidalIntegration`

- **File**: [TrapezoidalIntegration.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Math/TrapezoidalIntegration.mo)
- **Summary**: Unbound MISO input dimension nin in TrapezoidalIntegration
- **Issue**: TrapezoidalIntegration extended Modelica.Blocks.Interfaces.MISO without binding nin=N, leaving the input vector length nin at 1 while Functions.trapezoidalIntegration indexed u[1:N] with N >= 2.
- **Fix**: Changed the class restriction from model to block, bound nin=N in the extends MISO clause, added min=2 on parameter N, and asserted nin == N in initial equation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 22. `Buildings.Utilities.Plotters.BaseClasses.PartialPlotter` (**Doubt**)

- **File**: [PartialPlotter.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Plotters/BaseClasses/PartialPlotter.mo)
- **Summary**: Double application of global activationDelay in PartialPlotter
- **Issue**: When PartialPlotter inherited global activation via LocalActivation.use_activation, it read plotConfiguration.active, which already delayed activation by plotConfiguration.activationDelay, and then applied activationDelay a second time. This doubled the default activation delay and added the global delay onto local overrides.
- **Fix**: Introduced protected parameter effActivationDelay = max(0, activationDelay - plotConfiguration.activationDelay) when activation == LocalActivation.use_activation and plotConfiguration.activation == GlobalActivation.use_input, and used effActivationDelay in tActivateLast initialization and active evaluation.
- **Verification**: **Doubt**. Because Configuration.activate is a conditional BooleanInput connector in Configuration.mo outside this slice, Modelica forbids referencing plotConfiguration.activate in equations. Subtracting plotConfiguration.activationDelay fixes the default delay and all local overrides with activationDelay >= plotConfiguration.activationDelay, while a local override strictly smaller than a positive global activationDelay still waits plotConfiguration.activationDelay unless Configuration.mo exposes an undelayed Boolean variable.

## 23. `Buildings.Utilities.Plotters.Examples.BaseClasses.CoolingCoilValve`

- **File**: [CoolingCoilValve.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Plotters/Examples/BaseClasses/CoolingCoilValve.mo)
- **Summary**: Affine Fahrenheit conversion applied to temperature difference TOutDelta in CoolingCoilValve
- **Issue**: Parameter TOutDelta represents a 2 degF hysteresis temperature difference below TOutCooCut, but was converted as an absolute Fahrenheit temperature via 2*(5/9) - 32*(5/9) + 273.15 = 256.48 K instead of 2*(5/9) = 1.11 K. This set the outdoor air cooling lockout threshold uLow to 26.67 K (-246.5 degC) instead of 282.04 K (8.89 degC).
- **Fix**: Changed the default value of TOutDelta to 2*(5/9) while retaining its public type Modelica.Units.SI.Temperature so that existing modifiers such as TOutDelta(displayUnit="degC") in ControlsVerification_CoolingCoilValve remain compatible.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 24. `Buildings.Utilities.Psychrometrics.Functions.BaseClasses.Examples.WaterVaporPressureDerivativeCheck`

- **File**: [WaterVaporPressureDerivativeCheck.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Psychrometrics/Functions/BaseClasses/Examples/WaterVaporPressureDerivativeCheck.mo)
- **Summary**: Unphysical mass fraction trajectory crossing X_w = 1 pole in WaterVaporPressureDerivativeCheck
- **Issue**: In WaterVaporPressureDerivativeCheck, X_w = 1.001 + 0.999/2*time^3 swept [0.5015, 1.5005] over time in [-1, 1], crossing the division-by-zero singularity at X_w = 1 and exceeding the MassFraction upper bound of 1.
- **Fix**: Changed the test input equation to X_w = 0.5 + 0.499*time^3 so that X_w sweeps [0.001, 0.999] over time in [-1, 1].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 25. `Buildings.Utilities.Psychrometrics.Functions.TDewPoi_pW`

- **File**: [TDewPoi_pW.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Psychrometrics/Functions/TDewPoi_pW.mo)
- **Summary**: Truncated nonlinear solver upper bracket u_max = 400 K in TDewPoi_pW
- **Issue**: Function TDewPoi_pW called solveOneNonlinearEquation with upper bracket u_max = 400 K (126.85 degC), causing solver bracketing failure for valid inputs in the documented correlation range up to 200 degC (473.15 K). Its class description string also stated the inverse operation.
- **Fix**: Increased u_max from 400 to 500 in solveOneNonlinearEquation to bracket the full 0 degC to 200 degC validity range and corrected the function description strings.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 26. `Buildings.Utilities.Psychrometrics.Functions.pW_X`

- **File**: [pW_X.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Psychrometrics/Functions/pW_X.mo)
- **Summary**: MassFraction bound violation and removable singularity in pW_X
- **Issue**: Function pW_X computed intermediate dry-air humidity ratio x_w = X_w/(1 - X_w) typed as Modelica.Units.SI.MassFraction (max=1), violating variable bounds whenever X_w > 0.5 and introducing a removable singularity at X_w = 1.
- **Fix**: Removed the intermediate MassFraction variable x_w and evaluated the algebraically equivalent total-air expression p_w := p*X_w/(0.62198*(1 - X_w) + X_w).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 27. `Buildings.Utilities.Psychrometrics.TWetBul_TDryBulPhi`

- **File**: [TWetBul_TDryBulPhi.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Psychrometrics/TWetBul_TDryBulPhi.mo)
- **Summary**: Inconsistent sub-freezing saturation pressure and unguarded fractional power in TWetBul_TDryBulPhi
- **Issue**: When approximateWetBulb is false, TWetBul_TDryBulPhi computed XiDryBul using saturationPressureLiquid(TDryBul), which is only valid above 273.16 K and contradicts X_pTphi, Phi_pTX, and TWetBul_TDryBulXi below freezing. When approximateWetBulb is true, rh_per was unguarded against slight negative solver excursions of phi before evaluating rh_per^(1.5).
- **Fix**: Replaced saturationPressureLiquid(TDryBul) with saturationPressure(TDryBul) in the XiDryBul calculation and clamped rh_per using noEvent(max(0, 100*phi)) in the approximateWetBulb branch.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 28. `Buildings.Utilities.Psychrometrics.TWetBul_TDryBulXi`

- **File**: [TWetBul_TDryBulXi.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Psychrometrics/TWetBul_TDryBulXi.mo)
- **Summary**: Unguarded fractional power rh_per^(1.5) for slightly negative Xi[iWat] in TWetBul_TDryBulXi
- **Issue**: When approximateWetBulb is true, TWetBul_TDryBulXi computed rh_per directly from Xi[iWat] and evaluated rh_per^(1.5). Because moist-air media such as Buildings.Media.Air permit tiny negative values of Xi[1] down to -1e-5 during numerical integration, negative excursions of Xi[iWat] made rh_per negative and triggered a real-exponent domain error.
- **Fix**: Clamped rh_per to be non-negative via noEvent(max(0, ...)) when approximateWetBulb is true so that solver excursions of Xi[iWat] below zero do not violate rh_per(min=0) or cause domain errors in rh_per^(1.5).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 29. `Buildings.Utilities.Psychrometrics.hSat_pTSat`

- **File**: [hSat_pTSat.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Psychrometrics/hSat_pTSat.mo)
- **Summary**: Overdetermined binding equation on RealInput connector p in hSat_pTSat
- **Issue**: The input connector p in hSat_pTSat was declared with a binding equation equal to 101325. In a Modelica model or block, a binding equation on a RealInput connector adds a local equation and makes any model that connects an external pressure signal to p structurally overdetermined.
- **Fix**: Changed hSat_pTSat from model to block and replaced the binding equation on RealInput p with start=101325.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 30. `Buildings.Utilities.Psychrometrics.pW_X`

- **File**: [pW_X.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Psychrometrics/pW_X.mo)
- **Summary**: Invalid upper bound max=1 on dry-air humidity ratio x_w in pW_X
- **Issue**: The dry-air humidity ratio x_w, defined as X_w/(1 - X_w), was declared as Modelica.Units.SI.MassFraction with max=1 even though input X_w allows total-air water mass fractions up to 0.99999. Whenever X_w exceeds 0.5, x_w exceeds 1 and violates the upper bound.
- **Fix**: Changed the max attribute on output x_w from 1 to Modelica.Constants.inf.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 31. `Buildings.Utilities.Time.CalendarTime`

- **File**: [CalendarTime.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Time/CalendarTime.mo)
- **Summary**: Off-by-one lastYear definition and yearIndex array bound check in CalendarTime
- **Issue**: In CalendarTime, lastYear was computed from size(timeStampsNewYear, 1) as 2051 rather than from size(isLeapYear, 1) as 2050, and the runtime assertion checked yearIndex against size(timeStampsNewYear, 1) instead of size(isLeapYear, 1), permitting out-of-bounds indexing of isLeapYear[41] and timeStampsNewYear[42].
- **Fix**: Defined lastYear from size(isLeapYear, 1) so that lastYear equals 2050, updated the yearRef and yearIndex bound checks accordingly, guarded isLeapYear indexing with min(yearIndex, size(isLeapYear, 1)), and updated the supported year range in the documentation to 2050.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 32. `Buildings.Utilities.Time.CalendarTime`

- **File**: [CalendarTime.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Time/CalendarTime.mo)
- **Summary**: Off-by-one timeStampsNewYear index for reference years 2024 to 2050 in CalendarTime
- **Issue**: In CalendarTime, the branch for reference year 2024 repeated timeStampsNewYear[14] from 2023, shifting all reference years from 2024 to 2050 backward by one year and applying wrong leap-year and weekday offsets.
- **Fix**: Updated the initial algorithm branches for years 2024 through 2050 to assign timeStampsNewYear[15] through timeStampsNewYear[41].
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 33. `Buildings.Utilities.Time.CalendarTime`

- **File**: [CalendarTime.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/Utilities/Time/CalendarTime.mo)
- **Summary**: Sample start misalignment and missing eps_time rounding guard in CalendarTime
- **Issue**: In CalendarTime, hourSampleStart and daySampleStart placed offset outside integer rounding and omitted timOff, misaligning hourly and daily sample triggers for negative offset values and for UnixTimeStampGMT with non-zero time zones. In addition, the sampled expressions for hour, daysSinceEpoch, and day lacked the eps_time rounding guard used by month and year rollover checks, allowing day to evaluate to zero on slight negative floating-point drift at midnight.
- **Fix**: Aligned hourSampleStart and daySampleStart with local time using floor((time + offset + timOff)/3600)*3600 - offset - timOff and floor((time + offset + timOff)/(3600*24))*3600*24 - offset - timOff, and added eps_time inside floor when sampling hour, daysSinceEpoch, and day.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

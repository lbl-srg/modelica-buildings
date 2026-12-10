# Physics and Mathematics Bug Report for `Buildings.BoundaryConditions`

This report documents 14 physics, mathematics, dimensional, and control issues identified and corrected across 14 Modelica files in `Buildings.BoundaryConditions`. Independent verification was performed using separate LLM models (`pro` and `flash`) alongside OpenModelica `checkModel` validation.

## 1. `Buildings.BoundaryConditions.GroundTemperature.BaseClasses.surfaceTemperature`

- **File**: [surfaceTemperature.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/BoundaryConditions/GroundTemperature/BaseClasses/surfaceTemperature.mo)
- **Summary**: Season inversion, division by zero, and half-day phase offset in n-factor sinusoidal fit
- **Issue**: The function computed the sinusoidal phase lag corSinPha using single-argument atan(C2/C1) + pi/2, which restricts the phase lag to (0, 182.5 days), shifts the annual surface temperature sinusoid by half a year whenever C1 > 0 such as in Southern Hemisphere climates, and divides by zero when C1 == 0. In addition, TAirDayMea integrated over [day, day + 1] while C1 and C2 evaluated cos(freq*day) and sin(freq*day) at day, introducing a -0.5 day phase offset.
- **Fix**: Integrated TAirDayMea over [day - 1, day], evaluated the discrete Fourier sums C1 and C2 at the interval midpoints freq*(day - 0.5), and computed corSinPha with four-quadrant Modelica.Math.atan2(-C1, C2) wrapped to [0, 2*pi) with a zero-amplitude fallback to cliCon.sinPha.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 2. `Buildings.BoundaryConditions.GroundTemperature.UndisturbedSoilTemperature`

- **File**: [UndisturbedSoilTemperature.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/BoundaryConditions/GroundTemperature/UndisturbedSoilTemperature.mo)
- **Summary**: Factor-of-two error in documented definition of surface temperature amplitude A_s
- **Issue**: The documentation defined the surface temperature amplitude A_s as the peak-to-peak annual range (max - min), whereas the model equation multiplies TSurAmp directly by sin(...) without a factor of 0.5 so that TSurAmp is the semi-amplitude (max - min)/2.
- **Fix**: Updated the definition of A_s in the documentation info section from (max - min) to (max - min)/2.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 3. `Buildings.BoundaryConditions.SolarGeometry.BaseClasses.IncidenceAngle`

- **File**: [IncidenceAngle.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/BoundaryConditions/SolarGeometry/BaseClasses/IncidenceAngle.mo)
- **Summary**: Inverted roof tilt angle in parameter description of til
- **Issue**: The description string of parameter til stated til=180 for roof, which is inverted by 180 degrees relative to the incidence angle equation and Buildings.Types.Tilt where til=0 corresponds to ceilings and roofs and til=180 degrees corresponds to floors.
- **Fix**: Updated the description string of parameter til to state til=0 for ceilings and roofs and til=180 for floors.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 4. `Buildings.BoundaryConditions.SolarGeometry.BaseClasses.SolarAzimuth`

- **File**: [SolarAzimuth.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/BoundaryConditions/SolarGeometry/BaseClasses/SolarAzimuth.mo)
- **Summary**: Division by zero at solar zenith, nadir, and geographic poles in SolarAzimuth
- **Issue**: The ratio tmp divided by cos(lat)*sin(zen) without guarding against zero, causing a 0/0 division-by-zero singularity when the sun passes through the zenith (zen = 0) or nadir (zen = pi) in tropical latitudes or when abs(lat) = pi/2.
- **Fix**: Bounded the non-negative denominator cos(lat)*sin(zen) away from zero using Buildings.Utilities.Math.Functions.smoothMax with lower bound 1e-10 and transition width 1e-11.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 5. `Buildings.BoundaryConditions.SolarIrradiation.BaseClasses.DiffusePerez`

- **File**: [DiffusePerez.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/BoundaryConditions/SolarIrradiation/BaseClasses/DiffusePerez.mo)
- **Summary**: Negative Perez sky diffuse solar irradiance on downward-inclined surfaces
- **Issue**: The Perez sky diffuse irradiance HSkyDifTil was not bounded from below at zero, allowing negative sky diffuse irradiance on downward-inclined surfaces under overcast skies when briCof2 < 0 and slight negative undershoot on horizontal floors near sunrise and sunset.
- **Fix**: Bounded HSkyDifTil from below at zero using max(0, ...).
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 6. `Buildings.BoundaryConditions.SolarIrradiation.BaseClasses.SkyClearness`

- **File**: [SkyClearness.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/BoundaryConditions/SolarIrradiation/BaseClasses/SkyClearness.mo)
- **Summary**: Mislabeled input connector description for HDirNor in SkyClearness
- **Issue**: Input connector HDirNor had the description string Horizontal global solar radiation, contradicting Perez's sky clearness formula in the equation section which requires direct normal solar radiation.
- **Fix**: Updated the description string of input connector HDirNor to Direct normal solar radiation.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 7. `Buildings.BoundaryConditions.SolarIrradiation.DirectTiltedSurface`

- **File**: [DirectTiltedSurface.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/BoundaryConditions/SolarIrradiation/DirectTiltedSurface.mo)
- **Summary**: Missing horizon check allows direct beam solar irradiation when sun is below horizon
- **Issue**: DirectTiltedSurface checked only cos(incAng) > 0 without checking whether the sun is above the horizon (weaBus.solZen < pi/2), allowing positive interpolated HDirNor before sunrise and after sunset to produce unphysical upward direct beam irradiation on horizontal floors and tilted surfaces.
- **Fix**: Added a cosine check on weaBus.solZen and gated the output direct irradiation H smoothly to zero for cos(weaBus.solZen) <= 0 using Buildings.Utilities.Math.Functions.regStep with transition width 1e-4.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 8. `Buildings.BoundaryConditions.SolarIrradiation.GlobalPerezTiltedSurface` (**Doubt**)

- **File**: [GlobalPerezTiltedSurface.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/BoundaryConditions/SolarIrradiation/GlobalPerezTiltedSurface.mo)
- **Summary**: Missing conditional output connectors HSkyDifTil and HGroDifTil on GlobalPerezTiltedSurface
- **Issue**: Public boolean parameters outSkyCon and outGroCon were declared on GlobalPerezTiltedSurface and propagated to subcomponent HDifTil, but the corresponding conditional output connectors HSkyDifTil and HGroDifTil and their connect statements were omitted.
- **Fix**: Added conditional RealOutput connectors HSkyDifTil if outSkyCon and HGroDifTil if outGroCon and connected HDifTil.HSkyDifTil and HDifTil.HGroDifTil to them.
- **Verification**: **Doubt**. Adding conditional RealOutput connectors HSkyDifTil and HGroDifTil extends the public interface when outSkyCon=true or outGroCon=true, although all existing instantiations with default false or unconnected outputs remain valid.

## 9. `Buildings.BoundaryConditions.WeatherData.BaseClasses.CheckPressure`

- **File**: [CheckPressure.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/BoundaryConditions/WeatherData/BaseClasses/CheckPressure.mo)
- **Summary**: Minimum atmospheric pressure bound PMin set to 3100 Pa instead of 31000 Pa
- **Issue**: Constant PMin was set to 3100 Pa instead of the documented 31000 Pa, permitting unphysical station pressures below the saturation vapor pressure of liquid water within the allowed dry-bulb temperature range.
- **Fix**: Changed constant PMin from 3100 Pa to 31000 Pa to match the documentation and physical atmospheric bounds.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 10. `Buildings.BoundaryConditions.WeatherData.BaseClasses.ConvertTime`

- **File**: [ConvertTime.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/BoundaryConditions/WeatherData/BaseClasses/ConvertTime.mo)
- **Summary**: Weather data time bounds assertions check global time instead of modTim and allow 1800 s overrun
- **Issue**: The non-periodic weather data bounds assertions checked global simulation time instead of the input connector modTim, and comparing time - weaDatEndTim against shiftSolarRad allowed simulation time in ReaderTMY3 to exceed weaDatEndTim by up to 1800 s without triggering an error.
- **Fix**: Updated both bounds assertions to validate input modTim against weaDatStaTim - epsTim and weaDatEndTim + shiftSolarRad + epsTim with epsTim = 1e-3 s.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 11. `Buildings.BoundaryConditions.WeatherData.BaseClasses.PartialConvertTime`

- **File**: [PartialConvertTime.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/BoundaryConditions/WeatherData/BaseClasses/PartialConvertTime.mo)
- **Summary**: Non-zero start time ignored in periodic wrapping and asymmetric modulo check in PartialConvertTime
- **Issue**: Periodic time wrapping ignored non-zero weaDatStaTim by mapping calTimAux into [0, lenWea] instead of [weaDatStaTim, weaDatEndTim], and canRepeatWeatherFile used abs(mod(lenWea, 365*24*3600)) < 1E-2 which fails when lenWea rounds slightly below a multiple of one year and divides by zero when lenWea == 0.
- **Fix**: Anchored k, tNext, and calTimAux at weaDatStaTim and weaDatEndTim, guarded division by lenWea when canRepeatWeatherFile is false, and replaced the mod check with a symmetric positive-multiple check on lenWea.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 12. `Buildings.BoundaryConditions.WeatherData.BaseClasses.SourceSelectorRadiation`

- **File**: [SourceSelectorRadiation.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/BoundaryConditions/WeatherData/BaseClasses/SourceSelectorRadiation.mo)
- **Summary**: Negative cos(zen) below horizon violates horizontal solar radiation conservation in SourceSelectorRadiation
- **Issue**: In Input_HDirNor_HDifHor and Input_HDirNor_HGloHor modes, HDirNor_in_internal*cos(zen) used signed cos(zen), causing negative horizontal beam contributions when zen > pi/2 that yielded HGloHor < HDifHor or HDifHor > HGloHor.
- **Fix**: Bounded cos(zen) and input irradiances from below at zero using max(0, ...) when computing HGloHor in Input_HDirNor_HDifHor mode and HDifHor in Input_HDirNor_HGloHor mode.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 13. `Buildings.BoundaryConditions.WeatherData.BaseClasses.getHeaderElementTMY3`

- **File**: [getHeaderElementTMY3.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/BoundaryConditions/WeatherData/BaseClasses/getHeaderElementTMY3.mo)
- **Summary**: Off-by-one initialization nexInd := 1 in getHeaderElementTMY3
- **Issue**: Initializing nexInd := 1 instead of 0 before the comma-finding loop dropped the first character of the returned token when position == 1 and skipped a leading comma on lines with an empty first field.
- **Fix**: Initialized nexInd := 0 prior to the delimiter search loop.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

## 14. `Buildings.BoundaryConditions.WeatherData.BaseClasses.getLatitudeTMY3`

- **File**: [getLatitudeTMY3.mo](file:///home/mwetter/git/modelica-buildings-reviewAux/Buildings/BoundaryConditions/WeatherData/BaseClasses/getLatitudeTMY3.mo)
- **Summary**: Latitude bounds assertion checks 180 degrees instead of 90 degrees
- **Issue**: The assertion in getLatitudeTMY3 checks abs(lat) <= Modelica.Constants.pi + Modelica.Constants.eps, which allows latitudes up to 180 degrees in magnitude instead of the geographic latitude bound of 90 degrees. Consequently, swapped latitude and longitude values in a weather file header pass validation and invert cos(lat) in solar geometry calculations.
- **Fix**: Changed the upper bound in the assertion for abs(lat) from Modelica.Constants.pi + Modelica.Constants.eps to Modelica.Constants.pi/2 + Modelica.Constants.eps.
- **Verification**: Confirmed physically and mathematically by independent LLM verification and OpenModelica model checking.

within Buildings.Fluid.Storage.Ice.BaseClasses;
function calculateLMTDStar
  "This function calculates the log mean temperature difference for the ice storage unit"
  extends Modelica.Icons.Function;
  input Modelica.Units.SI.Temperature TIn "Inlet temperature";
  input Modelica.Units.SI.Temperature TOut "Outlet temperature";

  input Modelica.Units.SI.Temperature TFre = 273.15
    "Freezing temperature of water or the latent energy storage material";
  input Modelica.Units.SI.TemperatureDifference dT_nominal = 10
     "Nominal temperature difference";

  output Real lmtd
    "Normalized LMTD";

protected
  constant Modelica.Units.SI.TemperatureDifference dT_min=0.01
    "Small temperature difference, used for regularization";
  Real dTif "Inlet to freezing temperature difference";
  Real dTof "Outlet to freezing temperature difference";
  Real z "Normalized difference for Padé-Taylor expansion near dTif = dTof";
  Real z2 "Square of z";
  Real eps = 1E-04 "Small tolerance";
algorithm
  dTif := Buildings.Utilities.Math.Functions.smoothMax(
    x1 = abs(TIn - TFre),
    x2 = dT_min,
    deltaX = eps);
  dTof := Buildings.Utilities.Math.Functions.smoothMax(
    x1 = abs(TOut - TFre),
    x2 = dT_min,
    deltaX = eps);

  z := (dTif - dTof)/(dTif + dTof);
  z2 := z*z;
  if z2 < 1E-4 then
    lmtd := (0.5*(dTif + dTof)/(1 + z2*(1/3 + z2*(1/5 + z2/7))))/dT_nominal;
  else
    lmtd := ((dTif - dTof)/Modelica.Math.log(dTif/dTof))/dT_nominal;
  end if;

  annotation (
  smoothOrder=1, Documentation(info="<html>
<p>
This subroutine calculates the log mean temperature difference for the detailed ice storage unit.
The temperature difference is non-dimensionalized using a nominal temperature difference of 10 Kelvin.
This value must be used when obtaining the curve fit coefficients.
</p>
<p>
The log mean temperature difference is calculated using
</p>
<p align=\"center\" style=\"font-style:italic;\">
    T<sub>lmtd</sub><sup>*</sup> = T<sub>lmtd</sub>/T<sub>nom</sub>
</p>
<p align=\"center\" style=\"font-style:italic;\">
 T<sub>lmtd</sub> = (T<sub>in</sub> - T<sub>out</sub>)/ln((T<sub>in</sub> - T<sub>fre</sub>)/(T<sub>out</sub> - T<sub>fre</sub>))
</p>
<p>
where <i>T<sub>in</sub></i> is the inlet temperature, <i>T<sub>out</sub></i> is the outlet temperature,
<i>T<sub>fre</sub></i> is the freezing temperature
and <i>T<sub>nom</sub></i> is a nominal temperature difference of 10 Kelvin.
</p>
</html>", revisions="<html>
<ul>
<li>
November 25, 2026, by Michael Wetter:<br/>
Replaced singular logarithm clamping with a smooth symmetric series expansion around <code>dTif = dTof</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
</li>
<li>
December 8, 2021, by Yangyang Fu:<br/>
First implementation.
</li>
</ul>
</html>"));
end calculateLMTDStar;
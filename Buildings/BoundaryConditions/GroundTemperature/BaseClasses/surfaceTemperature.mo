within Buildings.BoundaryConditions.GroundTemperature.BaseClasses;
function surfaceTemperature
  "Function to correct the climatic constants using <i>n</i>-factors"
  extends Modelica.Icons.Function;

  input ClimaticConstants.Generic cliCon
    "Surface temperature climatic conditions";
  input Real nFacTha "Thawing n-factor (TAir > 0degC)";
  input Real nFacFre "Freezing n-factor (TAir <= 0degC)";
  output ClimaticConstants.Generic corCliCon
    "Corrected surface temperature climatic conditions";

protected
  constant Integer Year=365 "Year period in days";
  constant Integer secInDay = 24 * 60 * 60 "Seconds in a day";
  constant Modelica.Units.SI.Angle pi=Modelica.Constants.pi;
  constant Modelica.Units.SI.Temperature TFre=273.15
    "Freezing temperature of water";
  constant Real freq = 2 * pi / Year "Year frequency in rad/days";
  parameter Modelica.Units.SI.Temperature TAirDayMea[Year]={cliCon.TSurMea +
      cliCon.TSurAmp/freq*(cos(freq*(cliCon.sinPha/secInDay - (day - 1))) - cos(freq*
      (cliCon.sinPha/secInDay - day))) for day in 1:Year}
    "Daily mean air temperature (surface = 0 from uncorrected climatic constants)";

  Modelica.Units.SI.TemperatureDifference corTSurAmp
    "Surface temperature amplitude";

  Modelica.Units.SI.Temperature TSurDayMea[Year]
    "Daily mean corrected surface temperature";
  Modelica.Units.SI.Temperature corTSurMea
    "Mean annual surface temperature";

  Real C1 "Coefficient for phase lag of soil surface temperature";
  Real C2 "Coefficient for phase lag of soil surface temperature";
  Modelica.Units.SI.Duration corSinPha(displayUnit="d")
    "Phase lag of soil surface temperature";

algorithm
  TSurDayMea[:]:={if TAirDayMea[day] > TFre then (TFre + (TAirDayMea[day] -
    TFre)*nFacTha) else (TFre + (TAirDayMea[day] - TFre)*nFacFre) for day in 1:
    Year};
  corTSurMea:=sum(TSurDayMea)/Year;
  C1 := sum({TSurDayMea[day]*cos(freq*(day - 0.5)) for day in 1:Year});
  C2 := sum({TSurDayMea[day]*sin(freq*(day - 0.5)) for day in 1:Year});
  if abs(C1) < Modelica.Constants.eps and abs(C2) < Modelica.Constants.eps then
    corSinPha := cliCon.sinPha;
  else
    corSinPha := mod(Modelica.Math.atan2(-C1, C2), 2*pi)*secInDay/freq;
  end if;
  corTSurAmp:=2/Year .* (C1^2 + C2^2)^0.5;
  // Analytical mean by integrating undisturbed soil temperature formula
  corCliCon := ClimaticConstants.Generic(
    TSurMea = corTSurMea,
    TSurAmp = corTSurAmp,
    sinPha = corSinPha);

  annotation (Documentation(revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Corrected daily integration bounds for <code>TAirDayMea</code>, midpoint evaluation of <code>C1</code> and <code>C2</code>, and four-quadrant phase calculation of <code>corSinPha</code> using <code>Modelica.Math.atan2</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
August 30, 2024, by Michael Wetter:<br/>
Removed wrong <code>parameter</code> declaration on a protected variable which causes an error in
Dymola 2025x beta1.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/3978\">#3978</a>.
</li>
<li>
October 17, 2021, by Baptiste Ravache:<br/>
Declare record parameters to avoid translation error in OpenModelica.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/2698\">issue 2698</a>.
</li>
<li>
May 19, 2021, by Baptiste Ravache:<br/>
First implementation.
</li>
</ul>
</html>", info="<html>
<p>
This function corrects the surface temperature climatic constants
by applying <i>n</i>-factors with the methodology prescribed in the
<i>District Cooling Guide</i> (ASHRAE, 2013).
</p>
<p>
<i>n</i>-factors corresponds to the ratio of freezing (/thawing) degree
days or index between the air and the ground surface and can
be used to couple the air and ground surface temperatures.<br>
For example, a freezing <i>n</i>-factor of 1.35 means that during the
freezing season, the daily average ground surface temperature is
on average 1.35 times colder than the air (using the freezing
temperature of water as a reference).<br>
In its guide, ASHRAE suggests to first apply the <i>n</i>-factors to the
uncorrected ground temperature at zero burial depth, and to fit a
new sinusoidal curve to the result.
<br>
In this function, the freezing <i>n</i>-factor is applied to days where
the daily mean air temperature is below the freezing temperature (0degC),
whereas the thawing <i>n</i>-factor is applied to the remaining days.
</p>
<p align=\"center\" style=\"font-style:italic;\">
  T<sub>ground</sub> - T<sub>freezing</sub> = &eta;<sub>freezing</sub> * (T<sub>air</sub> - T<sub>freezing</sub>) &nbsp; if T<sub>air</sub> &lt;= T<sub>freezing</sub><br>
  T<sub>ground</sub> - T<sub>freezing</sub> = &eta;<sub>thawing</sub> * (T<sub>air</sub> - T<sub>freezing</sub>) &nbsp;  if T<sub>air</sub> &gt; T<sub>freezing</sub>
</p>
<p>
The sinusoidal curve is then fitted using the analytical solution
proposed in Appendix B of the District Heating Guide.
</p>
<p>
<i>n</i>-factors are specific to a climate and surface cover, and should be
extrapolated from other sites with caution. As a first approximation,
tabulated values of <i>n</i>-factors are available in Lunardini (1981) and
Freitag and McFadden (1997).
</p>


<h4>References</h4>
<p>
ASHRAE (2013). <i>District Cooling Guide</i>. ASHRAE, Atlanta, GA.<br>
ASHRAE (2013). <i>District Heating Guide</i>. ASHRAE, Atlanta, GA.<br>
D.W. Riseborough (2003). <i>Thawing and freezing indices in the active layer</i>. Proceedings of the 8th International Conference on Permafrost, Swets &amp; Zeitlinger.<br>
V.J. Lunardini (1981). <i>Heat Transfer in Cold Climates</i>. Van Nostrand Reinhold Company.<br>
D.R. Freitag and T. McFadden (1997). <i>Introduction to Cold Regions Engineering</i>. American Society of Civil Engineers.

</p>

</html>"));
end surfaceTemperature;

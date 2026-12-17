within Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils;
record BACTrilliumSeriesTRF1010dashC80Fdash17E
  "Data record for the finned dry coil from BAC_TrilliumSeries_TRF_1010_C80F_17E"
  extends Modelica.Icons.Record;

  parameter Modelica.Units.SI.Temperature T_a1_nominal=313.15
    "Nominal inlet temperature of the process fluid in the primary loop";
  parameter Modelica.Units.SI.Temperature T_a2_nominal=298.15
    "Nominal inlet temperature of the air in the secondary loop";
  parameter Modelica.Units.SI.MassFlowRate m1_flow_nominal=16.73
    "Nominal mass flow rate of the process fluid in the primary loop";
  parameter Modelica.Units.SI.MassFlowRate m2_flow_nominal=32.5
    "Nominal mass flow rate of the air in the secondary loop";
  parameter Modelica.Units.SI.HeatFlowRate Q_flow_nominal=350000
    "Nominal heat flow rate (positive for heat transfer from medium 1 to medium 2)";
  parameter Modelica.Units.SI.Pressure dp2_nominal(displayUnit="Pa")=300
    "Nominal pressure drop on the secondary air side";

  annotation (
  defaultComponentPrefixes = "parameter",
  defaultComponentName = "per",
  Documentation(revisions="<html>
<ul>
<li>
December 14, 2026, by Weiping Huang:<br/>
Added default parameter values and documentation of their sources.
</li>
<li>
December 14, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>", info="<html>
<p>
Record containing nominal parameters for the finned dry coil of the
Baltimore Aircoil Company (BAC) TrilliumSeries&reg; Adiabatic Cooler
TRF 1010 C80F*17E.
</p>
<h4>Where the default values come from</h4>
<p>
The manufacturer BAC tends to keep the detailed design and performance data of
its finned coils, fans, and pads proprietary (such data are not published in the
product literature). Therefore, some of the default values below had to be
obtained from other sources, in this case the European certification program
for dry coolers (EN 1048:2014), together with calculations based on the
published BAC product overview.
</p>
<ul>
<li>
<i>T_a1_nominal = 313.15 K (40&deg;C)</i> and <i>T_a2_nominal = 298.15 K (25&deg;C)</i>:
Because BAC does not publish the nominal coil rating conditions, these values
are taken from the rating conditions specified by the European certification
program for dry coolers (EN 1048:2014), which specifies an entering water
temperature of <i>40&deg;C</i> and an entering air temperature of <i>25&deg;C</i>.
</li>
<li>
<i>Q_flow_nominal = 350000 W</i>:
The BAC web overview states that the TrilliumSeries Adiabatic Cooler TRF
covers a thermal power range of <i>350 kW to 1600 kW</i>. The smallest model,
such as the 1010 with 4 fans, is therefore taken to have the nominal thermal
power of <i>350 kW</i>.
</li>
<li>
<i>m1_flow_nominal = 16.73 kg/s</i>:
This is calculated from the nominal thermal power <i>Q_flow_nominal = 350 kW</i>,
the specific heat capacity of water <i>c<sub>p</sub> = 4184 J/(kg &middot; K)</i>,
and the water temperature difference of <i>5 K</i> between the entering water
temperature of <i>40&deg;C</i> and the leaving water temperature of <i>35&deg;C</i>
from the European certification program (EN 1048:2014), i.e.
<i>m&#775;<sub>1</sub> = 350000 / 4184 / 5 = 16.73 kg/s</i>.
</li>
<li>
<i>m2_flow_nominal = 32.5 kg/s</i>:
The BAC web overview states a nominal air flow of <i>27.1 m<sup>3</sup>/s</i>.
Assuming an air density of <i>1.2 kg/m<sup>3</sup></i>, this corresponds to a
nominal air mass flow rate of
<i>m&#775;<sub>2</sub> = 27.1 &times; 1.2 = 32.5 kg/s</i>.
</li>
<li>
<i>dp2_nominal = 300 Pa</i>:
This value comes from a back-calculation of matching the fan curve to a known
value of the fan power. The TRF brochure states that the unit has 4 fans with a
total power of <i>17 hp</i>, i.e. <i>4.25 hp = 3169 W</i> per fan. Matching the
full fan curve of the ebm-papst axial fans used on this unit to this fan power
yields an approximate full system air-side pressure drop of about <i>300 Pa</i>.
</li>
</ul>
<h4>Typical use</h4>
<p>
This record may be used to assign nominal performance data of a dry coil
using a declaration such as:
</p>
<pre>
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectDry indDryEvaCoo(
    redeclare package Medium = Medium,
    per(T_a1_nominal=313.15,
        T_a2_nominal=298.15,
        m1_flow_nominal=16.73,
        m2_flow_nominal=32.5,
        Q_flow_nominal=350000,
        dp2_nominal=300));
</pre>
<p>
The nominal parameters are used to compute the heat exchanger effectiveness
and the nominal operating conditions of the coil.
</p>
<h4>References</h4>
<p>
<a href=\"https://www.baltimoreaircoil.eu/en/file-access-restriction/uploads%3Amedia%3Adocument%3ABAC_WebOverview_TRF%20cooler_EN.pdf\">
Baltimore Aircoil Company, TrilliumSeries Adiabatic Cooler TRF, web overview</a>,
December 14, 2026.
</p>
<p>
<a href=\"https://baltimoreaircoil.com/sites/default/files/2024-06/TRF_brochure_20240624.pdf\">
Baltimore Aircoil Company, TrilliumSeries Adiabatic Cooler TRF brochure</a>,
December 14, 2026.
</p>
<p>
<a href=\"https://www.eurovent-certification.com/en/third-party-certification/certification-programmes/he\">
Eurovent Certita Certification, European certification programme for heat exchangers (EN 1048:2014)</a>,
December 14, 2026.
</p>
</html>"));
end BACTrilliumSeriesTRF1010dashC80Fdash17E;

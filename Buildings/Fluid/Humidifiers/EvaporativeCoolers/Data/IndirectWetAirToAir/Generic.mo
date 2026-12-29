within Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectWetAirToAir;
record Generic
  "Generic data record for an indirect wet air-to-air evaporative cooler"
  extends Modelica.Icons.Record;

  parameter Modelica.Units.SI.MassFlowRate m1_flow_nominal=27
    "Nominal primary air mass flow rate";
  parameter Modelica.Units.SI.MassFlowRate m2_flow_nominal=30
    "Nominal secondary air mass flow rate";
  parameter Modelica.Units.SI.PressureDifference dp1_nominal=200
    "Nominal primary air pressure drop";
  parameter Modelica.Units.SI.PressureDifference dp2_nominal=150
    "Nominal secondary air pressure drop";
  parameter Buildings.Fluid.Types.HeatExchangerConfiguration configuration=Buildings.Fluid.Types.HeatExchangerConfiguration.CrossFlowUnmixed
    "Heat exchanger configuration in dry mode";
  parameter Boolean use_Q_flow_nominal=true
    "Set to true to specify Q_flow_nominal and temperatures, or to false to specify effectiveness";
  parameter Modelica.Units.SI.VolumeFlowRate VPri_flow_nominal=
    m1_flow_nominal/Buildings.Media.Air.dStp
    "Nominal primary air volume flow rate for the dry coil";
  parameter Modelica.Units.SI.VolumeFlowRate VSec_flow_nominal=
    m2_flow_nominal/Buildings.Media.Air.dStp
    "Nominal secondary air volume flow rate for the dry coil";
  parameter Modelica.Units.SI.HeatFlowRate Q_flow_nominal(fixed=use_Q_flow_nominal)=176000
    "Nominal dry-coil heat flow rate (positive from primary to secondary air)";
  parameter Modelica.Units.SI.Temperature T_a1_nominal(fixed=use_Q_flow_nominal)=308.15
    "Nominal primary inlet air temperature for the dry coil";
  parameter Modelica.Units.SI.Temperature T_a2_nominal(fixed=use_Q_flow_nominal)=298.15
    "Nominal secondary inlet air temperature for the dry coil";
  parameter Real eps_nominal(
    unit="1",
    min=0,
    max=1,
    fixed=not use_Q_flow_nominal)
    "Nominal dry heat exchanger effectiveness";
  parameter Real nPri(unit="1", min=1e-6, max=1)=0.8
    "Primary air exponent for dry-coil convective conductance";
  parameter Real nSec(unit="1", min=1e-6, max=1)=0.8
    "Secondary air exponent for dry-coil convective conductance";
  parameter Real maxEffWet(unit="1", min=0, max=1)=0.8
    "Maximum heat exchanger efficiency in wet mode";
  parameter Real effRedCof(unit="1")=0.16
    "Effectiveness reduction coefficient for primary-to-secondary flow ratio";
  parameter Real phiSecOut(unit="1", min=0, max=1)=1
    "Secondary outlet relative humidity in wet mode";
  parameter Modelica.Units.SI.Temperature TWatSpray=293.15
    "Temperature of liquid water sprayed onto the coil";
  parameter Modelica.Units.SI.Time tau=30
    "Time constant at nominal flow rate, used to size the primary air volume";
  parameter Integer numFan(min=1)=4
    "Number of fans in the fan group";
  parameter Integer numRecPum(min=1)=1
    "Number of recirculation pumps in the pump group";
  parameter Modelica.Units.SI.MassFlowRate mRecLoo_flow_nominal=1.261
    "Nominal recirculation-loop water mass flow rate for the pump group";
  parameter Modelica.Units.SI.Pressure dpRecLoo_nominal=30000
    "Recirculation-loop pressure drop at nominal water mass flow rate";
  parameter Real cycCon=4
    "Cycle of concentration for blowdown";
  parameter Modelica.Units.SI.Area basBasAre=2
    "Basin base area";
  parameter Modelica.Units.SI.Height basHei=0.5
    "Basin height";
  parameter Modelica.Units.SI.Height levTar(min=0, max=basHei)=0.5*basHei
    "Target water level in the water basin";
  parameter Modelica.Units.SI.MassFlowRate mMakUpWat_flow_nominal=1
    "Nominal makeup-water mass flow rate";
  replaceable parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Fans.EbmPapstAxibladeW3G710dashNU31dash03 perFan
    constrainedby Buildings.Fluid.Movers.Data.Generic
    "Record with performance data for one fan"
    annotation (choicesAllMatching=true);
  replaceable parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Pumps.DabFeka300 perRecPum
    constrainedby Buildings.Fluid.Movers.Data.Generic
    "Record with performance data for one recirculation pump"
    annotation (choicesAllMatching=true);

  annotation (defaultComponentPrefixes="parameter",
    defaultComponentName="perIndWetAirToAirEvaCoo",
    Documentation(info="<html>
<p>
Record containing design parameters and component performance data for a generic
indirect wet air-to-air evaporative cooler. It is intended for use with
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectWetAirToAir\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectWetAirToAir</a>.
</p>
<h4>Contents</h4>
<p>
The parameters specify the nominal primary and secondary air flow rates and
pressure drops, the wet-mode empirical coefficients, the dry-coil configuration and
nominal effectiveness-NTU performance data, the secondary outlet relative humidity,
spray-water temperature, primary air time constant, number
of fans, basin geometry, target basin water level, makeup-water flow, and
recirculation-loop operation.
By default, <code>use_Q_flow_nominal=true</code>, and dry-mode performance is
specified using <code>Q_flow_nominal</code>, <code>T_a1_nominal</code> and
<code>T_a2_nominal</code>. The nominal effectiveness <code>eps_nominal</code> is then
calculated by the model and must not be assigned.
To specify the effectiveness instead, set <code>use_Q_flow_nominal=false</code>,
assign <code>eps_nominal</code>, and remove the default values of the other three
parameters using, for example, <code>Q_flow_nominal=break</code>.
The target basin water level <code>levTar</code> is by default half of the basin
height <code>basHei</code>.
</p>
<p>
The replaceable records <code>perFan</code> and <code>perRecPum</code> contain
data for one fan and one recirculation pump. Their defaults are
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Fans.EbmPapstAxibladeW3G710dashNU31dash03\">
EbmPapstAxibladeW3G710dashNU31dash03</a> and
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Pumps.DabFeka300\">
DabFeka300</a>. They can be replaced by other records constrained by
<a href=\"modelica://Buildings.Fluid.Movers.Data.Generic\">
Buildings.Fluid.Movers.Data.Generic</a>.
</p>
<h4>Engineering assumptions</h4>
<p>
No manufacturer data for a complete indirect wet air-to-air evaporative cooler
were available. Consequently, the scalar values are reasonable engineering
defaults, not measured or certified equipment data. In particular,
<code>m2_flow_nominal=30 kg/s</code> and <code>dp2_nominal=150 Pa</code> correspond
approximately to <code>numFan=4</code> fans that each operate at the fan-curve point of
6.3208 m<sup>3</sup>/s at 150 Pa, using an air density of 1.2 kg/m<sup>3</sup>.
The primary flow <code>m1_flow_nominal=27 kg/s</code> is selected to be of similar size
as the secondary flow, as is common for air-to-air heat exchangers.
The makeup-water flow <code>mMakUpWat_flow_nominal=1 kg/s</code> is about twice the
peak sum of evaporation and blowdown in
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.Validation.IndirectWetAirToAir\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.Validation.IndirectWetAirToAir</a>.
If <code>numFan</code> is changed, <code>m2_flow_nominal</code> should be scaled
accordingly.
</p>
<p>
The dry-coil values <code>T_a1_nominal=308.15 K</code> (<i>35</i>&deg;C) and
<code>T_a2_nominal=298.15 K</code> (<i>25</i>&deg;C) represent warm primary air that is
cooled by milder outdoor air. With the primary air heat capacity flow rate of
<i>27 kg/s &times; 1006 J/(kg K) = 27162 W/K</i>, which is the smaller of the two
streams, <code>Q_flow_nominal=176000 W</code> corresponds to an effectiveness of
<i>176000/(27162 &times; 10) = 0.65</i> and a primary outlet temperature of
<i>28.5</i>&deg;C. If the nominal air flow rates are changed,
<code>Q_flow_nominal</code> should be adjusted accordingly.
</p>
<p>
The dry-coil performance and basin parameters must be calibrated
when equipment-specific information becomes available.
</p>
<h4>Typical use</h4>
<pre>
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectWetAirToAir indWetEvaCoo(
    perIndWetAirToAirEvaCoo(
      m1_flow_nominal=27,
      m2_flow_nominal=30,
      Q_flow_nominal=176000,
      dp1_nominal=200,
      dp2_nominal=150,
      maxEffWet=0.8,
      numFan=4));
</pre>
</html>",
      revisions="<html>
<ul>
<li>
December 29, 2026, by Weiping Huang:<br/>
Added the target basin water level <code>levTar</code>, which was previously a
parameter of
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectWetAirToAir\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectWetAirToAir</a>.<br/>
Changed the default values of <code>m1_flow_nominal</code>,
<code>m2_flow_nominal</code>, <code>cycCon</code>, <code>numFan</code>,
<code>dpRecLoo_nominal</code>, <code>mMakUpWat_flow_nominal</code> and <code>use_Q_flow_nominal</code>, added default
values for <code>Q_flow_nominal</code>, <code>T_a1_nominal</code> and
<code>T_a2_nominal</code>, and removed the default value of <code>eps_nominal</code>.
</li>
<li>
December 22, 2026, by Weiping Huang:<br/>
Replaced <code>maxEffDry</code> with the nominal dry-coil effectiveness-NTU
parameters used by <code>DryCoilAirToAirCalculation</code>, and removed
<code>XPriIn</code>.
</li>
<li>
December 20, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end Generic;

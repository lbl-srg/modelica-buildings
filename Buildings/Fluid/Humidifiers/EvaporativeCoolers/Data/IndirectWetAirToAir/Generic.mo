within Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.IndirectWetAirToAir;
record Generic
  "Generic data record for an indirect wet air-to-air evaporative cooler"
  extends Modelica.Icons.Record;

  parameter Modelica.Units.SI.MassFlowRate m1_flow_nominal=2.45
    "Nominal primary air mass flow rate";
  parameter Modelica.Units.SI.MassFlowRate m2_flow_nominal=7.585
    "Nominal secondary air mass flow rate";
  parameter Modelica.Units.SI.PressureDifference dp1_nominal=200
    "Nominal primary air pressure drop";
  parameter Modelica.Units.SI.PressureDifference dp2_nominal=150
    "Nominal secondary air pressure drop";
  parameter Real maxEffDry(unit="1", min=0, max=1)=0.65
    "Maximum heat exchanger efficiency in dry mode";
  parameter Real maxEffWet(unit="1", min=0, max=1)=0.8
    "Maximum heat exchanger efficiency in wet mode";
  parameter Real effRedCof(unit="1")=0.16
    "Effectiveness reduction coefficient for primary-to-secondary flow ratio";
  parameter Real phiSecOut(unit="1", min=0, max=1)=1
    "Secondary outlet relative humidity in wet mode";
  parameter Modelica.Units.SI.Temperature TWatSpray=293.15
    "Temperature of liquid water sprayed onto the coil";
  parameter Modelica.Units.SI.MassFraction XPriIn=0.01
    "Primary inlet water mass fraction per kilogram of total moist air";
  parameter Modelica.Units.SI.Time tau=30
    "Time constant at nominal flow rate, used to size the primary air volume";
  parameter Integer numFan(min=1)=1
    "Number of fans in the fan group";
  parameter Integer numRecPum(min=1)=1
    "Number of recirculation pumps in the pump group";
  parameter Modelica.Units.SI.MassFlowRate mRecLoo_flow_nominal=1.261
    "Nominal recirculation-loop water mass flow rate for the pump group";
  parameter Modelica.Units.SI.Pressure dpRecLoo_nominal=40000
    "Recirculation-loop pressure drop at nominal water mass flow rate";
  parameter Real cycCon=3
    "Cycle of concentration for blowdown";
  parameter Modelica.Units.SI.Area basBasAre=2
    "Basin base area";
  parameter Modelica.Units.SI.Height basHei=0.5
    "Basin height";
  parameter Modelica.Units.SI.MassFlowRate mMakUpWat_flow_nominal=0.5
    "Nominal makeup-water mass flow rate";

  replaceable parameter
    Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Fans.EbmPapstAxibladeW3G710dashNU31dash03
    perFan
    constrainedby Buildings.Fluid.Movers.Data.Generic
    "Record with performance data for one fan"
    annotation (choicesAllMatching=true);
  replaceable parameter
    Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Pumps.DabFeka300
    perRecPum
    constrainedby Buildings.Fluid.Movers.Data.Generic
    "Record with performance data for one recirculation pump"
    annotation (choicesAllMatching=true);

  annotation (
    defaultComponentPrefixes="parameter",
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
pressure drops, the dry- and wet-mode coil effectiveness, the effectiveness
reduction coefficient, the secondary outlet relative humidity, spray-water
temperature, primary inlet humidity, primary air time constant, number of fans,
basin geometry, makeup-water flow, and recirculation-loop operation.
The target basin water level is a parameter of the cooler model rather than of
this record.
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
<code>m1_flow_nominal=2.45 kg/s</code> follows the nominal primary flow used by
the wet-coil validation model, while <code>m2_flow_nominal=7.585 kg/s</code>
and <code>dp2_nominal=150 Pa</code> correspond approximately to the fan-curve
point of 6.3208 m<sup>3</sup>/s at 150 Pa using an air density of
1.2 kg/m<sup>3</sup>. The effectiveness and basin parameters must be calibrated
when equipment-specific information becomes available.
</p>
<h4>Typical use</h4>
<pre>
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectWetAirToAir indWetEvaCoo(
    perIndWetAirToAirEvaCoo(
      m1_flow_nominal=2.45,
      m2_flow_nominal=7.585,
      dp1_nominal=200,
      dp2_nominal=150,
      maxEffWet=0.8,
      numFan=1));
</pre>
</html>",
    revisions="<html>
<ul>
<li>
December 20, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end Generic;

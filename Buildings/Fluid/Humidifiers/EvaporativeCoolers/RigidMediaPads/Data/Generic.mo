within Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data;
record Generic
  "Generic data record for a rigid media pad"
  extends Modelica.Icons.Record;

  parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.BaseClasses.Characteristics.saturationEfficiencyParameters efficiency(
    v={0,2.5,5},
    eta={0.89,0.8,0.72})
    "Saturation efficiency vs. air velocity";
  parameter Modelica.Units.SI.PressureDifference dp_nominal(displayUnit="Pa")=200
    "Pressure drop at nominal mass flow rate";
  parameter Modelica.Units.SI.Velocity v_nominal=5
    "Nominal air velocity";
  parameter Real n(min=1, max=2)=1.8
    "Flow exponent for the pressure drop of air, n=1 for laminar, n=2 for turbulent";

  annotation (defaultComponentPrefixes="parameter",
    defaultComponentName="per",
    Documentation(revisions="<html>
<ul>
<li>
June 03, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>",
      info="<html>
<p>
Record containing parameters for rigid media pads.
</p>
<h4>Typical use</h4>
<p>
This record may be used to assign rigid media pad performance data using declaration
such as:
</p>
<pre>
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.PadWithBasin padWitBas(
    redeclare package Medium = MediumA,
    padAre=0.6,
    perPad(
      efficiency(v={0,2.5,5}, eta={0.89,0.8,0.72}),
      dp_nominal=200,
      v_nominal=5,
      n=1.8),
    basHei=0.5,
    basBasAre=2,
    mMakUpWat_flow_nominal=0.5,
    mRecLoo_flow_nominal=1.261,
    dpRecLoo_nominal=40000,
    cycCon=4,
    redeclare Buildings.Fluid.Movers.Data.Pumps.Wilo.Stratos30slash1to8
      perRecPum);
</pre>
<p>
This record provides performance data for both the saturation efficiency and the
pressure drop of a rigid media pad.
</p>
<p>
For saturation efficiency, a discrete list of data points of the air velocity
flowing through the rigid media pad <code>v</code> (independent variable), as well as
a discrete list of corresponding data points of the saturation efficiency
<code>eta</code> (dependent variable), are provided.
</p>
<p>
For pressure drop, only a single nominal pressure drop value <code>dp_nominal</code>,
a single nominal air velocity value <code>v_nominal</code>, and a single flow
exponent value for pressure drop <code>n</code> are provided.
</p>
<p>
This data record can be used with
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.PadWithBasin\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.PadWithBasin</a>.
</p>
</html>"));
end Generic;

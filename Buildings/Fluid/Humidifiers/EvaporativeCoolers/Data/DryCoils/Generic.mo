within Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.DryCoils;
record Generic
  "Generic data record for a finned dry coil"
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
  parameter Modelica.Units.SI.Pressure dp2_nominal(displayUnit="Pa")=150
    "Nominal pressure drop on the air side";

  annotation (defaultComponentPrefixes="parameter",
    defaultComponentName="per",
    Documentation(revisions="<html>
<ul>
<li>
December 14, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>",
      info="<html>
<p>
Record containing nominal parameters for a finned dry coil used in
indirect evaporative coolers.
</p>
<h4>Typical use</h4>
<p>
This record may be used to assign nominal performance data of a dry coil
using a declaration such as:
</p>
<pre>
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.IndirectDry indDryEvaCoo(
    redeclare package Medium = Medium,
    dp1_nominal=6000,
    perIndDryEvaCoo(
      perDryCoiHex(
        T_a1_nominal=313.15,
        T_a2_nominal=298.15,
        m1_flow_nominal=16.73,
        m2_flow_nominal=32.5,
        Q_flow_nominal=350000,
        dp2_nominal=150)));
</pre>
<p>
The nominal parameters are used to compute the heat exchanger effectiveness
and the nominal operating conditions of the coil.
</p>
</html>"));
end Generic;

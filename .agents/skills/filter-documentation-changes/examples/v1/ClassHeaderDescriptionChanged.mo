within Buildings.Examples.DocFilterDemo;
model ClassHeaderDescriptionChanged "Water-to-air heating coil"
  extends Modelica.Icons.Example;

  parameter Modelica.Units.SI.HeatFlowRate Q_flow_nominal = 5000
    "Nominal heating capacity";

  Modelica.Blocks.Interfaces.RealInput u
    "Modulating heating signal"
    annotation (Placement(transformation(extent={{-120,-20},{-80,20}})));

  Modelica.Blocks.Interfaces.RealOutput Q_flow(
    unit="W")
    "Delivered heat flow rate"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

equation
  Q_flow = max(0.0, min(1.0, u)) * Q_flow_nominal;

  annotation (
    Documentation(
      info="<html>
<p>
Idealized heating coil scaling nominal capacity by control signal <code>u</code>.
</p>
</html>",
      revisions="<html>
<ul>
<li>
March 4, 2025, by Alex Rivera:<br/>
First implementation.
</li>
</ul>
</html>"));
end ClassHeaderDescriptionChanged;

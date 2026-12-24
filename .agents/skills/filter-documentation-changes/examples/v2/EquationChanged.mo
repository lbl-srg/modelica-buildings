within Buildings.Examples.DocFilterDemo;
model EquationChanged "Sensible air-side heat balance"
  extends Modelica.Icons.Example;

  constant Modelica.Units.SI.SpecificHeatCapacity cp_default = 1006
    "Specific heat capacity of dry air";

  parameter Modelica.Units.SI.MassFlowRate m_flow = 0.8
    "Air mass flow rate";

  Modelica.Blocks.Interfaces.RealInput TIn(
    unit="K")
    "Entering air temperature"
    annotation (Placement(transformation(extent={{-120,20},{-80,60}})));

  Modelica.Blocks.Interfaces.RealInput TOut(
    unit="K")
    "Leaving air temperature"
    annotation (Placement(transformation(extent={{-120,-60},{-80,-20}})));

  Modelica.Blocks.Interfaces.RealOutput Q_flow(
    unit="W")
    "Sensible heat transfer rate"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

equation
  Q_flow = m_flow * cp_default * (TIn - TOut);

  annotation (
    Documentation(
      info="<html>
<p>
Computes sensible heat extracted from the air stream.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 18, 2026, by Jane Doe:<br/>
Reversed sign convention in energy balance equation.
</li>
</ul>
</html>"));
end EquationChanged;

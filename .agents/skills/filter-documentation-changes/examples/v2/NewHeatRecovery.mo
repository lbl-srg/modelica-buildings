within Buildings.Examples.DocFilterDemo;
model NewHeatRecovery "Sensible air-to-air heat recovery effectiveness model"
  extends Modelica.Icons.Example;

  parameter Real eps(
    min=0,
    max=1) = 0.75
    "Sensible heat recovery effectiveness";

  Modelica.Blocks.Interfaces.RealInput TOut(
    unit="K")
    "Outdoor air temperature"
    annotation (Placement(transformation(extent={{-120,20},{-80,60}})));

  Modelica.Blocks.Interfaces.RealInput TRet(
    unit="K")
    "Return air temperature"
    annotation (Placement(transformation(extent={{-120,-60},{-80,-20}})));

  Modelica.Blocks.Interfaces.RealOutput TSup(
    unit="K")
    "Leaving supply air temperature"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

equation
  TSup = TOut + eps * (TRet - TOut);

  annotation (
    Documentation(
      info="<html>
<p>
Newly added heat recovery model in <code>v2</code>.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 18, 2026, by Jane Doe:<br/>
First implementation.
</li>
</ul>
</html>"));
end NewHeatRecovery;

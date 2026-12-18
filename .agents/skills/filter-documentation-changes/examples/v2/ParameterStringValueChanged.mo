within Buildings.Examples.DocFilterDemo;
model ParameterStringValueChanged "Zone terminal unit mode dispatcher"
  extends Modelica.Icons.Example;

  parameter String controlMode = "cooling"
    "Operating mode selector";

  Modelica.Blocks.Interfaces.RealInput u
    "Normalized demand signal"
    annotation (Placement(transformation(extent={{-120,-20},{-80,20}})));

  Modelica.Blocks.Interfaces.RealOutput y
    "Signed thermal command"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

equation
  y = if controlMode == "heating" then u else -u;

  annotation (
    Documentation(
      info="<html>
<p>
Applies sign convention according to <code>controlMode</code>.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 18, 2026, by Jane Doe:<br/>
Updated default operating mode and revision log.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/9999\">Buildings, #9999</a>.
</li>
<li>
May 12, 2025, by Alex Rivera:<br/>
First implementation.
</li>
</ul>
</html>"));
end ParameterStringValueChanged;

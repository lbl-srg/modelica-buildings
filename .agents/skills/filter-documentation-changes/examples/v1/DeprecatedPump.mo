within Buildings.Examples.DocFilterDemo;
model DeprecatedPump "Constant-speed pump superseded in v2"
  extends Modelica.Icons.Example;

  parameter Modelica.Units.SI.PressureDifference dp_nominal = 40000
    "Design pump head";

  Modelica.Blocks.Interfaces.RealOutput dp(
    unit="Pa")
    "Delivered pump head"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

equation
  dp = dp_nominal;

  annotation (
    Documentation(
      info="<html>
<p>
Legacy constant-head pump model removed in <code>v2</code>.
</p>
</html>"));
end DeprecatedPump;

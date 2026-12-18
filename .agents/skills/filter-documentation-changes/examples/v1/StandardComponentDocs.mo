within Buildings.Examples.DocFilterDemo;
model StandardComponentDocs "Zone VAV box with standard component and replaceable package docs"
  extends Modelica.Icons.Example;

  replaceable package Medium =
    Buildings.Media.Air
    constrainedby Modelica.Media.Interfaces.PartialMedium
    annotation (choicesAllMatching=true);

  constant Real c = 1.0
    "Conversion constant";

  parameter Modelica.Units.SI.VolumeFlowRate V_flow_nominal = 0.25
    "Nominal volume flow rate";

  parameter Real k = 1.5;

  Modelica.Blocks.Interfaces.RealInput yDam
    "Damper position command"
    annotation (Placement(transformation(extent={{-120,-20},{-80,20}})));

  Modelica.Blocks.Interfaces.RealOutput V_flow(
    unit="m3/s")
    "Delivered air volume flow rate"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

  Modelica.Blocks.Math.Gain gai(
    k=k)
    "Command scaling block"
    annotation (Placement(transformation(extent={{-20,-10},{0,10}})));

protected
  Real frac
    "Clamped damper fraction";

equation
  frac = max(0.0, min(1.0, gai.y));
  V_flow = c * frac * V_flow_nominal;
  connect(yDam, gai.u)
    annotation (Line(points={{-100,0},{-22,0}}, color={0,0,127}));

  annotation (
    Documentation(
      info="<html>
<p>
Idealized VAV damper flow scaling model.
</p>
</html>"));
end StandardComponentDocs;

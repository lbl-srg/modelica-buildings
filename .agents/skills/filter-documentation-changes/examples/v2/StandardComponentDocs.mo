within Buildings.Examples.DocFilterDemo;
model StandardComponentDocs "Zone VAV box with standard component and replaceable package docs"
  extends Modelica.Icons.Example;

  replaceable package Medium =
    Buildings.Media.Air
    "Conditioned zone supply air medium"
    constrainedby Modelica.Media.Interfaces.PartialMedium
    annotation (choicesAllMatching=true);

  constant Real c = 1.0
    "Dimensionless flow scaling constant";

  parameter Modelica.Units.SI.VolumeFlowRate V_flow_nominal = 0.25
    "Design maximum air volume flow rate";

  parameter Real k = 1.5
    "Gain applied to incoming damper signal";

  Modelica.Blocks.Interfaces.RealInput yDam
    "Normalized VAV damper position command"
    annotation (Placement(transformation(extent={{-120,-20},{-80,20}})));

  Modelica.Blocks.Interfaces.RealOutput V_flow(
    unit="m3/s")
    "Delivered supply air volume flow rate"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

  Modelica.Blocks.Math.Gain gai(
    k=k)
    "Proportional damper command scaling block"
    annotation (Placement(transformation(extent={{-20,-10},{0,10}})));

protected
  Real frac
    "Clamped damper opening ratio in [0, 1]";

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

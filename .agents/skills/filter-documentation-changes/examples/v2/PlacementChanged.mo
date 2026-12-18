within Buildings.Examples.DocFilterDemo;
model PlacementChanged "Signal gain stage with graphical placement coordinates"
  extends Modelica.Icons.Example;

  Modelica.Blocks.Interfaces.RealInput u
    "Input signal"
    annotation (Placement(transformation(extent={{-120,-20},{-80,20}})));

  Modelica.Blocks.Interfaces.RealOutput y
    "Amplified signal"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

  Modelica.Blocks.Math.Gain gai(
    k=2.5)
    "Proportional signal gain block"
    annotation (Placement(transformation(extent={{-20,-12},{0,8}})));

equation
  connect(u, gai.u)
    annotation (Line(points={{-100,0},{-22,0}}, color={0,0,127}));
  connect(gai.y, y)
    annotation (Line(points={{1,0},{110,0}}, color={0,0,127}));

  annotation (
    Documentation(
      info="<html>
<p>
Tests detection of graphical <code>Placement</code> changes alongside component
documentation updates.
</p>
</html>"));
end PlacementChanged;

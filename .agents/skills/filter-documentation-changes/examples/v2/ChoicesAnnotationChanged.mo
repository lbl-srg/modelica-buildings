within Buildings.Examples.DocFilterDemo;
model ChoicesAnnotationChanged "Replaceable controller with GUI choice labels"
  extends Modelica.Icons.Example;

  replaceable Modelica.Blocks.Continuous.PI con(
    k=1.0,
    T=60)
    "Feedback controller"
    constrainedby Modelica.Blocks.Interfaces.SISO
    annotation (
      choices(
        choice(
          redeclare Modelica.Blocks.Continuous.PI con(k=1.0, T=60)
          "Proportional-integral (PI) controller"),
        choice(
          redeclare Modelica.Blocks.Continuous.PID con(k=1.0, Ti=60, Td=5)
          "PID controller")),
      Placement(transformation(extent={{-10,-10},{10,10}})));

  Modelica.Blocks.Interfaces.RealInput u
    "Error signal"
    annotation (Placement(transformation(extent={{-120,-20},{-80,20}})));

  Modelica.Blocks.Interfaces.RealOutput y
    "Control output"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

equation
  connect(u, con.u)
    annotation (Line(points={{-100,0},{-12,0}}, color={0,0,127}));
  connect(con.y, y)
    annotation (Line(points={{11,0},{110,0}}, color={0,0,127}));

  annotation (
    Documentation(
      info="<html>
<p>
Tests GUI <code>choices(choice(redeclare ...))</code> label changes.
</p>
</html>"));
end ChoicesAnnotationChanged;

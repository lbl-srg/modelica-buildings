within Buildings.HeatTransfer.Examples;
model ConductorMultiLayer3
  "Test model for multi layer heat conductor with one state added at the surfaces a and b of the construction"
  extends Modelica.Icons.Example;

  Buildings.HeatTransfer.Sources.FixedTemperature TB(T=293.15)
    "Fixed temperature boundary condition"
    annotation (Placement(transformation(extent={{100,0},{80,20}})));
  Buildings.HeatTransfer.Sources.PrescribedTemperature TA
    "Prescribed temperature boundary condition"
    annotation (Placement(transformation(extent={{-60,0},{-40,20}})));
  Modelica.Blocks.Sources.Step step(
    height=10,
    offset=293.15,
    startTime=43200)
    "Temperature step input"
    annotation (Placement(transformation(extent={{-100,0},{-80,20}})));
  Buildings.HeatTransfer.Conduction.MultiLayer con(
    steadyStateInitial=false,
    redeclare
      Buildings.HeatTransfer.Data.OpaqueConstructions.Insulation100Concrete200
      layers,
    A=0.1,
    stateAtSurface_a=true,
    stateAtSurface_b=true)
    "Multi-layer heat conductor"
    annotation (Placement(transformation(extent={{10,0},{30,20}})));
  Buildings.HeatTransfer.Convection.Interior conv(
    A=0.1,
    til=Buildings.Types.Tilt.Wall)
    "Convective heat transfer at surface a"
    annotation (Placement(transformation(extent={{0,0},{-20,20}})));
  Buildings.HeatTransfer.Convection.Interior convB(
    A=0.1,
    til=Buildings.Types.Tilt.Wall)
    "Convective heat transfer at surface b"
    annotation (Placement(transformation(extent={{40,0},{60,20}})));

equation
  connect(step.y, TA.T) annotation (Line(
      points={{-79,10},{-62,10}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(conv.fluid, TA.port) annotation (Line(
      points={{-20,10},{-40,10}},
      color={191,0,0},
      smooth=Smooth.None));
  connect(conv.solid, con.port_a) annotation (Line(
      points={{0,10},{10,10}},
      color={191,0,0},
      smooth=Smooth.None));
  connect(con.port_b, convB.solid) annotation (Line(
      points={{30,10},{40,10}},
      color={191,0,0},
      smooth=Smooth.None));
  connect(convB.fluid, TB.port) annotation (Line(
      points={{60,10},{80,10}},
      color={191,0,0},
      smooth=Smooth.None));

  annotation (
    experiment(
      StartTime=0,
      StopTime=86400,
      Tolerance=1e-6),
    __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/HeatTransfer/Examples/ConductorMultiLayer3.mos"
        "Simulate and plot"),
    Documentation(info="<html>
<p>
This example is similar to <a href=\"modelica://Buildings.HeatTransfer.Examples.ConductorMultiLayer\">
Buildings.HeatTransfer.Examples.ConductorMultiLayer</a>. The main difference
is that a state is added at the surfaces a and b of the construction, with
convective heat transfer between surface b and the fixed temperature boundary condition.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Enabled <code>con.stateAtSurface_b</code> and added convective heat transfer <code>convB</code> between <code>con.port_b</code> and <code>TB.port</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
December 6 2016, by Thierry S. Nouidui:<br/>
First implementation.
</li>
</ul>
</html>"));
end ConductorMultiLayer3;

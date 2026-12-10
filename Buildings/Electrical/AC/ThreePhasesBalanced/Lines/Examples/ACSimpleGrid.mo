within Buildings.Electrical.AC.ThreePhasesBalanced.Lines.Examples;
model ACSimpleGrid "Test model for a network model"
  extends Modelica.Icons.Example;
  ThreePhasesBalanced.Lines.Network network(
    redeclare Buildings.Electrical.Transmission.Grids.TestGrid2Nodes grid,
      V_nominal=480)
    "Network model that represents the connection between the source and the load"
    annotation (Placement(transformation(extent={{20,-10},{0,10}})));
  ThreePhasesBalanced.Loads.Inductive load(
    mode=Types.Load.VariableZ_P_input,
    V_nominal=480) "Load connected to the network"
    annotation (Placement(transformation(extent={{-28,10},{-48,30}})));
  ThreePhasesBalanced.Sources.FixedVoltage E(f=60, V=480) "Voltage source"
   annotation (Placement(
        transformation(
        extent={{10,10},{-10,-10}},
        rotation=180,
        origin={-70,0})));
  Modelica.Blocks.Sources.Ramp load_inputs(
    height=5000,
    duration=2,
    offset=-2000,
    startTime=0.5) "Input signal for the power consumption of the loads"
    annotation (Placement(transformation(extent={{-80,20},{-60,40}})));
equation
  connect(load.terminal, network.terminal[2]) annotation (Line(
      points={{-28,20},{-20,20},{-20,4.44089e-16},{-4.44089e-16,4.44089e-16}},
      color={0,120,120},
      smooth=Smooth.None));
  connect(E.terminal, network.terminal[1]) annotation (Line(
      points={{-60,-1.33227e-15},{-56,-1.33227e-15},{-56,4.44089e-16},{
          -4.44089e-16,4.44089e-16}},
      color={0,120,120},
      smooth=Smooth.None));
  connect(load_inputs.y, load.Pow) annotation (Line(
      points={{-59,30},{-54,30},{-54,20},{-48,20}},
      color={0,0,127},
      smooth=Smooth.None));
  annotation (experiment(StopTime=1.0, Tolerance=1e-6),
__Dymola_Commands(file=
          "modelica://Buildings/Resources/Scripts/Dymola/Electrical/AC/ThreePhasesBalanced/Lines/Examples/ACSimpleGrid.mos"
        "Simulate and plot"),
Documentation(revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Removed unused <code>P_nominal</code> binding on <code>load</code> and updated
documentation to match <code>StopTime</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
September 22, 2014, by Marco Bonvini:<br/>
Documentation and example revised.
</li>
</ul>
</html>", info="<html>
<p>
This example demonstrates how to use a network model to connect
a source to a load. In this simple case the network has two nodes
that are connected by a commercial line cable.
</p>
<p>
The load consumes 2000 W for the first 0.5 s, after which its power consumption
decreases linearly to 750 W at 1.0 s. Because of the cable impedance between
the source and the load, the RMS voltage at the load is lower than the nominal
480 V and rises toward 480 V as the consumed power decreases.
</p>
<p>
The network uses cables of the type <code>LowVoltageCable.Cu35</code> with
a length of <i>200</i> m.
</p>
<p>
The picture below describes the grid topology.
</p>
<p align=\"center\">
<img alt=\"image\" src=\"modelica://Buildings/Resources/Images/Electrical/Transmission/Grids/testGrid2Nodes.png\"/>
</p>
</html>"));
end ACSimpleGrid;

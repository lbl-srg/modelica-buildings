within Buildings.Fluid.DataCenters.CDUs.BaseClasses.Validation;
model PumpFailover "Validation model for the pump failover block"
  extends Modelica.Icons.Example;

  Buildings.Fluid.DataCenters.CDUs.BaseClasses.PumpFailover pumFai(
    nPum=4,
    nRun=2,
    tDel=10)
    "Selection of the running pumps"
    annotation (Placement(transformation(extent={{20,-10},{40,10}})));

  // Each row is the time in seconds, followed by 1 for each pump that is available and 0 otherwise
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable u1Ava(
    table=[
      0, 0, 1, 1, 1;
      50, 1, 1, 1, 1;
      100, 0, 1, 1, 1;
      200, 0, 0, 1, 1;
      250, 0, 0, 1, 0;
      300, 0, 1, 1, 0;
      350, 0, 1, 1, 1;
      400, 1, 1, 1, 1;
      450, 0, 1, 1, 1;
      455, 1, 1, 1, 1],
    period=600)
    "Pump available signal"
    annotation (Placement(transformation(extent={{-40,20},{-20,40}})));

  Buildings.Controls.OBC.CDL.Reals.Sources.Ramp spe(
    height=0.5,
    duration=500,
    offset=0.5)
    "Speed signal"
    annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));

equation
  connect(u1Ava.y, pumFai.u1Ava)
    annotation (Line(points={{-18,30},{0,30},{0,4},{18,4}}, color={255,0,255}));
  connect(spe.y, pumFai.u)
    annotation (Line(points={{-18,-30},{0,-30},{0,-4},{18,-4}}, color={0,0,127}));
  annotation (
    experiment(
      StopTime=500,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Fluid/DataCenters/CDUs/BaseClasses/Validation/PumpFailover.mos"
      "Simulate and plot"),
    Documentation(info="<html>
<p>
Validation model for
<a href=\"modelica://Buildings.Fluid.DataCenters.CDUs.BaseClasses.PumpFailover\">
Buildings.Fluid.DataCenters.CDUs.BaseClasses.PumpFailover</a>.
</p>
<p>
The sequence is as follows.
Pump <i>1</i> is unavailable at the start, so that pumps <i>2</i> and <i>3</i> run
without delay.
Pump <i>1</i> is available at <i>50</i> seconds and replaces pump <i>3</i>.
Pump <i>1</i> becomes unavailable at <i>100</i> seconds, and pump <i>3</i> starts
at <i>110</i> seconds.
Pump <i>2</i> becomes unavailable at <i>200</i> seconds, and pump <i>4</i> starts
at <i>210</i> seconds.
Pump <i>4</i> becomes unavailable at <i>250</i> seconds, after which only pump <i>3</i> runs,
as no other pump is available.
Pump <i>2</i> is available again at <i>300</i> seconds and starts at once.
Pump <i>4</i> is available again at <i>350</i> seconds, but stays off as two pumps
with a lower index run.
Pump <i>1</i> is available again at <i>400</i> seconds. It starts and pump <i>3</i> stops,
so that pumps <i>1</i> and <i>2</i> run again.
Pump <i>1</i> is unavailable from <i>450</i> to <i>455</i> seconds. This is shorter than
<code>tDel</code>, and therefore no standby pump starts.
</p>
</html>", revisions="<html>
<ul>
<li>
November 25, 2026, by Nauman Rafique:<br/>
First implementation.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4932\">Buildings, #4932</a>.
</li>
</ul>
</html>"));
end PumpFailover;

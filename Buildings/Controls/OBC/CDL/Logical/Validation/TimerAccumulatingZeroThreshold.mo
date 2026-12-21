within Buildings.Controls.OBC.CDL.Logical.Validation;
model TimerAccumulatingZeroThreshold
  "Validation model for TimerAccumulating with zero threshold, false initial input, and reset while u is false"
  Buildings.Controls.OBC.CDL.Logical.TimerAccumulating timIniFal(
    final t=0)
    "Accumulating timer with t=0, u=false at start, and reset triggered while u=false"
    annotation (Placement(transformation(extent={{20,20},{40,40}})));
  Buildings.Controls.OBC.CDL.Logical.TimerAccumulating timPosThr(
    final t=1.5)
    "Accumulating timer validating accumulation across multiple on/off cycles"
    annotation (Placement(transformation(extent={{20,-40},{40,-20}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Pulse pulInp(
    final width=0.4,
    final period=5,
    final shift=2)
    "Input pulse that starts false at t=0 and turns true on [2, 4] and [7, 9]"
    annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Pulse pulRes(
    final width=0.1,
    final period=5,
    final shift=4.5)
    "Reset pulse triggered while u is false at t=4.5 and t=9.5"
    annotation (Placement(transformation(extent={{-40,-20},{-20,0}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant conFal(
    final k=false)
    "Constant false reset signal"
    annotation (Placement(transformation(extent={{-40,-60},{-20,-40}})));

equation
  connect(pulInp.y, timIniFal.u)
    annotation (Line(points={{-18,30},{18,30}}, color={255,0,255}));
  connect(pulRes.y, timIniFal.reset)
    annotation (Line(points={{-18,-10},{0,-10},{0,22},{18,22}}, color={255,0,255}));
  connect(pulInp.y, timPosThr.u)
    annotation (Line(points={{-18,30},{-10,30},{-10,-30},{18,-30}}, color={255,0,255}));
  connect(conFal.y, timPosThr.reset)
    annotation (Line(points={{-18,-50},{0,-50},{0,-38},{18,-38}}, color={255,0,255}));
  annotation (
    experiment(
      StopTime=10.0,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/CDL/Logical/Validation/TimerAccumulatingZeroThreshold.mos" "Simulate and plot"),
    Documentation(
      info="<html>
<p>
Validation test for the block
<a href=\"modelica://Buildings.Controls.OBC.CDL.Logical.TimerAccumulating\">
Buildings.Controls.OBC.CDL.Logical.TimerAccumulating</a>.
</p>
<ul>
<li>
<code>timIniFal</code> has <code>t = 0</code>, starts with <code>u = false</code>
for <i>t &isin; [0, 2)</i> s, and receives a <code>reset</code> pulse at
<i>t = 4.5</i> s while <code>u = false</code>. This verifies that <code>passed</code>
is <code>false</code> at initialization and after reset whenever <code>u</code>
is <code>false</code>.
</li>
<li>
<code>timPosThr</code> has <code>t = 1.5</code> s and verifies time accumulation
across multiple on/off cycles.
</li>
</ul>
</html>",
      revisions="<html>
<ul>
<li>
December 17, 2026, by Jianjun Hu:<br/>
First implementation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
</li>
</ul>
</html>"),
    Icon(
      graphics={
        Ellipse(
          lineColor={75,138,73},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          extent={{-100,-100},{100,100}}),
        Polygon(
          lineColor={0,0,255},
          fillColor={75,138,73},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid,
          points={{-36,60},{64,0},{-36,-60},{-36,60}})}));
end TimerAccumulatingZeroThreshold;

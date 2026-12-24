within Buildings.Controls.OBC.CDL.Logical.Validation;
model TimerZeroThreshold
  "Validation model for Timer with zero threshold and false initial input"
  Buildings.Controls.OBC.CDL.Logical.Timer timFalSta(
    final t=0)
    "Timer with t=0 and u=false at initialization"
    annotation (Placement(transformation(extent={{20,20},{40,40}})));
  Buildings.Controls.OBC.CDL.Logical.Timer timTruSta(
    final t=0)
    "Timer with t=0 and u=true at initialization"
    annotation (Placement(transformation(extent={{20,-40},{40,-20}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Pulse pulFalSta(
    final width=0.5,
    final period=4,
    final shift=2)
    "Pulse that starts false at t=0"
    annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Pulse pulTruSta(
    final width=0.5,
    final period=4,
    final shift=0)
    "Pulse that starts true at t=0"
    annotation (Placement(transformation(extent={{-40,-40},{-20,-20}})));

equation
  connect(pulFalSta.y, timFalSta.u)
    annotation (Line(points={{-18,30},{18,30}}, color={255,0,255}));
  connect(pulTruSta.y, timTruSta.u)
    annotation (Line(points={{-18,-30},{18,-30}}, color={255,0,255}));
  annotation (
    experiment(
      StopTime=6.0,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/CDL/Logical/Validation/TimerZeroThreshold.mos" "Simulate and plot"),
    Documentation(
      info="<html>
<p>
Validation test for the block
<a href=\"modelica://Buildings.Controls.OBC.CDL.Logical.Timer\">
Buildings.Controls.OBC.CDL.Logical.Timer</a>
with threshold <code>t = 0</code>.
</p>
<ul>
<li>
<code>timFalSta</code> starts with <code>u = false</code> for <i>t &isin; [0, 2)</i> s,
verifying that <code>passed</code> initializes to <code>false</code> when
<code>u</code> is <code>false</code> even though <code>t &le; 0</code>.
</li>
<li>
<code>timTruSta</code> starts with <code>u = true</code> for <i>t &isin; [0, 2)</i> s,
verifying that <code>passed</code> initializes to <code>true</code> when
<code>u</code> is <code>true</code> and <code>t = 0</code>.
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
end TimerZeroThreshold;
